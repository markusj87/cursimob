import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/auth/domain/auth_models.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/keys/data/keys_repository.dart';
import 'package:cursimob/features/repo_picker/data/repos_repository.dart';
import 'package:cursimob/features/sessions/data/agents_repository.dart';
import 'package:cursimob/features/usage/data/usage_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(),
);

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return DioClient(tokenStorage: storage);
});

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
  return ref.watch(authRepositoryProvider).hasSession();
});

final userProfileProvider = FutureProvider<UserProfile?>((ref) async {
  final hasSession = await ref.watch(authSessionProvider.future);
  if (!hasSession) return null;
  final result = await ref.watch(authRepositoryProvider).me();
  return result.valueOrNull;
});
