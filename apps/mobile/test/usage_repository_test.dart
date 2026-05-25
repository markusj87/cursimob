import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UsageDashboard parses dashboard payload', () {
    final dashboard = UsageDashboard.fromJson({
      'periodDays': 30,
      'periodStart': '2026-04-25T00:00:00.000Z',
      'periodEnd': '2026-05-25T00:00:00.000Z',
      'totalTokensIn': 1200,
      'totalTokensOut': 800,
      'totalTokens': 2000,
      'totalCostUsd': 1.25,
      'runCount': 3,
      'budget': {
        'id': 'budget-1',
        'tokenCeiling': 100000,
        'period': 'daily',
        'warnAtPct': 80,
        'tokensUsed': 2000,
        'percentUsed': 2,
      },
      'recentRuns': [
        {
          'id': 'run-1',
          'createdAt': '2026-05-24T12:00:00.000Z',
          'status': 'done',
          'tokensIn': 500,
          'tokensOut': 300,
          'totalTokens': 800,
          'costUsd': 0.42,
          'promptPreview': 'Fix login bug',
        },
      ],
    });

    expect(dashboard.totalTokens, 2000);
    expect(dashboard.totalCostUsd, 1.25);
    expect(dashboard.budget?.percentUsed, 2);
    expect(dashboard.recentRuns, hasLength(1));
    expect(dashboard.recentRuns.first.promptPreview, 'Fix login bug');
  });
}
