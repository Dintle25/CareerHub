import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../models/auth_state.dart';
import '../providers/auth_notifier.dart';
import '../providers/auth_provider.dart';
import '../screens/applications_screen.dart';
import '../screens/apply_screen.dart';
import '../screens/home_screen.dart';
import '../screens/job_detail_screen.dart';
import '../screens/login_screen.dart';
import '../screens/saved_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';

part 'app_router.g.dart';

const _loginPath = '/login';
const _jobsPath = '/jobs';

// A @riverpod function, not a plain top-level final: this makes the
// router a cached provider that participates in the dependency graph,
// so it can watch auth state and rebuild its redirect logic when needed.
@riverpod
GoRouter appRouter(Ref ref) {
  // watch, not read: this is what makes GoRouter re-run its redirect
  // logic whenever auth state actually changes (login, logout, a forced
  // sign-out from the interceptor).
  final authListenable = ref.watch(authStateListenableProvider);

  return GoRouter(
    initialLocation: _jobsPath,
    refreshListenable: authListenable,
    redirect: (context, state) {
      // read, not watch: this callback only needs the current value at
      // the moment a navigation decision is being made, not a
      // subscription that reruns this closure on every state change (see
      // Part 1, Question 2 - that's authListenable's job above, not
      // this callback's).
      final authAsync = ref.read(authProvider);

      // Still checking storage at cold boot - don't navigate anywhere
      // yet, or we'd redirect based on an answer we don't have.
      if (authAsync.isLoading) return null;

      final isAuthenticated = authAsync.value is Authenticated;
      final isOnLogin = state.matchedLocation == _loginPath;

      if (!isAuthenticated && !isOnLogin) return _loginPath;
      if (isAuthenticated && isOnLogin) return _jobsPath;
      return null;
    },
    routes: [
      // Declared at the same level as the shell, not nested inside it -
      // the login screen must not show the bottom NavigationBar.
      GoRoute(
        path: _loginPath,
        builder: (context, state) => const LoginScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: _jobsPath,
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) {
                      // The job's id, not its position in any list - the id
                      // is the only thing that reliably identifies one job
                      // regardless of what filter/sort/search is active.
                      // A plain String, not an int: the real API's Job.Id
                      // is a Guid.
                      final id = state.pathParameters['id'] ?? '';
                      return JobDetailScreen(jobId: id);
                    },
                    routes: [
                      // 'apply' is a fixed string, matched before any
                      // parameterised segment at the same level - it
                      // doesn't collide with a hypothetical job whose id
                      // literally happened to be "apply".
                      GoRoute(
                        path: 'apply',
                        builder: (context, state) {
                          final id = state.pathParameters['id']!;
                          return ApplyScreen(jobId: id);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/saved',
                builder: (context, state) => const SavedScreen(),
              ),
            ],
          ),
          // A StatefulShellBranch, not a plain GoRoute nested under another
          // branch - this is what keeps the Jobs and Saved tabs' state
          // (scroll position, selected filters) intact when the user
          // switches to Applications and back.
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/applications',
                builder: (context, state) => const ApplicationsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}