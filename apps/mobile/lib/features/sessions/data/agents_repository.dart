import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';
import 'package:cursimob/features/chat/domain/run_event.dart';

class AgentsRepository {
  AgentsRepository({required DioClient client}) : _client = client;

  final DioClient _client;

  Future<Result<Agent>> getAgent(String id) async {
    try {
      final agent = await _client.getJson(
        '/agents/$id',
        parser: Agent.fromJson,
      );
      return ok(agent);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<List<Agent>>> listAgents() async {
    try {
      final response = await _client.getJson(
        '/agents',
        parser: (json) => (json['items'] as List<dynamic>)
            .map((e) => Agent.fromJson(e as Map<String, dynamic>))
            .toList(),
      );
      return ok(response);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<Agent>> createAgent({
    required String repoUrl,
    required String baseBranch,
    String? title,
    String? defaultModel,
  }) async {
    try {
      final agent = await _client.postJson(
        '/agents',
        data: {
          'repoUrl': repoUrl,
          'baseBranch': baseBranch,
          if (title != null) 'title': title,
          if (defaultModel != null) 'defaultModel': defaultModel,
        },
        parser: Agent.fromJson,
      );
      return ok(agent);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<Agent>> repairAgent(String id) async {
    try {
      final agent = await _client.postJson(
        '/agents/$id/repair',
        parser: Agent.fromJson,
      );
      return ok(agent);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<Agent>> updateAgent(
    String id, {
    String? defaultModel,
    List<ModelParameterValue>? defaultParams,
    String? defaultMode,
    String? title,
  }) async {
    try {
      final agent = await _client.patchJson(
        '/agents/$id',
        data: {
          if (title != null) 'title': title,
          if (defaultModel != null) 'defaultModel': defaultModel,
          if (defaultParams != null)
            'defaultParams': defaultParams
                .where((param) => param.id != null)
                .map((param) => {'id': param.id, 'value': param.value})
                .toList(),
          if (defaultMode != null) 'defaultMode': defaultMode,
        },
        parser: Agent.fromJson,
      );
      return ok(agent);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<void>> archiveAgent(String id) async {
    try {
      await _client.postEmpty('/agents/$id/archive');
      return ok(null);
    } on AppError catch (e) {
      return err(e);
    }
  }
}
