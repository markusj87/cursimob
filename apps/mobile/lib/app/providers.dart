import 'package:cursimob/app/network_providers.dart';
import 'package:cursimob/app/session_providers.dart';
import 'package:cursimob/core/storage/settings_storage.dart';
import 'package:cursimob/features/auth/data/auth_repository.dart';
import 'package:cursimob/features/auth/domain/auth_models.dart';
import 'package:cursimob/features/chat/data/chat_repository.dart';
import 'package:cursimob/features/chat/data/skills_repository.dart';
import 'package:cursimob/features/chat/domain/composer_attachments.dart';
import 'package:cursimob/features/chat/domain/composer_skills.dart';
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

final skillsRepositoryProvider = Provider<SkillsRepository>(
  (ref) => SkillsRepository(client: ref.watch(dioClientProvider)),
);

final composerSkillsProvider = FutureProvider<List<ComposerSkill>>((ref) async {
  final result = await ref.watch(skillsRepositoryProvider).listSkills();
  if (result.isOk) {
    final skills = result.valueOrNull;
    if (skills != null && skills.isNotEmpty) {
      return skills;
    }
  }
  return composerSkills;
});

final reposRepositoryProvider = Provider<ReposRepository>(
  (ref) => ReposRepository(client: ref.watch(dioClientProvider)),
);

final usageRepositoryProvider = Provider<UsageRepository>(
  (ref) => UsageRepository(client: ref.watch(dioClientProvider)),
);

/// Local-first locale preference. The controller hydrates from persisted
/// storage on creation and writes back whenever the value changes.
class LocaleController extends StateNotifier<Locale?> {
  LocaleController(this._storage) : super(null) {
    _hydrate();
  }

  final SettingsStorage _storage;

  Future<void> _hydrate() async {
    final stored = await _storage.readLocale();
    if (stored != null) state = stored;
  }

  Future<void> set(Locale? locale) async {
    state = locale;
    await _storage.writeLocale(locale);
  }
}

final localeProvider =
    StateNotifierProvider<LocaleController, Locale?>((ref) {
  return LocaleController(ref.watch(settingsStorageProvider));
});

/// Local-first theme mode preference. Defaults to system, persisted on
/// creation and on every change.
class ThemeModeController extends StateNotifier<ThemeMode> {
  ThemeModeController(this._storage) : super(ThemeMode.system) {
    _hydrate();
  }

  final SettingsStorage _storage;

  Future<void> _hydrate() async {
    final stored = await _storage.readThemeMode();
    if (stored != null) state = stored;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    await _storage.writeThemeMode(mode);
  }
}

final themeModeProvider =
    StateNotifierProvider<ThemeModeController, ThemeMode>((ref) {
  return ThemeModeController(ref.watch(settingsStorageProvider));
});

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
