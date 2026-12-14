import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:nissay_401k/app/router/app_route_paths.dart';
import 'package:nissay_401k/app/router/session_route_guard.dart';

void main() {
  test('session check result decides the route state', () {
    expect(sessionRouteStateFromCheck(const AsyncLoading<void>()), SessionRouteState.loading);
    expect(sessionRouteStateFromCheck(const AsyncData<void>(null)), SessionRouteState.authenticated);
    expect(
      sessionRouteStateFromCheck(AsyncError<void>(Exception('expired'), StackTrace.empty)),
      SessionRouteState.unauthenticated,
    );
  });

  group('redirectLocationForSessionState', () {
    const signedInPaths = [AppRoutePaths.dashboard, AppRoutePaths.webView, AppRoutePaths.user];

    test('shows the splash screen while the session is being checked', () {
      for (final path in [...signedInPaths, AppRoutePaths.login]) {
        expect(redirectLocationForSessionState(SessionRouteState.loading, path), AppRoutePaths.splash);
      }
      expect(redirectLocationForSessionState(SessionRouteState.loading, AppRoutePaths.splash), isNull);
    });

    test('sends signed out users to the login page', () {
      for (final path in [...signedInPaths, AppRoutePaths.splash]) {
        expect(redirectLocationForSessionState(SessionRouteState.unauthenticated, path), AppRoutePaths.login);
      }
      expect(redirectLocationForSessionState(SessionRouteState.unauthenticated, AppRoutePaths.login), isNull);
    });

    test('keeps signed in users on their page and off the login and splash pages', () {
      for (final path in signedInPaths) {
        expect(redirectLocationForSessionState(SessionRouteState.authenticated, path), isNull);
      }
      for (final path in [AppRoutePaths.login, AppRoutePaths.splash]) {
        expect(redirectLocationForSessionState(SessionRouteState.authenticated, path), AppRoutePaths.dashboard);
      }
    });
  });
}
