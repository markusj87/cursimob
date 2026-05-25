import 'package:cursimob/app/network_providers.dart';
import 'package:cursimob/app/session_providers.dart';
import 'package:cursimob/core/result/app_error.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/auth/domain/auth_models.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/keys/data/keys_repository.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

export 'network_providers.dart';
export 'session_providers.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepository(
    client: ref.watch(dioClientProvider),
    tokenStorage: ref.watch(tokenStorageProvider),
  );
});

final keysRepositoryProvider = Provider<KeysRepository>(
  (ref) => KeysRepository(client: ref.watch(dioClientProvider)),
);

final agentsRepositoryProvider = Provider<AgentsRepository>(
  (ref) => AgentsRepository(client: ref.watch(dioClientProvider)),
);

final chatRepositoryProvider = Provider<ChatRepository>(
  (ref) => ChatRepository(client: ref.watch(dioClientProvider)),
);

final reposRepositoryProvider = Provider<ReposRepository>(
  (ref) => ReposRepository(client: ref.watch(dioClientProvider)),
);

final usageRepositoryProvider = Provider<UsageRepository>(
  (ref) => UsageRepository(client: ref.watch(dioClientProvider)),
);

final localeProvider = StateProvider<Locale?>((ref) => null);

final themeModeProvider = StateProvider<ThemeMode>(
  (ref) => ThemeMode.dark,
);

final authSessionProvider = FutureProvider<bool>((ref) async {
  ref.watch(sessionEpochProvider);
  return ref.watch(authRepositoryProvider).hasSession();
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  ref.watch(sessionEpochProvider);
  final hasSession = await ref.watch(authSessionProvider.future);
  if (!hasSession) return null;
  final result = await ref.watch(authRepositoryProvider).me();
  if (result.isErr) {
    throw result.errorOrNull!;
  }
  return result.valueOrNull;
});
