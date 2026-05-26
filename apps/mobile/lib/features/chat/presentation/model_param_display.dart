import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:flutter/material.dart';

final _cursorIconToken = RegExp(r'^:icon-([\w-]+):$');

/// Whether [label] is a Cursor API icon token such as `:icon-brain:`.
bool isCursorParameterIconToken(String? label) {
  if (label == null || label.isEmpty) return false;
  return _cursorIconToken.hasMatch(label.trim());
}

/// Maps Cursor API icon tokens to Material icons for parameter chips.
IconData? cursorParameterIcon(String? label) {
  if (!isCursorParameterIconToken(label)) return null;
  final match = _cursorIconToken.firstMatch(label!.trim());
  final name = match?.group(1);
  return switch (name) {
    'brain' => Icons.psychology_outlined,
    _ => Icons.circle_outlined,
  };
}

/// Resolves selected model parameters to short labels for the chat header.
List<String> modelParamDisplayLabels(
  ModelItem? model,
  List<ModelParameterValue> selectedParams,
) {
  if (model == null || selectedParams.isEmpty) {
    return const [];
  }

  final selectedById = {
    for (final param in selectedParams)
      if (param.id != null) param.id!: param,
  };

  final labels = <String>[];
  for (final definition in model.parameters) {
    final selected = selectedById[definition.id];
    if (selected == null) continue;

    final label = _labelForSelectedParam(definition, selected);
    if (label == null || label.isEmpty) continue;
    labels.add(label);
  }

  return labels;
}

String? _labelForSelectedParam(
  ModelParameterDefinition definition,
  ModelParameterValue selected,
) {
  if (selected.displayName != null && selected.displayName!.isNotEmpty) {
    if (isCursorParameterIconToken(selected.displayName)) {
      return definition.displayName;
    }
    final label = modelParameterOptionLabel(
      selected.value,
      selected.displayName,
    );
    return _shouldHideLabel(label) ? null : label;
  }

  for (final option in definition.values) {
    if (option.value == selected.value) {
      if (isCursorParameterIconToken(option.displayName)) {
        return definition.displayName;
      }
      final label = modelParameterOptionLabel(option.value, option.displayName);
      return _shouldHideLabel(label) ? null : label;
    }
  }

  final fallback = modelParameterOptionLabel(selected.value);
  return _shouldHideLabel(fallback) ? null : fallback;
}

/// User-facing label for a model parameter option chip or picker row.
String modelParameterOptionLabel(String value, [String? displayName]) {
  if (isCursorParameterIconToken(displayName)) {
    return '';
  }

  final label = displayName != null && displayName.isNotEmpty
      ? displayName
      : value;
  final normalized = label.trim().toLowerCase();
  if (normalized == 'true') return 'True';
  if (normalized == 'false') return 'False';
  return label;
}

/// Screen-reader label when the chip shows an icon instead of text.
String modelParameterOptionAccessibilityLabel(
  String value, {
  String? displayName,
  String? parameterDisplayName,
}) {
  if (isCursorParameterIconToken(displayName)) {
    return parameterDisplayName ?? 'On';
  }
  final label = modelParameterOptionLabel(value, displayName);
  return label.isEmpty ? value : label;
}

class ModelParameterOptionChipLabel extends StatelessWidget {
  const ModelParameterOptionChipLabel({
    super.key,
    required this.value,
    this.displayName,
  });

  final String value;
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final icon = cursorParameterIcon(displayName);
    final text = modelParameterOptionLabel(value, displayName);

    if (icon != null) {
      if (text.isEmpty) {
        return Icon(icon, size: 18);
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 4),
          Text(text),
        ],
      );
    }

    return Text(text);
  }
}

bool _shouldHideLabel(String label) {
  final normalized = label.trim().toLowerCase();
  return normalized == 'false' || normalized == 'true';
}

class ChatModelSubtitle extends StatelessWidget {
  const ChatModelSubtitle({
    super.key,
    required this.modelName,
    required this.paramLabels,
  });

  final String modelName;
  final List<String> paramLabels;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final baseStyle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    if (paramLabels.isEmpty) {
      return Text(modelName, style: baseStyle, maxLines: 1);
    }

    return Text.rich(
      TextSpan(
        style: baseStyle,
        children: [
          TextSpan(text: modelName),
          for (final label in paramLabels) ...[
            const TextSpan(text: ' · '),
            TextSpan(
              text: label,
              style: baseStyle?.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}
