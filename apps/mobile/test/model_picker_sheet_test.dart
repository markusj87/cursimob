import 'package:cursimob/app/localization.dart';
import 'package:cursimob/design/theme.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/model_picker_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('model picker scrolls without overflowing', (tester) async {
    final models = List.generate(
      24,
      (index) => ModelItem(
        id: 'model-$index',
        displayName: 'Model $index',
        description: 'Description $index',
      ),
    );

    await tester.binding.setSurfaceSize(const Size(390, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        onPressed: (context) => showModelPickerSheet(
          context,
          models: models,
          selectedId: 'model-1',
          selectedParams: const [],
          onSelected: (_, __) async {},
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Model 23'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('Model 23'),
      500,
      scrollable: find.byType(Scrollable).last,
    );

    expect(find.text('Model 23'), findsOneWidget);
  });

  testWidgets('model picker applies selected model parameters', (tester) async {
    String? selectedModel;
    var selectedParams = const <ModelParameterValue>[];

    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        onPressed: (context) => showModelPickerSheet(
          context,
          models: const [
            ModelItem(
              id: 'gpt-5.5',
              displayName: 'GPT-5.5',
              parameters: [
                ModelParameterDefinition(
                  id: 'reasoning_effort',
                  displayName: 'Reasoning',
                  values: [
                    ModelParameterValue(value: 'medium', displayName: 'Medium'),
                    ModelParameterValue(
                      value: 'extra_high',
                      displayName: 'Extra High',
                    ),
                  ],
                ),
                ModelParameterDefinition(
                  id: 'context',
                  displayName: 'Context',
                  values: [
                    ModelParameterValue(value: '272k', displayName: '272K'),
                    ModelParameterValue(value: '1m', displayName: '1M'),
                  ],
                ),
              ],
            ),
          ],
          selectedId: null,
          selectedParams: const [],
          onSelected: (modelId, params) async {
            selectedModel = modelId;
            selectedParams = params;
          },
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('GPT-5.5'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Extra High'));
    await tester.tap(find.text('1M'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(selectedModel, 'gpt-5.5');
    expect(selectedParams, [
      const ModelParameterValue(id: 'reasoning_effort', value: 'extra_high'),
      const ModelParameterValue(id: 'context', value: '1m'),
    ]);
  });

  testWidgets('model picker filters models by search query', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        onPressed: (context) => showModelPickerSheet(
          context,
          models: const [
            ModelItem(id: 'gpt-5.5', displayName: 'GPT-5.5'),
            ModelItem(id: 'composer-2.5', displayName: 'Composer 2.5'),
          ],
          selectedId: null,
          selectedParams: const [],
          onSelected: (_, __) async {},
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'composer');
    await tester.pumpAndSettle();

    expect(find.text('Composer 2.5'), findsOneWidget);
    expect(find.text('GPT-5.5'), findsNothing);
  });

  testWidgets('model picker shows False with capital F', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        onPressed: (context) => showModelPickerSheet(
          context,
          models: const [
            ModelItem(
              id: 'composer-2.5',
              displayName: 'Composer 2.5',
              parameters: [
                ModelParameterDefinition(
                  id: 'fast',
                  displayName: 'Fast',
                  values: [
                    ModelParameterValue(value: 'false', displayName: 'false'),
                    ModelParameterValue(value: 'true', displayName: 'Fast'),
                  ],
                ),
              ],
            ),
          ],
          selectedId: 'composer-2.5',
          selectedParams: const [
            ModelParameterValue(id: 'fast', value: 'false'),
          ],
          onSelected: (_, __) async {},
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('False'), findsOneWidget);
    expect(find.text('false'), findsNothing);
  });

  testWidgets('model picker renders thinking icon token as icon', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      _Harness(
        onPressed: (context) => showModelPickerSheet(
          context,
          models: const [
            ModelItem(
              id: 'claude-sonnet-4.6',
              displayName: 'Sonnet 4.6',
              parameters: [
                ModelParameterDefinition(
                  id: 'thinking',
                  displayName: 'Thinking',
                  values: [
                    ModelParameterValue(value: 'false', displayName: 'false'),
                    ModelParameterValue(
                      value: 'true',
                      displayName: ':icon-brain:',
                    ),
                  ],
                ),
              ],
            ),
          ],
          selectedId: 'claude-sonnet-4.6',
          selectedParams: const [
            ModelParameterValue(id: 'thinking', value: 'false'),
          ],
          onSelected: (_, __) async {},
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text(':icon-brain:'), findsNothing);
    expect(
      find.descendant(
        of: find.byType(ChoiceChip),
        matching: find.byIcon(Icons.psychology_outlined),
      ),
      findsOneWidget,
    );
  });
}

class _Harness extends StatelessWidget {
  const _Harness({required this.onPressed});

  final void Function(BuildContext context) onPressed;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      localizationsDelegates: AppLocalization.localizationsDelegates,
      supportedLocales: AppLocalization.supportedLocales,
      home: Builder(
        builder: (context) => Scaffold(
          body: Center(
            child: ElevatedButton(
              onPressed: () => onPressed(context),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
  }
}
