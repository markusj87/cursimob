import 'package:cursimob/app/navigation.dart';
import 'package:cursimob/app/session_providers.dart';
import 'package:cursimob/core/network/dio_client.dart';
import 'package:cursimob/core/storage/settings_storage.dart';
import 'package:cursimob/core/storage/token_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final tokenStorageProvider = Provider<TokenStorage>(
  (ref) => TokenStorage(),
);

final settingsStorageProvider = Provider<SettingsStorage>(
  (ref) => SettingsStorage(),
);

final dioClientProvider = Provider<DioClient>((ref) {
  final storage = ref.watch(tokenStorageProvider);
  return DioClient(
    tokenStorage: storage,
    onUnauthorized: () {
      storage.clear();
      ref.read(sessionEpochProvider.notifier).state += 1;
      final context = rootNavigatorKey.currentContext;
      if (context != null) {
        GoRouter.of(context).go('/login');
      }
    },
  );
});
