import 'package:cursimob/app/navigation.dart';
import 'package:cursimob/app/providers.dart';
import 'package:cursimob/features/auth/presentation/login_screen.dart';
import 'package:cursimob/features/auth/presentation/register_screen.dart';
import 'package:cursimob/features/chat/presentation/chat_screen.dart';
import 'package:cursimob/features/keys/presentation/cursor_key_screen.dart';
import 'package:cursimob/features/onboarding/presentation/onboarding_screen.dart';
import 'package:cursimob/features/sessions/presentation/home_splash_screen.dart';
import 'package:cursimob/features/sessions/presentation/sessions_screen.dart';
import 'package:cursimob/features/usage/presentation/usage_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    redirect: (context, state) async {
      final path = state.matchedLocation;
      final isPublic =
          path == '/' || path.startsWith('/login') || path.startsWith('/register');

      final hasSession = await ref.read(authSessionProvider.future);
      if (!hasSession) {
        return isPublic ? null : '/login';
      }

      final profile = await ref.read(userProfileProvider.future);
      final step = profile?.onboardingStep ?? 0;
      final onboardingDone = step >= 4;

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
    ],
  );
});
