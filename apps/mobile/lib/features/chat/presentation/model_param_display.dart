import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:flutter/material.dart';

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
    return selected.displayName;
  }

  for (final option in definition.values) {
    if (option.value == selected.value) {
      final label = option.displayName ?? option.value;
      return _shouldHideLabel(label) ? null : label;
    }
  }

  return _shouldHideLabel(selected.value) ? null : selected.value;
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
