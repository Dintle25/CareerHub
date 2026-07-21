import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

// Plain Provider, not @riverpod - same reasoning as prefsProvider: this
// needs to exist and throw before Isar is actually open, then get
// overridden with the real instance once main() finishes opening it.
final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError(
    'isarProvider must be overridden in main.dart with a real Isar instance.',
  );
});