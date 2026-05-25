import 'package:cursimob/app/connectivity_provider.dart';
import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/chat_composer.dart';
import 'package:cursimob/features/chat/presentation/chat_controller.dart';
import 'package:cursimob/features/chat/presentation/chat_message_list.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:cursimob/features/chat/presentation/model_param_display.dart';
import 'package:cursimob/features/chat/presentation/model_picker_sheet.dart';
import 'package:cursimob/features/chat/presentation/status_badges.dart';
import 'package:cursimob/features/plan_diff/presentation/plan_diff_sheet.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

ModelItem? _modelForId(List<ModelItem> models, String? id) {
  if (id == null) return null;
  for (final model in models) {
    if (model.id == id) return model;
  }
  return null;
}

final chatControllerProvider =
    StateNotifierProvider.family<ChatController, ChatState, String>((
      ref,
      agentId,
    ) {
      return ChatController(
        agentId: agentId,
        chatRepo: ref.watch(chatRepositoryProvider),
        agentsRepo: ref.watch(agentsRepositoryProvider),
        authRepo: ref.watch(authRepositoryProvider),
        tokenStorage: ref.watch(tokenStorageProvider),
      );
    });

class ChatScreen extends ConsumerWidget {
  const ChatScreen({super.key, required this.agentId});

  final String agentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final state = ref.watch(chatControllerProvider(agentId));
    final controller = ref.read(chatControllerProvider(agentId).notifier);
    final online = ref.watch(connectivityOnlineProvider).valueOrNull ?? true;
    final selectedModel = _modelForId(state.models, state.selectedModelId);
    final modelParamLabels = modelParamDisplayLabels(
      selectedModel,
      state.selectedParams,
    );

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () =>
              Navigator.of(context).canPop() ? Navigator.pop(context) : null,
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.chat, style: Theme.of(context).textTheme.titleMedium),
            if (state.repoUrl != null && state.baseBranch != null)
              Text(
                '${repoNameFromUrl(state.repoUrl!)} · ${state.baseBranch!}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ChatModelSubtitle(
              modelName: selectedModel?.displayName ?? l10n.modelAuto,
              paramLabels: modelParamLabels,
            ),
          ],
        ),
        actions: [
          if (state.planMarkdown != null ||
              state.diffs.isNotEmpty ||
              state.prUrl != null)
            IconButton(
              icon: const Icon(Icons.article_outlined),
              tooltip: l10n.plan,
              onPressed: () => showPlanDiffSheet(context, state),
            ),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: l10n.modelPicker,
            onPressed: () => showModelPickerSheet(
              context,
              models: state.models,
              selectedId: state.selectedModelId,
              selectedParams: state.selectedParams,
              onSelected: controller.selectModelWithParams,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTokens.spacingLg,
              AppTokens.spacingSm,
              AppTokens.spacingLg,
              AppTokens.spacingSm,
            ),
            child: SizedBox(
              width: double.infinity,
              child: ChatStatusBadges(
                status: state.status,
                mode: state.mode,
                tokensIn: state.tokensIn,
                tokensOut: state.tokensOut,
              ),
            ),
          ),
          if (!online)
            _ChatInlineBanner(
              leading: const Icon(Icons.cloud_off),
              content: Text(l10n.errorNetwork),
            ),
          if (state.status == 'busy')
            _ChatInlineBanner(
              leading: const Icon(Icons.hourglass_top),
              content: Text(l10n.agentBusy),
            ),
          if (state.streamReconnecting)
            _ChatInlineBanner(
              leading: const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              content: Text(l10n.streamReconnecting),
            ),
          if (state.streamDisconnected)
            _ChatInlineBanner(
              leading: const Icon(Icons.wifi_off),
              content: Text(l10n.streamDisconnected),
              actions: [
                TextButton(
                  onPressed: controller.retryStream,
                  child: Text(l10n.retry),
                ),
              ],
            ),
          if (state.errorMessage != null && !state.streamDisconnected)
            _ChatInlineBanner(
              leading: Icon(
                Icons.error_outline_rounded,
                color: Theme.of(context).colorScheme.error,
              ),
              content: Text(
                state.errorCode == 'agent_not_found'
                    ? l10n.errorAgentNotFound
                    : state.errorMessage!,
              ),
              actions: [
                if (state.errorHelpUrl != null)
                  TextButton(
                    onPressed: () async {
                      final uri = Uri.tryParse(state.errorHelpUrl!);
                      if (uri != null) {
                        await launchUrl(
                          uri,
                          mode: LaunchMode.externalApplication,
                        );
                      }
                    },
                    child: Text(l10n.learnMore),
                  ),
                if (state.errorRetryable)
                  TextButton(
                    onPressed: controller.retryPrompt,
                    child: Text(l10n.retry),
                  ),
              ],
            ),
          Expanded(
            child: ChatMessageList(
              turns: state.turns,
              userPrompt: state.userPrompt,
              assistantText: state.assistantText,
              toolCalls: state.toolCalls,
              thinkingText: state.thinkingText,
              thinkingCompleted: state.thinkingCompleted,
              thinkingDurationMs: state.thinkingDurationMs,
              activityExpanded: state.isBusy,
            ),
          ),
          ChatComposer(
            enabled: !state.isBusy,
            isBusy: state.isBusy,
            mode: ComposerInteractionMode.fromApi(state.mode),
            images: state.pendingImages,
            selectedSkills: state.selectedSkills,
            onModeSelected: controller.setInteractionMode,
            onPickImages: controller.pickImages,
            onRemoveImage: controller.removePendingImage,
            onSkillsChanged: controller.setSelectedSkills,
            onSend: controller.sendPayload,
            onStop: controller.stop,
          ),
        ],
      ),
    );
  }
}

class _ChatInlineBanner extends StatelessWidget {
  const _ChatInlineBanner({
    required this.leading,
    required this.content,
    this.actions = const [],
  });

  final Widget leading;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHigh,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingSm,
          AppTokens.spacingMd,
          AppTokens.spacingSm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            leading,
            const SizedBox(width: AppTokens.spacingMd),
            Expanded(child: content),
            for (final action in actions) action,
          ],
        ),
      ),
    );
  }
}
