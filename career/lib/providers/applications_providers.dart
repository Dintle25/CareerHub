import 'package:career/models/application_status.dart';
import 'package:career/models/job_application.dart';
import 'package:career/providers/app_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'applications_notifier.dart';

part 'applications_providers.g.dart';

const _filterPrefsKey = 'applications_status_filter';

@riverpod
class ApplicationsFilterNotifier extends _$ApplicationsFilterNotifier {
  @override
  ApplicationStatus? build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final stored = prefs.getString(_filterPrefsKey);
    if (stored == null) return null;

    try {
      return ApplicationStatus.values.byName(stored);
    } catch (_) {
      return null;
    }
  }

  void select(ApplicationStatus? status) {
    final prefs = ref.read(sharedPreferencesProvider);

    if (status == null) {
      prefs.remove(_filterPrefsKey);
    } else {
      prefs.setString(_filterPrefsKey, status.name);
    }

    state = status;
  }
}

@riverpod
AsyncValue<List<JobApplication>> filteredApplications(
  FilteredApplicationsRef ref,
) {
  final applicationsAsync = ref.watch(applicationsNotifierProvider);
  final filter = ref.watch(applicationsFilterNotifierProvider);

  return applicationsAsync.whenData((applications) {
    if (filter == null) return applications;
    return applications.where((a) => a.status == filter).toList();
  });
}