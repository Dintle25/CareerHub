import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/auth_state.dart';
import 'auth_notifier.dart';

// Exists purely to break a circular import: auth_interceptor.dart (in the
// data layer) needs a way to say "the session is over, log out" without
// importing auth_notifier.dart directly - that would mean the data layer
// depends on the providers layer, which depends back on the data layer.
// This file sits in between instead.
final onUnauthenticatedProvider = Provider<void Function()>((ref) {
  return () {
    ref.invalidate(authNotifierProvider);
  };
});

// Bridges Riverpod's provider world to GoRouter's ChangeNotifier-based
// refreshListenable mechanism - GoRouter doesn't know how to watch a
// Riverpod provider directly, only a ChangeNotifier.
class AuthStateListenable extends ChangeNotifier {
  late final ProviderSubscription<AsyncValue<AuthState>> _subscription;

  AuthStateListenable(Ref ref) {
    _subscription = ref.listen(
      authNotifierProvider,
      (previous, next) => notifyListeners(),
    );
  }

  @override
  void dispose() {
    _subscription.close();
    super.dispose();
  }
}

final authStateListenableProvider = Provider<AuthStateListenable>((ref) {
  final listenable = AuthStateListenable(ref);
  ref.onDispose(listenable.dispose);
  return listenable;
});