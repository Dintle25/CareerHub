import 'package:career/screens/applications_screen.dart';
import 'package:go_router/go_router.dart';
import '../screens/home_screen.dart';
import '../screens/job_detail_screen.dart';
import '../screens/saved_screen.dart';
import '../widgets/scaffold_with_nav_bar.dart';

// Matches the route tree from Question 1:
// /jobs   -> Job list (branch 0)
//   /jobs/:id -> Job detail, nested here so a deep link into a detail
//                still has a list underneath it to go back to.
// /saved  -> Saved jobs (branch 1)
// /applications -> Job Application Tracker (branch 2)
final GoRouter appRouter = GoRouter(
  initialLocation: '/jobs',
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return ScaffoldWithNavBar(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/jobs',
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




















// import 'package:go_router/go_router.dart';
// import '../screens/home_screen.dart';
// import '../screens/job_detail_screen.dart';
// import '../screens/saved_screen.dart';
// import '../widgets/scaffold_with_nav_bar.dart';

// // Matches the route tree from Question 1:
// // /jobs   -> Job list (branch 0)
// //   /jobs/:id -> Job detail, nested here so a deep link into a detail
// //                still has a list underneath it to go back to.
// // /saved  -> Saved jobs (branch 1)
// final GoRouter appRouter = GoRouter(
//   initialLocation: '/jobs',
//   routes: [
//     StatefulShellRoute.indexedStack(
//       builder: (context, state, navigationShell) {
//         return ScaffoldWithNavBar(navigationShell: navigationShell);
//       },
//       branches: [
//         StatefulShellBranch(
//           routes: [
//             GoRoute(
//               path: '/jobs',
//               builder: (context, state) => const HomeScreen(),
//               routes: [
//                 GoRoute(
//                   path: ':id',
//                   builder: (context, state) {
//                     // The job's id, not its position in any list - the id
//                     // is the only thing that reliably identifies one job
//                     // regardless of what filter/sort/search is active.
//                     // A plain String, not an int: the real API's Job.Id
//                     // is a Guid.
//                     final id = state.pathParameters['id'] ?? '';
//                     return JobDetailScreen(jobId: id);
//                   },
//                 ),
//               ],
//             ),
//           ],
//         ),
//         StatefulShellBranch(
//           routes: [
//             GoRoute(
//               path: '/saved',
//               builder: (context, state) => const SavedScreen(),
//             ),
//           ],
//         ),
//       ],
//     ),
//   ],
// );