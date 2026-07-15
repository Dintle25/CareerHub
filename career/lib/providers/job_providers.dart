import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';
import 'jobs_notifier.dart';

enum SortOrder { aToZ, zToA }

// The currently selected filter chip label. 'All' means no filtering.
final selectedFilterProvider = StateProvider<String>((ref) => 'All');

// Title sort order. A second, independent StateProvider - it knows nothing
// about the filter or the jobs list.
final sortOrderProvider = StateProvider<SortOrder>((ref) => SortOrder.aToZ);

// Search box text, matched against job titles.
final searchQueryProvider = StateProvider<String>((ref) => '');

// The single provider HomeScreen actually watches for list content. It
// combines the live jobs list (now from jobsNotifierProvider, backed by
// the real API), filter, search, and sort - HomeScreen has no idea any of
// these individual pieces exist, only that this one value can be loading,
// an error, or a ready list.
final visibleJobsProvider = Provider<AsyncValue<List<JobListing>>>((ref) {
  final jobsAsync = ref.watch(jobsNotifierProvider);
  final filter = ref.watch(selectedFilterProvider);
  final sortOrder = ref.watch(sortOrderProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return jobsAsync.whenData((jobs) {
    // Matches against job.employmentType - the three chips are now
    // Full-time, Part-time, Contract, all real values of that field.
    var result = filter == 'All'
        ? jobs
        : jobs.where((job) => job.employmentType == filter).toList();

    if (query.isNotEmpty) {
      result =
          result.where((job) => job.title.toLowerCase().contains(query)).toList();
    }

    final sorted = [...result];
    sorted.sort((a, b) => sortOrder == SortOrder.aToZ
        ? a.title.compareTo(b.title)
        : b.title.compareTo(a.title));

    return sorted;
  });
});