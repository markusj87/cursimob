import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class RepoPicker extends ConsumerStatefulWidget {
  const RepoPicker({
    super.key,
    this.embedded = false,
    this.scrollController,
    this.onSelectionChanged,
  });

  final bool embedded;
  final ScrollController? scrollController;
  final void Function(String? repo, String? branch)? onSelectionChanged;

  @override
  ConsumerState<RepoPicker> createState() => _RepoPickerState();
}

class _RepoPickerState extends ConsumerState<RepoPicker> {
  String? _selectedRepo;
  String? _selectedBranch;
  List<RepoItem> _repos = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadRepos();
  }

  Future<void> _loadRepos() async {
    final result = await ref.read(reposRepositoryProvider).listRepos();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _repos = result.valueOrNull?.items ?? [];
    });
  }

  void _notify() => widget.onSelectionChanged?.call(_selectedRepo, _selectedBranch);

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final content = _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            controller: widget.scrollController,
            padding: const EdgeInsets.all(AppTokens.spacingLg),
            children: [
              Text(l10n.selectRepo, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppTokens.spacingSm),
              ..._repos.map(
                (repo) => RadioListTile<String>(
                  title: Text(repoNameFromUrl(repo.url)),
                  subtitle: Text(repo.url),
                  value: repo.url,
                  groupValue: _selectedRepo,
                  onChanged: (value) {
                    setState(() {
                      _selectedRepo = value;
                      _selectedBranch = null;
                    });
                    _notify();
                  },
                ),
              ),
              if (_selectedRepo != null) ...[
                const SizedBox(height: AppTokens.spacingXl),
                Text(l10n.selectBranch,
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppTokens.spacingSm),
                ...defaultBranches.map(
                  (branch) => RadioListTile<String>(
                    title: Text(branch),
                    value: branch,
                    groupValue: _selectedBranch,
                    onChanged: (value) {
                      setState(() => _selectedBranch = value);
                      _notify();
                    },
                  ),
                ),
              ],
            ],
          );

    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.repo)),
      body: content,
    );
  }
}
