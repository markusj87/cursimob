import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/core/result/result.dart';

class RepoItem {
  const RepoItem({required this.url});
  factory RepoItem.fromJson(Map<String, dynamic> json) =>
      RepoItem(url: json['url'] as String);
  final String url;
}

class RepoListResponse {
  const RepoListResponse({required this.connected, required this.items});
  factory RepoListResponse.fromJson(Map<String, dynamic> json) {
    return RepoListResponse(
      connected: json['connected'] as bool,
      items: (json['items'] as List<dynamic>)
          .map((e) => RepoItem.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }

  final bool connected;
  final List<RepoItem> items;
}

class RepoCheckResponse {
  const RepoCheckResponse({
    required this.connected,
    this.provider,
    this.helpUrl,
  });

  factory RepoCheckResponse.fromJson(Map<String, dynamic> json) {
    return RepoCheckResponse(
      connected: json['connected'] as bool,
      provider: json['provider'] as String?,
      helpUrl: json['helpUrl'] as String?,
    );
  }

  final bool connected;
  final String? provider;
  final String? helpUrl;
}

class BranchListResponse {
  const BranchListResponse({
    required this.items,
    required this.manualEntry,
    this.defaultBranch,
    this.suggestedBranches = const [],
  });

  factory BranchListResponse.fromJson(Map<String, dynamic> json) {
    return BranchListResponse(
      items: (json['items'] as List<dynamic>? ?? []).cast<String>(),
      defaultBranch: json['defaultBranch'] as String?,
      manualEntry: json['manualEntry'] as bool? ?? false,
      suggestedBranches:
          (json['suggestedBranches'] as List<dynamic>? ?? []).cast<String>(),
    );
  }

  final List<String> items;
  final String? defaultBranch;
  final bool manualEntry;
  final List<String> suggestedBranches;
}

class ReposRepository {
  ReposRepository({required DioClient client}) : _client = client;

  final DioClient _client;

  Future<Result<RepoListResponse>> listRepos() async {
    try {
      final repos = await _client.getJson(
        '/me/repos',
        parser: RepoListResponse.fromJson,
      );
      return ok(repos);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<RepoCheckResponse>> checkConnection() async {
    try {
      final status = await _client.postJson(
        '/me/repos/check',
        data: const <String, dynamic>{},
        parser: RepoCheckResponse.fromJson,
      );
      return ok(status);
    } on AppError catch (e) {
      return err(e);
    }
  }

  Future<Result<BranchListResponse>> listBranches(String repoUrl) async {
    try {
      final branches = await _client.getJson(
        '/me/repos/branches',
        query: {'url': repoUrl},
        parser: BranchListResponse.fromJson,
      );
      return ok(branches);
    } on AppError catch (e) {
      return err(e);
    }
  }
}

/// Fallback branch names when the API cannot list branches (legacy helper).
const defaultBranches = ['main', 'master', 'develop'];

String repoNameFromUrl(String url) {
  final parts = Uri.parse(url).pathSegments;
  if (parts.length >= 2) {
    return '${parts[parts.length - 2]}/${parts.last}';
  }
  return url;
}
