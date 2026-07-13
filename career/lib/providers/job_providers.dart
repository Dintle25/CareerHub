import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';

enum SortOrder { aToZ, zToA }

// Toggle this on to make jobsProvider throw instead of returning data -
// lets the error branch be triggered on demand (Stretch B) instead of only
// existing in theory.
final shouldFailProvider = StateProvider<bool>((ref) => false);

// Loads the job list. The 1.5-second delay simulates a real network call, so
// the user sees a loading state before the list appears - this data no
// longer lives on HomeScreen, it lives here.
final jobsProvider = FutureProvider<List<JobListing>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 1500));

  if (ref.watch(shouldFailProvider)) {
    throw Exception('Simulated network failure');
  }

  return [
    JobListing(
      id: 1,
      title: 'Junior Flutter Developer',
      company: 'Nova Digital',
      location: 'Bloemfontein, Free State',
      salary: 35000.0,
      employmentType: 'Full-time',
      isOpen: true,
      closingDate: DateTime.now().add(const Duration(days: 14)),
      description: 'Build and maintain our Flutter mobile app.',
    ),
    JobListing(
      id: 2,
      title: 'Backend Intern',
      company: 'Kopano Systems',
      isOpen: true,
    ),
    JobListing.expired(
      id: 3,
      title: 'Sales Consultant',
      company: 'Retail Plus',
      closingDate: DateTime.now().subtract(const Duration(days: 5)),
      location: 'Johannesburg, Gauteng',
      employmentType: 'Full-time',
    ),
    JobListing.draft(
      id: 4,
      title: 'Remote Customer Support Agent',
      company: 'CloudDesk',
      location: 'Remote',
      employmentType: 'Part-time',
    ),
  ];
});

// The currently selected filter chip label. 'All' means no filtering.
final selectedFilterProvider = StateProvider<String>((ref) => 'All');

// Title sort order. A second, independent StateProvider - it knows nothing
// about the filter or the jobs list.
final sortOrderProvider = StateProvider<SortOrder>((ref) => SortOrder.aToZ);

// Search box text, matched against job titles.
final searchQueryProvider = StateProvider<String>((ref) => '');

// The single provider HomeScreen actually watches for list content. It
// combines jobs, filter, search, and sort - HomeScreen has no idea any of
// these individual pieces exist, only that this one value can be loading,
// an error, or a ready list.
final visibleJobsProvider = Provider<AsyncValue<List<JobListing>>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(selectedFilterProvider);
  final sortOrder = ref.watch(sortOrderProvider);
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();

  return jobsAsync.whenData((jobs) {
    // Matches against real Job fields: employmentType for 'Full-time',
    // location for 'Remote'.
    var result = filter == 'All'
        ? jobs
        : jobs
            .where((job) =>
                job.employmentType == filter || job.location == filter)
            .toList();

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