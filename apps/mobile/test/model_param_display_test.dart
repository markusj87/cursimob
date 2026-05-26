import 'package:cursimob/features/chat/domain/run_event.dart';
import 'package:cursimob/features/chat/presentation/model_param_display.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const model = ModelItem(
    id: 'composer-2.5',
    displayName: 'Composer 2.5',
    parameters: [
      ModelParameterDefinition(
        id: 'context',
        displayName: 'Context',
        values: [
          ModelParameterValue(value: '300k', displayName: '300K'),
          ModelParameterValue(value: '1m', displayName: '1M'),
        ],
      ),
      ModelParameterDefinition(
        id: 'effort',
        displayName: 'Effort',
        values: [ModelParameterValue(value: 'max', displayName: 'Max')],
      ),
      ModelParameterDefinition(
        id: 'fast',
        displayName: 'Fast',
        values: [
          ModelParameterValue(value: 'false', displayName: 'false'),
          ModelParameterValue(value: 'true', displayName: 'Fast'),
        ],
      ),
    ],
  );

  test('returns display labels in parameter order', () {
    expect(
      modelParamDisplayLabels(model, const [
        ModelParameterValue(id: 'context', value: '1m'),
        ModelParameterValue(id: 'effort', value: 'max'),
        ModelParameterValue(id: 'fast', value: 'true'),
      ]),
      ['1M', 'Max', 'Fast'],
    );
  });

  test('hides false boolean selections', () {
    expect(
      modelParamDisplayLabels(model, const [
        ModelParameterValue(id: 'context', value: '300k'),
        ModelParameterValue(id: 'fast', value: 'false'),
      ]),
      ['300K'],
    );
  });

  test('returns empty list when model is null', () {
    expect(modelParamDisplayLabels(null, const []), isEmpty);
  });

  test('capitalizes boolean parameter option labels', () {
    expect(modelParameterOptionLabel('false', 'false'), 'False');
    expect(modelParameterOptionLabel('true'), 'True');
    expect(modelParameterOptionLabel('fast', 'Fast'), 'Fast');
  });

  test('maps icon tokens to icons and hides raw token text', () {
    expect(isCursorParameterIconToken(':icon-brain:'), isTrue);
    expect(isCursorParameterIconToken('Thinking'), isFalse);
    expect(cursorParameterIcon(':icon-brain:'), Icons.psychology_outlined);
    expect(modelParameterOptionLabel('true', ':icon-brain:'), isEmpty);
  });

  test('shows parameter name in header when thinking icon option is selected', () {
    const thinkingModel = ModelItem(
      id: 'claude-sonnet-4.6',
      displayName: 'Sonnet 4.6',
      parameters: [
        ModelParameterDefinition(
          id: 'thinking',
          displayName: 'Thinking',
          values: [
            ModelParameterValue(value: 'false', displayName: 'false'),
            ModelParameterValue(value: 'true', displayName: ':icon-brain:'),
          ],
        ),
      ],
    );

    expect(
      modelParamDisplayLabels(thinkingModel, const [
        ModelParameterValue(id: 'thinking', value: 'true'),
      ]),
      ['Thinking'],
    );
    expect(
      modelParamDisplayLabels(thinkingModel, const [
        ModelParameterValue(
          id: 'thinking',
          value: 'true',
          displayName: ':icon-brain:',
        ),
      ]),
      ['Thinking'],
    );
  });
}
