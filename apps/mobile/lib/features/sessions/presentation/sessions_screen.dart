import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/core/result/error_display.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/app_card.dart';
import 'package:cursimob/design/widgets/empty_state.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:cursimob/features/repo_picker/presentation/repo_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final agentsListProvider = FutureProvider<List<Agent>>((ref) async {
  final result = await ref.watch(agentsRepositoryProvider).listAgents();
  if (result.isErr) {
    throw result.errorOrNull!;
  }
  return result.valueOrNull ?? [];
});

class SessionsScreen extends ConsumerStatefulWidget {
  const SessionsScreen({super.key});

  @override
  ConsumerState<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends ConsumerState<SessionsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final agentsAsync = ref.watch(agentsListProvider);
    final profile = ref.watch(userProfileProvider).valueOrNull;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async => ref.invalidate(agentsListProvider),
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.spacingLg,
                    AppTokens.spacingMd,
                    AppTokens.spacingLg,
                    AppTokens.spacingSm,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.sessions,
                              style: theme.textTheme.displayMedium,
                            ),
                            const SizedBox(height: AppTokens.spacingXs),
                            Text(
                              profile?.email ?? l10n.sessionsSubtitle,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: ext.textSecondary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      _CircleIconButton(
                        icon: Icons.settings_outlined,
                        tooltip: l10n.settings,
                        onPressed: () => context.push('/settings'),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.spacingLg,
                    AppTokens.spacingMd,
                    AppTokens.spacingLg,
                    AppTokens.spacingMd,
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: l10n.searchSessions,
                      prefixIcon: const Icon(Icons.search_rounded, size: 20),
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.spacingLg,
                        vertical: AppTokens.spacingMd,
                      ),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                    onChanged: (value) => setState(() => _query = value),
                  ),
                ),
              ),
              agentsAsync.when(
                loading: () => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, __) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: l10n.errorGeneric,
                    action: OutlinedButton(
                      onPressed: () => ref.invalidate(agentsListProvider),
                      child: Text(l10n.retry),
                    ),
                  ),
                ),
                data: (agents) {
                  final filtered = _filter(agents);
                  if (agents.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.rocket_launch_rounded,
                        title: l10n.noSessions,
                        description: l10n.noSessionsBody,
                        action: ElevatedButton.icon(
                          onPressed: () => _createSession(context, ref),
                          icon: const Icon(Icons.add_rounded, size: 20),
                          label: Text(l10n.newSession),
                        ),
                      ),
                    );
                  }
                  if (filtered.isEmpty) {
                    return SliverFillRemaining(
                      hasScrollBody: false,
                      child: EmptyState(
                        icon: Icons.search_off_rounded,
                        title: l10n.noRepoMatches,
                      ),
                    );
                  }
                  return SliverPadding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.spacingLg,
                      0,
                      AppTokens.spacingLg,
                      AppTokens.spacing3xl + AppTokens.spacing3xl,
                    ),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) =>
                          const SizedBox(height: AppTokens.spacingMd),
                      itemBuilder: (context, index) {
                        return _SessionCard(
                          agent: filtered[index],
                          onArchive: () => _archiveSession(
                            context,
                            ref,
                            filtered[index].id,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createSession(context, ref),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.newSession),
      ),
    );
  }

  List<Agent> _filter(List<Agent> agents) {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return agents;
    return agents.where((agent) {
      final title = agent.title.toLowerCase();
      final repo = repoNameFromUrl(agent.repoUrl).toLowerCase();
      return title.contains(trimmed) || repo.contains(trimmed);
    }).toList();
  }

  Future<void> _createSession(BuildContext context, WidgetRef ref) async {
    final selection = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const RepoPickerSheet(),
    );
    if (selection == null || !context.mounted) return;
    final (repo, branch) = selection;
    final result = await ref.read(agentsRepositoryProvider).createAgent(
          repoUrl: repo,
          baseBranch: branch,
          title: repoNameFromUrl(repo),
        );
    if (!context.mounted) return;
    final agent = result.valueOrNull;
    if (agent != null) {
      ref.invalidate(agentsListProvider);
      context.push('/chat/${agent.id}');
      return;
    }
    final error = result.errorOrNull;
    if (error != null && context.mounted) {
      showAppErrorSnackBar(context, error);
    }
  }

  Future<void> _archiveSession(
    BuildContext context,
    WidgetRef ref,
    String agentId,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.archiveSessionTitle),
        content: Text(l10n.archiveSessionBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.archiveSessionConfirm),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    final result = await ref.read(agentsRepositoryProvider).archiveAgent(agentId);
    if (!context.mounted) return;
    if (result.isOk) {
      ref.invalidate(agentsListProvider);
      return;
    }
    final error = result.errorOrNull;
    if (error != null) {
      showAppErrorSnackBar(context, error);
    }
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.agent, required this.onArchive});

  final Agent agent;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return AppCard(
      onTap: () => context.push('/chat/${agent.id}'),
      padding: const EdgeInsets.all(AppTokens.spacingLg),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: ext.accentSoft,
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            ),
            child: Icon(
              Icons.folder_outlined,
              color: theme.colorScheme.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: AppTokens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agent.title,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(
                      Icons.commit_rounded,
                      size: 12,
                      color: ext.textMuted,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        '${repoNameFromUrl(agent.repoUrl)} · ${agent.baseBranch}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ext.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<_SessionMenuAction>(
            tooltip: l10n.archiveSession,
            onSelected: (action) {
              if (action == _SessionMenuAction.archive) {
                onArchive();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: _SessionMenuAction.archive,
                child: Text(l10n.archiveSession),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

enum _SessionMenuAction { archive }

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.onPressed,
    this.tooltip,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    final ext = AppThemeExtension.of(context);
    final button = Material(
      color: ext.surfaceElevated,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        side: BorderSide(color: ext.border),
      ),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.spacingSm + 2),
          child: Icon(icon, size: 20),
        ),
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class RepoPickerSheet extends StatelessWidget {
  const RepoPickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return RepoPicker(
          scrollController: scrollController,
          onSelectionChanged: (repo, branch) {
            if (repo != null && branch != null) {
              Navigator.of(context).pop((repo, branch));
            }
          },
        );
      },
    );
  }
}
