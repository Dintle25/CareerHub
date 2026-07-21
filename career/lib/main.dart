import 'package:career/providers/app_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'router/app_router.dart';
import 'core/prefs_provider.dart';
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'core/isar_provider.dart';
import 'data/job_cache.dart';
void main() async {
  // Required before any plugin (SharedPreferences, path_provider) is
  // touched, since main() now does async work before runApp().
  WidgetsFlutterBinding.ensureInitialized();

  final appDir = await getApplicationDocumentsDirectory();
final isar = await Isar.open(
  [JobCacheEntrySchema],
  directory: appDir.path,
);

  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sharedPreferences),
        prefsProvider.overrideWithValue(sharedPreferences),
        isarProvider.overrideWithValue(isar),
      ],
      child: const CareerHubApp(),
    ),
  );
}

class CareerHubApp extends ConsumerWidget {
  const CareerHubApp({super.key});

  // Vibrant & modern palette: blue-violet is the primary seed. Coral is a
  // deliberate accent, swapped into the tertiary role (used for things
  // like the selected filter chip) instead of whatever tertiary Material
  // would have derived from the primary seed alone.
  static const _seedColor = Color(0xFF5B4FE9);
  static const _accentColor = Color(0xFFFF6F59);

  ColorScheme _buildScheme(Brightness brightness) {
    final base =
        ColorScheme.fromSeed(seedColor: _seedColor, brightness: brightness);
    final accent =
        ColorScheme.fromSeed(seedColor: _accentColor, brightness: brightness);

    // Borrow the accent scheme's "primary" roles (which are correctly
    // tuned for contrast in light/dark) and use them as our tertiary roles,
    // so the coral accent still adapts properly to dark mode.
    return base.copyWith(
      tertiary: accent.primary,
      onTertiary: accent.onPrimary,
      tertiaryContainer: accent.primaryContainer,
      onTertiaryContainer: accent.onPrimaryContainer,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lightScheme = _buildScheme(Brightness.light);
    final darkScheme = _buildScheme(Brightness.dark);

    return MaterialApp.router(
      title: 'CareerHub',
      theme: ThemeData(
        colorScheme: lightScheme,
        useMaterial3: true,
        // Coral accent app bar - same colour as the selected filter chip.
        appBarTheme: AppBarTheme(
          backgroundColor: lightScheme.tertiary,
          foregroundColor: lightScheme.onTertiary,
          elevation: 0,
        ),
      ),
      darkTheme: ThemeData(
        colorScheme: darkScheme,
        useMaterial3: true,
        appBarTheme: AppBarTheme(
          backgroundColor: darkScheme.tertiary,
          foregroundColor: darkScheme.onTertiary,
          elevation: 0,
        ),
      ),
      themeMode: ThemeMode.system,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}



















// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'router/app_router.dart';

// void main() {
//   runApp(const ProviderScope(child: CareerHubApp()));
// }

// class CareerHubApp extends StatelessWidget {
//   const CareerHubApp({super.key});

//   // Vibrant & modern palette: blue-violet is the primary seed. Coral is a
//   // deliberate accent, swapped into the tertiary role (used for things
//   // like the selected filter chip) instead of whatever tertiary Material
//   // would have derived from the primary seed alone.
//   static const _seedColor = Color(0xFF5B4FE9);
//   static const _accentColor = Color(0xFFFF6F59);

//   ColorScheme _buildScheme(Brightness brightness) {
//     final base =
//         ColorScheme.fromSeed(seedColor: _seedColor, brightness: brightness);
//     final accent =
//         ColorScheme.fromSeed(seedColor: _accentColor, brightness: brightness);

//     // Borrow the accent scheme's "primary" roles (which are correctly
//     // tuned for contrast in light/dark) and use them as our tertiary roles,
//     // so the coral accent still adapts properly to dark mode.
//     return base.copyWith(
//       tertiary: accent.primary,
//       onTertiary: accent.onPrimary,
//       tertiaryContainer: accent.primaryContainer,
//       onTertiaryContainer: accent.onPrimaryContainer,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final lightScheme = _buildScheme(Brightness.light);
//     final darkScheme = _buildScheme(Brightness.dark);

//     return MaterialApp.router(
//       title: 'CareerHub',
//       theme: ThemeData(
//         colorScheme: lightScheme,
//         useMaterial3: true,
//         // Coral accent app bar - same colour as the selected filter chip.
//         appBarTheme: AppBarTheme(
//           backgroundColor: lightScheme.tertiary,
//           foregroundColor: lightScheme.onTertiary,
//           elevation: 0,
//         ),
//       ),
//       darkTheme: ThemeData(
//         colorScheme: darkScheme,
//         useMaterial3: true,
//         appBarTheme: AppBarTheme(
//           backgroundColor: darkScheme.tertiary,
//           foregroundColor: darkScheme.onTertiary,
//           elevation: 0,
//         ),
//       ),
//       themeMode: ThemeMode.system,
//       routerConfig: appRouter,
//     );
//   }
// }