import 'package:cursimob/features/auth/domain/auth_models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Pure redirect policy for the app router (testable without GoRouter).
String? redirectForAppRoute({
  required String path,
  required bool sessionLoading,
  required bool hasSession,
  required bool profileLoading,
  required bool profileHasError,
  required int? onboardingStep,
}) {
  final isPublic = path == '/' ||
      path.startsWith('/login') ||
      path.startsWith('/register') ||
      path.startsWith('/legal');

  if (sessionLoading) {
    return path == '/loading' ? null : '/loading';
  }

  if (!hasSession) {
    if (path == '/loading') return '/';
    return isPublic ? null : '/login';
  }

  if (profileLoading) {
    return path == '/loading' ? null : '/loading';
  }

  if (profileHasError || onboardingStep == null) {
    return path == '/connection-error' ? null : '/connection-error';
  }

  final onboardingDone = onboardingStep >= 4;

  if (path == '/loading') {
    return onboardingDone ? '/sessions' : '/onboarding';
  }

  if (path == '/login' || path == '/register' || path == '/') {
    return onboardingDone ? '/sessions' : '/onboarding';
  }

  if (!onboardingDone && !path.startsWith('/onboarding') && path != '/keys') {
    return '/onboarding';
  }

  return null;
}

/// Builds redirect callback from Riverpod auth/profile state.
String? redirectFromProviders(
  GoRouterState state,
  AsyncValue<bool> sessionAsync,
  AsyncValue<UserProfile?> profileAsync,
) {
  final profile = profileAsync.valueOrNull;
  return redirectForAppRoute(
    path: state.matchedLocation,
    sessionLoading: sessionAsync.isLoading,
    hasSession: sessionAsync.valueOrNull ?? false,
    profileLoading: profileAsync.isLoading,
    profileHasError: profileAsync.hasError,
    onboardingStep: profile?.onboardingStep,
  );
}
