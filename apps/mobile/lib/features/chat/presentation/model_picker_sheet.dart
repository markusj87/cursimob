import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/tokens.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:flutter/material.dart';

Future<void> showModelPickerSheet(
  BuildContext context, {
  required List<ModelItem> models,
  required String? selectedId,
  required ValueChanged<String?> onSelected,
}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      final l10n = context.l10n;
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppTokens.spacingLg),
              child: Text(l10n.modelPicker, style: Theme.of(context).textTheme.titleMedium),
            ),
            ...models.map(
              (model) => RadioListTile<String>(
                title: Text(model.displayName),
                subtitle: model.description != null ? Text(model.description!) : null,
                value: model.id,
                groupValue: selectedId,
                onChanged: (value) {
                  onSelected(value);
                  Navigator.of(context).pop();
                },
              ),
            ),
            if (models.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppTokens.spacingLg),
                child: Text(l10n.errorGeneric),
              ),
          ],
        ),
      );
    },
  );
}
