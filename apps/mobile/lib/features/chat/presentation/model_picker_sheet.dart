import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/model_param_display.dart';
import 'package:flutter/material.dart';

Future<void> showModelPickerSheet(
  BuildContext context, {
  required List<ModelItem> models,
  required String? selectedId,
  required List<ModelParameterValue> selectedParams,
  required Future<void> Function(String? modelId, List<ModelParameterValue> params)
      onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return SafeArea(
        child: _ModelPickerSheetBody(
          models: models,
          selectedId: selectedId,
          selectedParams: selectedParams,
          onSelected: onSelected,
        ),
      );
    },
  );
}

class _ModelPickerSheetBody extends StatefulWidget {
  const _ModelPickerSheetBody({
    required this.models,
    required this.selectedId,
    required this.selectedParams,
    required this.onSelected,
  });

  final List<ModelItem> models;
  final String? selectedId;
  final List<ModelParameterValue> selectedParams;
  final Future<void> Function(String? modelId, List<ModelParameterValue> params)
  onSelected;

  @override
  State<_ModelPickerSheetBody> createState() => _ModelPickerSheetBodyState();
}

class _ModelPickerSheetBodyState extends State<_ModelPickerSheetBody> {
  late String? _selectedId = widget.selectedId;
  late Map<String, String> _selectedParams = {
    for (final param in widget.selectedParams)
      if (param.id != null) param.id!: param.value,
  };
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ModelItem> get _filteredModels {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return widget.models;
    }

