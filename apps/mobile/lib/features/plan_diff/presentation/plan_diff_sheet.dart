import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/presentation/chat_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

Future<void> showPlanDiffSheet(BuildContext context, ChatState state) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => PlanDiffSheet(state: state),
  );
}

class PlanDiffSheet extends StatelessWidget {
  const PlanDiffSheet({super.key, required this.state});

  final ChatState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tabs = <Widget>[];
    final views = <Widget>[];

    if (state.planMarkdown != null) {
      tabs.add(Tab(text: l10n.plan));
      views.add(
        Markdown(
          data: state.planMarkdown!,
          padding: const EdgeInsets.all(AppTokens.spacingLg),
        ),
      );
    }
    if (state.diffs.isNotEmpty) {
      tabs.add(Tab(text: l10n.diff));
      views.add(
        ListView.builder(
          padding: const EdgeInsets.all(AppTokens.spacingLg),
          itemCount: state.diffs.length,
          itemBuilder: (context, index) {
            final (path, patch) = state.diffs[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.spacingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(path, style: AppTokens.titleMedium),
                  const SizedBox(height: AppTokens.spacingSm),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTokens.spacingMd),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .extension<AppThemeExtension>()
                          ?.codeBg,
                      borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                    ),
                    child: _ColoredDiffText(patch: patch),
                  ),
                ],
              ),
            );
          },
        ),
      );
    }
    if (state.prUrl != null) {
      tabs.add(Tab(text: l10n.prOpen));
      views.add(
        Padding(
          padding: const EdgeInsets.all(AppTokens.spacingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.prNumber(state.prNumber ?? 0),
                style: Theme.of(context).textTheme.titleLarge,
              ),
              if (state.prBranch != null)
                Text('${l10n.branch}: ${state.prBranch}'),
              const SizedBox(height: AppTokens.spacingMd),
              FilledButton.icon(
                onPressed: () async {
                  final uri = Uri.tryParse(state.prUrl!);
                  if (uri != null) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.open_in_new),
                label: Text(l10n.prOpen),
              ),
              const SizedBox(height: AppTokens.spacingSm),
              SelectableText(state.prUrl!),
            ],
          ),
        ),
      );
    }

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Material(
          child: DefaultTabController(
            length: tabs.length,
            child: Column(
              children: [
                TabBar(tabs: tabs),
                Expanded(child: TabBarView(children: views)),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ColoredDiffText extends StatelessWidget {
  const _ColoredDiffText({required this.patch});

  final String patch;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = theme.extension<AppThemeExtension>();
    final baseStyle = GoogleFonts.jetBrainsMono(textStyle: AppTokens.code);
    final addedColor = ext?.success ?? Colors.green.shade700;
    final removedColor = theme.colorScheme.error;

    return SelectableText.rich(
      TextSpan(
        children: [
          for (final line in patch.split('\n'))
            TextSpan(
              text: '$line\n',
              style: baseStyle.copyWith(
                color: switch (line) {
                  final value when value.startsWith('+') &&
                          !value.startsWith('+++') =>
                    addedColor,
                  final value when value.startsWith('-') &&
                          !value.startsWith('---') =>
                    removedColor,
                  _ => null,
                },
              ),
            ),
        ],
      ),
    );
  }
}
