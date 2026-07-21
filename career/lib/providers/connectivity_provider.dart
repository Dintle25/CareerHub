import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Module-level instance, not created inside a provider - one Connectivity
// object is enough for the whole app.
final _connectivity = Connectivity();

// List<ConnectivityResult>, not ConnectivityResult: connectivity_plus 5.0+
// emits a list, since a device can be connected through more than one
// interface at once (e.g. Wi-Fi and mobile data simultaneously). The
// singular type compiles fine but throws a cast exception at runtime the
// first time a device actually has multiple active connections.
final connectivityStreamProvider =
    StreamProvider<List<ConnectivityResult>>((ref) {
  return _connectivity.onConnectivityChanged;
});

// Plain Provider, not @riverpod. Matches Part 1 Question 4's answer: this
// stream only emits on a *change*, so on the very first render - before
// any change event has ever fired - this resolves through the loading
// arm, which deliberately returns false ("assume online") rather than
// true. A short, one-time gap, not a bug to fix.
final isOfflineProvider = Provider<bool>((ref) {
  final connectivityAsync = ref.watch(connectivityStreamProvider);

  return connectivityAsync.when(
    data: (results) => results.every((r) => r == ConnectivityResult.none),
    loading: () => false,
    error: (error, stackTrace) => false,
  );
});