import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';

class UsageRunSummary {
  const UsageRunSummary({
    required this.id,
    required this.createdAt,
    required this.status,
    required this.tokensIn,
    required this.tokensOut,
    required this.totalTokens,
    required this.promptPreview,
    this.costUsd,
  });

  factory UsageRunSummary.fromJson(Map<String, dynamic> json) {
    return UsageRunSummary(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      status: json['status'] as String,
      tokensIn: json['tokensIn'] as int,
      tokensOut: json['tokensOut'] as int,
      totalTokens: json['totalTokens'] as int,
      costUsd: (json['costUsd'] as num?)?.toDouble(),
      promptPreview: json['promptPreview'] as String? ?? '',
    );
  }

  final String id;
  final DateTime createdAt;
  final String status;
  final int tokensIn;
  final int tokensOut;
  final int totalTokens;
  final double? costUsd;
  final String promptPreview;
}

class UsageBudgetStatus {
  const UsageBudgetStatus({
    required this.id,
    required this.tokenCeiling,
    required this.period,
    required this.warnAtPct,
    required this.tokensUsed,
    required this.percentUsed,
    this.agentId,
  });

  factory UsageBudgetStatus.fromJson(Map<String, dynamic> json) {
    return UsageBudgetStatus(
      id: json['id'] as String,
      agentId: json['agentId'] as String?,
      tokenCeiling: json['tokenCeiling'] as int,
      period: json['period'] as String,
      warnAtPct: json['warnAtPct'] as int,
      tokensUsed: json['tokensUsed'] as int,
      percentUsed: json['percentUsed'] as int,
    );
  }

  final String id;
  final String? agentId;
  final int tokenCeiling;
  final String period;
  final int warnAtPct;
  final int tokensUsed;
  final int percentUsed;
}

class UsageDashboard {
  const UsageDashboard({
    required this.periodDays,
    required this.totalTokensIn,
    required this.totalTokensOut,
    required this.totalTokens,
    required this.runCount,
    required this.recentRuns,
    this.periodStart,
    this.periodEnd,
    this.totalCostUsd,
    this.budget,
    this.recentRunsPage = 0,
    this.recentRunsPageSize = 10,
    this.recentRunsTotal = 0,
    this.recentRunsHasMore = false,
  });

  factory UsageDashboard.fromJson(Map<String, dynamic> json) {
    return UsageDashboard(
      periodDays: json['periodDays'] as int? ?? 30,
      periodStart: json['periodStart'] != null
          ? DateTime.tryParse(json['periodStart'] as String)
          : null,
      periodEnd: json['periodEnd'] != null
          ? DateTime.tryParse(json['periodEnd'] as String)
          : null,
      totalTokensIn: json['totalTokensIn'] as int,
      totalTokensOut: json['totalTokensOut'] as int,
      totalTokens: json['totalTokens'] as int? ??
          (json['totalTokensIn'] as int) + (json['totalTokensOut'] as int),
      totalCostUsd: (json['totalCostUsd'] as num?)?.toDouble(),
      runCount: json['runCount'] as int,
      budget: json['budget'] != null
          ? UsageBudgetStatus.fromJson(json['budget'] as Map<String, dynamic>)
          : null,
      recentRuns: (json['recentRuns'] as List<dynamic>? ?? const [])
          .map((item) => UsageRunSummary.fromJson(item as Map<String, dynamic>))
          .toList(),
      recentRunsPage: json['recentRunsPage'] as int? ?? 0,
      recentRunsPageSize: json['recentRunsPageSize'] as int? ?? 10,
      recentRunsTotal: json['recentRunsTotal'] as int? ?? json['runCount'] as int? ?? 0,
      recentRunsHasMore: json['recentRunsHasMore'] as bool? ?? false,
    );
  }

  final int periodDays;
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final int totalTokensIn;
  final int totalTokensOut;
  final int totalTokens;
  final double? totalCostUsd;
  final int runCount;
  final UsageBudgetStatus? budget;
  final List<UsageRunSummary> recentRuns;
  final int recentRunsPage;
  final int recentRunsPageSize;
  final int recentRunsTotal;
  final bool recentRunsHasMore;
}

class Budget {
  const Budget({
    required this.id,
    required this.tokenCeiling,
    required this.period,
    required this.warnAtPct,
    this.agentId,
  });

  factory Budget.fromJson(Map<String, dynamic> json) {
    return Budget(
      id: json['id'] as String,
      agentId: json['agentId'] as String?,
      tokenCeiling: json['tokenCeiling'] as int,
      period: json['period'] as String,
      warnAtPct: json['warnAtPct'] as int,
    );
  }

  final String id;
  final String? agentId;
  final int tokenCeiling;
  final String period;
  final int warnAtPct;
}

class UsageRepository {
  UsageRepository({required DioClient client}) : _client = client;

  final DioClient _client;

  Future<Result<UsageDashboard>> getMyUsage({
    int runsPage = 0,
    int runsPageSize = 10,
    bool recentRunsOnly = false,
  }) async {
    try {
      final usage = await _client.getJson(
        '/me/usage',
        query: {
          'runsPage': runsPage,
          'runsPageSize': runsPageSize,
          if (recentRunsOnly) 'recentRunsOnly': 'true',
        },
        parser: UsageDashboard.fromJson,
      );
      return ok(usage);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<Budget>> putMyBudget({
    required int tokenCeiling,
    required String period,
    int warnAtPct = 80,
  }) async {
    try {
      final budget = await _client.putJson(
        '/me/budget',
        data: {
          'tokenCeiling': tokenCeiling,
          'period': period,
          'warnAtPct': warnAtPct,
        },
        parser: Budget.fromJson,
      );
      return ok(budget);
    } on AppError catch (e) {
      return err(e);
    }
  }
}
