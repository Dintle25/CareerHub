import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../core/prefs_provider.dart';

part 'filter_notifier.g.dart';

@riverpod
class FilterNotifier extends _$FilterNotifier {
  @override
  String build() {
    // Synchronous read: prefsProvider was already overridden with a real
    // SharedPreferences instance at startup (main.dart awaits
    // SharedPreferences.getInstance() before runApp), so there's no
    // loading state to handle here - the value is just there.
    final prefs = ref.watch(prefsProvider);
    return prefs.getString('selected_filter') ?? 'All';
  }

  void select(String value) {
    // ref.read, not ref.watch: this is a one-off write inside a mutation
    // method, not a subscription that needs to react to prefsProvider
    // changing later.
    final prefs = ref.read(prefsProvider);

    // Not awaited: SharedPreferences updates its in-memory cache
    // synchronously before the disk write completes, so state below is
    // already correct from the app's point of view - the disk flush
    // finishes in the background.
    prefs.setString('selected_filter', value);

    state = value;
  }
}