    return widget.models.where((model) {
      if (model.displayName.toLowerCase().contains(query)) {
        return true;
      }
      if (model.id.toLowerCase().contains(query)) {
        return true;
      }
      final description = model.description;
      return description != null && description.toLowerCase().contains(query);
    }).toList();
  }

  bool get _showAutoOption {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return true;
    }
    final l10n = context.l10n;
    return l10n.modelAuto.toLowerCase().contains(query) ||
        l10n.modelAutoDescription.toLowerCase().contains(query);
  }

  ModelItem? get _selectedModel {
    for (final model in widget.models) {
      if (model.id == _selectedId) return model;
    }
    return null;
  }

  List<ModelParameterValue> _paramsForSelectedModel() {
    final model = _selectedModel;
    if (model == null) return const [];
    return [
      for (final definition in model.parameters)
        if (_selectedParams[definition.id] != null)
          ModelParameterValue(
            id: definition.id,
            value: _selectedParams[definition.id]!,
          ),
    ];
  }

  void _selectModel(String? modelId) {
    ModelItem? model;
    for (final item in widget.models) {
      if (item.id == modelId) {
        model = item;
        break;
      }
    }
    setState(() {
      _selectedId = modelId;
      _selectedParams = {
        if (model != null)
          for (final parameter in model.parameters)
            if (parameter.values.isNotEmpty)
              parameter.id: parameter.values.first.value,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    final filteredModels = _filteredModels;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      builder: (context, scrollController) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.spacingLg,
                AppTokens.spacingSm,
                AppTokens.spacingLg,
                AppTokens.spacingSm,
              ),
              child: Row(
                children: [
                  Icon(Icons.tune_rounded, size: 20, color: ext.textSecondary),
                  const SizedBox(width: AppTokens.spacingSm),
                  Text(l10n.modelPicker, style: theme.textTheme.titleMedium),
                ],
              ),
            ),
            Divider(height: 1, color: ext.border),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.spacingLg,
                AppTokens.spacingMd,
                AppTokens.spacingLg,
                AppTokens.spacingSm,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: l10n.searchModels,
                  prefixIcon: const Icon(Icons.search_rounded, size: 20),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.spacingLg,
                  AppTokens.spacingSm,
                  AppTokens.spacingLg,
                  AppTokens.spacingLg,
                ),
                children: [
                  if (_showAutoOption)
                    _ModelOptionTile(
                      title: l10n.modelAuto,
                      subtitle: l10n.modelAutoDescription,
                      icon: Icons.bolt_rounded,
                      selected: _selectedId == null,
                      onTap: () => _selectModel(null),
                    ),
                  if (_showAutoOption && filteredModels.isNotEmpty)
                    const SizedBox(height: AppTokens.spacingSm),
                  ...filteredModels.expand((model) sync* {
                    yield const SizedBox(height: AppTokens.spacingSm);
                    yield _ModelOptionTile(
                      title: model.displayName,
                      subtitle: model.description,
                      icon: Icons.psychology_outlined,
                      selected: _selectedId == model.id,
                      onTap: () => _selectModel(model.id),
                    );
                    if (_selectedId == model.id &&
                        model.parameters.isNotEmpty) {
                      yield Padding(
                        padding: const EdgeInsets.only(
                          top: AppTokens.spacingSm,
                          left: AppTokens.spacingMd,
                          right: AppTokens.spacingMd,
                        ),
                        child: _ModelParameterControls(
                          parameters: model.parameters,
                          selectedValues: _selectedParams,
                          onChanged: (id, value) {
                            setState(() => _selectedParams[id] = value);
                          },
                        ),
                      );
                    }
                  }),
                  if (widget.models.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(AppTokens.spacingLg),
                      child: Text(
                        l10n.errorGeneric,
                        style: theme.textTheme.bodyMedium,
                      ),
                    )
                  else if (filteredModels.isEmpty && !_showAutoOption)
                    Padding(
                      padding: const EdgeInsets.all(AppTokens.spacingLg),
                      child: Text(
                        l10n.noModelMatches,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: ext.textSecondary,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.spacingLg,
                AppTokens.spacingSm,
                AppTokens.spacingLg,
                AppTokens.spacingLg,
              ),
              child: ElevatedButton(
                onPressed: () async {
                  await widget.onSelected(
                    _selectedId,
                    _paramsForSelectedModel(),
                  );
                  if (context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                child: Text(l10n.apply),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ModelOptionTile extends StatelessWidget {
  const _ModelOptionTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);

    return Material(
      color: selected ? ext.accentSoft : ext.surfaceElevated,
      borderRadius: BorderRadius.circular(AppTokens.radiusMd),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        child: Container(
          padding: const EdgeInsets.all(AppTokens.spacingMd),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? theme.colorScheme.primary.withValues(alpha: 0.5)
                  : ext.border,
            ),
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primary.withValues(alpha: 0.2)
                      : ext.surfaceHigh,
                  borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                ),
                child: Icon(
                  icon,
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
                    Text(title, style: theme.textTheme.titleSmall),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ext.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                selected
                    ? Icons.check_circle_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: selected ? theme.colorScheme.primary : ext.textMuted,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ModelParameterControls extends StatelessWidget {
  const _ModelParameterControls({
    required this.parameters,
    required this.selectedValues,
    required this.onChanged,
  });

  final List<ModelParameterDefinition> parameters;
  final Map<String, String> selectedValues;
  final void Function(String id, String value) onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ext = AppThemeExtension.of(context);
    return Container(
      padding: const EdgeInsets.all(AppTokens.spacingMd),
      decoration: BoxDecoration(
        color: ext.surfaceHigh,
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        border: Border.all(color: ext.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            context.l10n.modelParameters.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: ext.textSecondary,
            ),
          ),
          const SizedBox(height: AppTokens.spacingSm),
          for (final parameter in parameters) ...[
            Text(
              parameter.displayName ?? parameter.id,
              style: theme.textTheme.bodySmall?.copyWith(
                color: ext.textSecondary,
              ),
            ),
            const SizedBox(height: AppTokens.spacingXs),
            Wrap(
              spacing: AppTokens.spacingSm,
              runSpacing: AppTokens.spacingSm,
              children: [
                for (final value in parameter.values)
                  ChoiceChip(
                    label: Semantics(
                      label: modelParameterOptionAccessibilityLabel(
                        value.value,
                        displayName: value.displayName,
                        parameterDisplayName: parameter.displayName,
                      ),
                      excludeSemantics: true,
                      child: ModelParameterOptionChipLabel(
                        value: value.value,
                        displayName: value.displayName,
                      ),
                    ),
                    selected: selectedValues[parameter.id] == value.value,
                    onSelected: (_) => onChanged(parameter.id, value.value),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.spacingMd),
          ],
        ],
      ),
    );
  }
}
