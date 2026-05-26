import 'package:cursimob/app/router_redirect.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('redirects unauthenticated users to login', () {
    expect(
      redirectForAppRoute(
        path: '/sessions',
        sessionLoading: false,
        hasSession: false,
        profileLoading: false,
        profileHasError: false,
        onboardingStep: null,
      ),
      '/login',
    );
  });

  test('redirects incomplete onboarding to onboarding screen', () {
    expect(
      redirectForAppRoute(
        path: '/sessions',
        sessionLoading: false,
        hasSession: true,
        profileLoading: false,
        profileHasError: false,
        onboardingStep: 2,
      ),
      '/onboarding',
    );
  });

  test('allows sessions when onboarding is complete', () {
    expect(
      redirectForAppRoute(
        path: '/sessions',
        sessionLoading: false,
        hasSession: true,
        profileLoading: false,
        profileHasError: false,
        onboardingStep: 4,
      ),
      isNull,
    );
  });
}
