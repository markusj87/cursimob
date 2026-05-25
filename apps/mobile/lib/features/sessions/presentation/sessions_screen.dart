import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/core/result/error_display.dart';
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

class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final agentsAsync = ref.watch(agentsListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sessions),
        actions: [
          IconButton(
            icon: const Icon(Icons.key_outlined),
            tooltip: l10n.keysSettings,
            onPressed: () => context.push('/keys'),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart_outlined),
            tooltip: l10n.usage,
            onPressed: () => context.push('/usage'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: l10n.logout,
            onPressed: () async {
              await ref.read(authRepositoryProvider).logout();
              ref.invalidate(authSessionProvider);
              if (context.mounted) context.go('/');
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createSession(context, ref),
        icon: const Icon(Icons.add),
        label: Text(l10n.newSession),
      ),
      body: agentsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Center(child: Text(l10n.errorGeneric)),
        data: (agents) {
          if (agents.isEmpty) {
            return Center(child: Text(l10n.noSessions));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppTokens.spacingLg),
            itemCount: agents.length,
            separatorBuilder: (_, __) =>
                const SizedBox(height: AppTokens.spacingSm),
            itemBuilder: (context, index) {
              final agent = agents[index];
              return Card(
                child: ListTile(
                  title: Text(agent.title),
                  subtitle: Text(
                    '${repoNameFromUrl(agent.repoUrl)} · ${agent.baseBranch}',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/chat/${agent.id}'),
                ),
              );
            },
          );
        },
      ),
    );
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
