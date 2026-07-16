import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// Renders the bottom NavigationBar and whichever branch is currently
// active. The selected tab comes from navigationShell.currentIndex - that
// value comes from the router (the URL), never from local widget state.
// This is what "the URL is the single source of truth" means in practice.
class ScaffoldWithNavBar extends StatelessWidget {
  final StatefulNavigationShell navigationShell;

  const ScaffoldWithNavBar({super.key, required this.navigationShell});

  void _onTap(int index) {
    // Tapping the tab that's already active resets that branch back to
    // its initial location, instead of doing nothing.
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: _onTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            label: 'Jobs',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: Icon(Icons.assignment_outlined),
            label: 'Applications',
          ),
        ],
      ),
    );
  }
}







// import 'package:flutter/material.dart';
// import 'package:go_router/go_router.dart';

// // Renders the bottom NavigationBar and whichever branch is currently
// // active. The selected tab comes from navigationShell.currentIndex - that
// // value comes from the router (the URL), never from local widget state.
// // This is what "the URL is the single source of truth" means in practice.
// class ScaffoldWithNavBar extends StatelessWidget {
//   final StatefulNavigationShell navigationShell;

//   const ScaffoldWithNavBar({super.key, required this.navigationShell});

//   void _onTap(int index) {
//     // Tapping the tab that's already active resets that branch back to
//     // its initial location, instead of doing nothing.
//     navigationShell.goBranch(
//       index,
//       initialLocation: index == navigationShell.currentIndex,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: navigationShell,
//       bottomNavigationBar: NavigationBar(
//         selectedIndex: navigationShell.currentIndex,
//         onDestinationSelected: _onTap,
//         destinations: const [
//           NavigationDestination(
//             icon: Icon(Icons.work_outline),
//             label: 'Jobs',
//           ),
//           NavigationDestination(
//             icon: Icon(Icons.bookmark_border),
//             label: 'Saved',
//           ),
//         ],
//       ),
//     );
//   }
// }