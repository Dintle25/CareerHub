import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Plain Provider, not @riverpod - no code generation needed for a
// placeholder like this. Throws if read before main() overrides it with
// a real SharedPreferences instance, so a missing override fails loudly
// at the exact first read, not silently somewhere deep in a widget tree.
final prefsProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError(
    'prefsProvider must be overridden in main.dart with a real SharedPreferences instance.',
  );
});