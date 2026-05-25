import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';

class UsageSummary {
  const UsageSummary({
    required this.totalTokensIn,
    required this.totalTokensOut,
    required this.runCount,
    this.periodStart,
    this.periodEnd,
  });

  factory UsageSummary.fromJson(Map<String, dynamic> json) {
    return UsageSummary(
      totalTokensIn: json['totalTokensIn'] as int,
      totalTokensOut: json['totalTokensOut'] as int,
      runCount: json['runCount'] as int,
      periodStart: json['periodStart'] != null
          ? DateTime.tryParse(json['periodStart'] as String)
          : null,
      periodEnd: json['periodEnd'] != null
          ? DateTime.tryParse(json['periodEnd'] as String)
          : null,
    );
  }

  final int totalTokensIn;
  final int totalTokensOut;
  final int runCount;
  final DateTime? periodStart;
  final DateTime? periodEnd;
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

  Future<Result<UsageSummary>> getMyUsage() async {
    try {
      final usage = await _client.getJson(
        '/me/usage',
        parser: UsageSummary.fromJson,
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
