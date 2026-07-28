import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/applications_notifier.dart';
import '../services/application_hub_service.dart';

// Plain Provider, not @riverpod - no code generation needed for something
// this simple, same reasoning as prefsProvider/isarProvider.
final applicationHubProvider = Provider<ApplicationHubService>((ref) {
  final service = ApplicationHubService();

  service.connect(() {
    // A live update arrived - invalidate the real data provider so the
    // screen re-fetches. The hub service itself has no idea what
    // "applicationsProvider" even is; it just calls this callback.
    ref.invalidate(applicationsProvider);
  });

  ref.onDispose(service.disconnect);

  return service;
});