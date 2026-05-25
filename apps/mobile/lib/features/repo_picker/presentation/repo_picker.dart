import 'package:cursimob/app/localization.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/design/widgets/empty_state.dart';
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
  final _searchController = TextEditingController();
  final _branchSearchController = TextEditingController();
  final _manualBranchController = TextEditingController();
  String? _selectedRepo;
  String? _selectedBranch;
  List<RepoItem> _repos = [];
  List<String> _branches = [];
  List<String> _suggestedBranches = [];
  bool _manualBranchEntry = false;
  bool _loading = true;
  bool _branchesLoading = false;
  String _query = '';
  String _branchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadRepos();
    _manualBranchController.addListener(_onManualBranchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _branchSearchController.dispose();
    _manualBranchController.dispose();
    super.dispose();
  }

  Future<void> _loadRepos() async {
    final result = await ref.read(reposRepositoryProvider).listRepos();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _repos = result.valueOrNull?.items ?? [];
    });
  }

  Future<void> _loadBranches(String repoUrl) async {
    setState(() {
      _branchesLoading = true;
      _branches = [];
      _suggestedBranches = [];
      _manualBranchEntry = false;
      _selectedBranch = null;
      _branchQuery = '';
      _branchSearchController.clear();
      _manualBranchController.clear();
    });
    _notify();

    final result = await ref.read(reposRepositoryProvider).listBranches(repoUrl);
    if (!mounted) return;

    if (result.isErr) {
      setState(() {
        _branchesLoading = false;
        _manualBranchEntry = true;
      });
      return;
    }

    final payload = result.valueOrNull;
    setState(() {
      _branchesLoading = false;
      _branches = payload?.items ?? [];
      _suggestedBranches = payload?.suggestedBranches ?? [];
      _manualBranchEntry =
          payload?.manualEntry == true || (payload?.items.isEmpty ?? true);
      if (!_manualBranchEntry) {
        final defaultBranch = payload?.defaultBranch;
        if (defaultBranch != null && _branches.contains(defaultBranch)) {
          _selectedBranch = defaultBranch;
        } else if (_branches.length == 1) {
          _selectedBranch = _branches.first;
        }
      }
    });
    _notify();
  }

  void _onManualBranchChanged() {
    final value = _manualBranchController.text.trim();
    setState(() => _selectedBranch = value.isEmpty ? null : value);
    _notify();
  }

  List<RepoItem> get _filteredRepos {
    final trimmed = _query.trim().toLowerCase();
    if (trimmed.isEmpty) return _repos;
    return _repos.where((repo) {
      final name = repoNameFromUrl(repo.url).toLowerCase();
      return name.contains(trimmed) || repo.url.toLowerCase().contains(trimmed);
    }).toList();
  }

  List<String> get _filteredBranches {
    final trimmed = _branchQuery.trim().toLowerCase();
    if (trimmed.isEmpty) return _branches;
    return _branches
        .where((branch) => branch.toLowerCase().contains(trimmed))
        .toList();
  }

  void _notify() =>
      widget.onSelectionChanged?.call(_selectedRepo, _selectedBranch);

  Widget _branchPicker(BuildContext context, String repoUrl) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    if (_branchesLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: AppTokens.spacingLg),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(
        AppTokens.spacingLg + AppTokens.spacingXl,
        0,
        AppTokens.spacingLg,
        AppTokens.spacingMd,
      ),
      padding: const EdgeInsets.all(AppTokens.spacingMd),
      decoration: BoxDecoration(
        color: ext.surfaceHigh,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.alt_route_rounded, size: 14, color: ext.textSecondary),
              const SizedBox(width: AppTokens.spacingXs),
              Text(
                l10n.selectBranch.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: ext.textSecondary,
                ),
              ),
            ],
          ),
          if (_manualBranchEntry) ...[
            const SizedBox(height: AppTokens.spacingSm),
            Text(
              l10n.branchesLoadFailed,
              style: theme.textTheme.bodySmall?.copyWith(
                color: ext.textSecondary,
              ),
            ),
            if (_suggestedBranches.isNotEmpty) ...[
              const SizedBox(height: AppTokens.spacingSm),
              Wrap(
                spacing: AppTokens.spacingSm,
                runSpacing: AppTokens.spacingSm,
                children: _suggestedBranches.map((branch) {
                  return ActionChip(
                    label: Text(branch),
                    onPressed: () {
                      _manualBranchController.text = branch;
                      setState(() => _selectedBranch = branch);
                      _notify();
                    },
                  );
                }).toList(),
              ),
            ],
            const SizedBox(height: AppTokens.spacingSm),
            TextField(
              controller: _manualBranchController,
              decoration: InputDecoration(
                hintText: l10n.branchManualHint,
                labelText: l10n.branchName,
                isDense: true,
              ),
            ),
          ] else ...[
            const SizedBox(height: AppTokens.spacingSm),
            TextField(
              controller: _branchSearchController,
              decoration: InputDecoration(
                hintText: l10n.searchBranches,
                prefixIcon: const Icon(Icons.search_rounded, size: 18),
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.spacingMd,
                  vertical: AppTokens.spacingSm + 2,
                ),
                suffixIcon: _branchQuery.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 16),
                        onPressed: () {
                          _branchSearchController.clear();
                          setState(() => _branchQuery = '');
                        },
                      ),
              ),
              onChanged: (value) => setState(() => _branchQuery = value),
            ),
            const SizedBox(height: AppTokens.spacingSm),
            if (_filteredBranches.isEmpty)
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: AppTokens.spacingMd),
                child: Text(
                  l10n.noBranchMatches,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ext.textSecondary,
                  ),
                ),
              )
            else
              Wrap(
                spacing: AppTokens.spacingSm,
                runSpacing: AppTokens.spacingSm,
                children: _filteredBranches
                    .map(
                      (branch) => ChoiceChip(
                        label: Text(branch),
                        selected: _selectedBranch == branch,
                        onSelected: (selected) {
                          if (!selected) return;
                          setState(() => _selectedBranch = branch);
                          _notify();
                        },
                      ),
                    )
                    .toList(),
              ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final filtered = _filteredRepos;

    Widget content;
    if (_loading) {
      content = const Center(child: CircularProgressIndicator());
    } else if (_repos.isEmpty) {
      content = EmptyState(
        icon: Icons.source_outlined,
        title: l10n.noRepoMatches,
      );
    } else {
      content = ListView(
        controller: widget.scrollController,
        padding: const EdgeInsets.fromLTRB(
          AppTokens.spacingLg,
          AppTokens.spacingMd,
          AppTokens.spacingLg,
          AppTokens.spacingXxl,
        ),
        children: [
          Text(
            l10n.selectRepo,
            style: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: AppTokens.spacingMd),
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: l10n.searchRepos,
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              isDense: true,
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
          const SizedBox(height: AppTokens.spacingMd),
          if (filtered.isEmpty)
            Padding(
              padding:
                  const EdgeInsets.symmetric(vertical: AppTokens.spacingXxl),
              child: Center(
                child: Text(
                  l10n.noRepoMatches,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: ext.textSecondary,
                  ),
                ),
              ),
            )
          else
            ...filtered.expand((repo) sync* {
              final selected = _selectedRepo == repo.url;
              yield _RepoTile(
                name: repoNameFromUrl(repo.url),
                url: repo.url,
                selected: selected,
                onTap: () {
                  setState(() => _selectedRepo = repo.url);
                  _loadBranches(repo.url);
                },
              );
              if (selected) yield _branchPicker(context, repo.url);
            }),
        ],
      );
    }

    if (widget.embedded) return content;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.repo)),
      body: content,
    );
  }
}

class _RepoTile extends StatelessWidget {
  const _RepoTile({
    required this.name,
    required this.url,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String url;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.spacingSm),
      child: Material(
        color: selected ? ext.accentSoft : ext.surfaceElevated,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          child: Container(
            padding: const EdgeInsets.all(AppTokens.spacingMd),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTokens.radiusMd),
              border: Border.all(
                color: selected
                    ? theme.colorScheme.primary.withValues(alpha: 0.5)
                    : ext.border,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: selected
                        ? theme.colorScheme.primary.withValues(alpha: 0.18)
                        : ext.surfaceHigh,
                    borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                  ),
                  child: Icon(
                    Icons.folder_outlined,
                    size: 18,
                    color: selected
                        ? theme.colorScheme.primary
                        : ext.textSecondary,
                  ),
                ),
                const SizedBox(width: AppTokens.spacingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: theme.textTheme.titleSmall),
                      Text(
                        url,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ext.textMuted,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected
                      ? theme.colorScheme.primary
                      : ext.textMuted,
                  size: 18,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
