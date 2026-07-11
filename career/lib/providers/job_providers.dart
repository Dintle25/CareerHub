import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';

// Loads the job list. The 1-second delay simulates a real network call, so
// the user sees a loading state before the list appears - this data no
// longer lives on HomeScreen, it lives here.
final jobsProvider = FutureProvider<List<JobListing>>((ref) async {
  await Future.delayed(const Duration(milliseconds: 1500));

  return [
    JobListing(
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
      title: 'Backend Intern',
      company: 'Kopano Systems',
      isOpen: true,
    ),
    JobListing.expired(
      title: 'Sales Consultant',
      company: 'Retail Plus',
      closingDate: DateTime.now().subtract(const Duration(days: 5)),
      location: 'Johannesburg, Gauteng',
      employmentType: 'Full-time',
    ),
    JobListing.draft(
      title: 'Remote Customer Support Agent',
      company: 'CloudDesk',
      location: 'Remote',
      employmentType: 'Part-time',
    ),
  ];
});

// The currently selected filter chip label. 'All' means no filtering.
// A simple single value that changes on tap - exactly what StateProvider
// is for.
final selectedFilterProvider = StateProvider<String>((ref) => 'All');

// Derived from the two providers above - never stored or updated by hand,
// so it can never go out of sync with the jobs list or the selected filter.
// Stays an AsyncValue so loading/error states pass through untouched, and
// only the loaded data gets filtered.
final filteredJobsProvider = Provider<AsyncValue<List<JobListing>>>((ref) {
  final jobsAsync = ref.watch(jobsProvider);
  final filter = ref.watch(selectedFilterProvider);

  return jobsAsync.whenData((jobs) {
    if (filter == 'All') return jobs;

    // Matches against real Job fields: employmentType for 'Full-time',
    // location for 'Remote'.
    return jobs
        .where((job) => job.employmentType == filter || job.location == filter)
        .toList();
  });
});