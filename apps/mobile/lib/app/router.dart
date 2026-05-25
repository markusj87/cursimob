import 'package:cursimob/app/navigation.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/features/auth/presentation/login_screen.dart';
import 'package:cursimob/features/auth/presentation/register_screen.dart';
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
import 'package:cursimob/features/keys/presentation/cursor_key_screen.dart';
import 'package:cursimob/features/legal/presentation/legal_document_screen.dart';
import 'package:cursimob/features/onboarding/presentation/onboarding_screen.dart';
import 'package:cursimob/features/sessions/presentation/app_connection_error_screen.dart';
import 'package:cursimob/features/sessions/presentation/app_loading_screen.dart';
import 'package:cursimob/features/sessions/presentation/home_splash_screen.dart';
import 'package:cursimob/features/sessions/presentation/sessions_screen.dart';
import 'package:cursimob/features/settings/presentation/settings_screen.dart';
import 'package:cursimob/features/usage/presentation/usage_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final sessionAsync = ref.watch(authSessionProvider);
  final profileAsync = ref.watch(userProfileProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) {
      final path = state.matchedLocation;
      final isPublic = path == '/' ||
          path.startsWith('/login') ||
          path.startsWith('/register') ||
          path.startsWith('/legal');

      if (sessionAsync.isLoading) {
        return path == '/loading' ? null : '/loading';
      }

      final hasSession = sessionAsync.valueOrNull ?? false;
      if (!hasSession) {
        if (path == '/loading') return '/';
        return isPublic ? null : '/login';
      }

      if (profileAsync.isLoading) {
        return path == '/loading' ? null : '/loading';
      }

      if (profileAsync.hasError) {
        return path == '/connection-error' ? null : '/connection-error';
      }

      final profile = profileAsync.valueOrNull;
      if (profile == null) {
        return path == '/connection-error' ? null : '/connection-error';
      }

      final step = profile.onboardingStep;
      final onboardingDone = step >= 4;

      if (path == '/loading') {
        return onboardingDone ? '/sessions' : '/onboarding';
      }

      if (path == '/login' || path == '/register' || path == '/') {
        return onboardingDone ? '/sessions' : '/onboarding';
      }

      if (!onboardingDone &&
          !path.startsWith('/onboarding') &&
          path != '/keys') {
        return '/onboarding';
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/connection-error',
        builder: (context, state) => const AppConnectionErrorScreen(),
      ),
      GoRoute(
        path: '/loading',
        builder: (context, state) => const AppLoadingScreen(),
      ),
      GoRoute(
        path: '/',
        builder: (context, state) => const HomeSplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/keys',
        builder: (context, state) => const CursorKeyScreen(),
      ),
      GoRoute(
        path: '/sessions',
        builder: (context, state) => const SessionsScreen(),
      ),
      GoRoute(
        path: '/chat/:agentId',
        builder: (context, state) {
          final agentId = state.pathParameters['agentId']!;
          return ChatScreen(agentId: agentId);
        },
      ),
      GoRoute(
        path: '/usage',
        builder: (context, state) => const UsageScreen(),
      ),
      GoRoute(
        path: '/settings',
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/legal/terms',
        builder: (context, state) => const LegalDocumentScreen(
          kind: LegalDocumentKind.terms,
        ),
      ),
      GoRoute(
        path: '/legal/privacy',
        builder: (context, state) => const LegalDocumentScreen(
          kind: LegalDocumentKind.privacy,
        ),
      ),
    ],
  );
});
