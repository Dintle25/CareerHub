import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/job.dart';
import '../providers/job_providers.dart';
import '../widgets/job_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  // Shared by both the list and the grid, so the card-building logic only
  // lives in one place regardless of which layout is active.
  Widget _buildCard(BuildContext context, List<JobListing> jobs, int index) {
    return JobCard(job: jobs[index]);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch, not read: build() must rebuild whenever the filtered result
    // changes, whether that's from new data or a new filter selection.
    final filteredJobsAsync = ref.watch(filteredJobsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub')),
      body: Column(
        children: [
          const _FilterChipRow(),
          Expanded(
            child: filteredJobsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _ErrorState(
                onRetry: () => ref.invalidate(jobsProvider),
              ),
              data: (jobs) {
                if (jobs.isEmpty) {
                  return const _EmptyState();
                }
                // Same LayoutBuilder / list-vs-grid logic from Assignment
                // 1.2 - only the data source changed.
                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 600) {
                      return GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 1.75,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: jobs.length,
                        itemBuilder: (context, index) =>
                            _buildCard(context, jobs, index),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: jobs.length,
                      itemBuilder: (context, index) =>
                          _buildCard(context, jobs, index),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  final VoidCallback onRetry;

  const _ErrorState({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: colorScheme.error),
          const SizedBox(height: 12),
          Text(
            "Couldn't load jobs.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off, size: 48, color: colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            'No jobs match this filter.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

// Filter chips read/watch the provider directly, so selection state lives
// in Riverpod, not in local widget state.
class _FilterOption {
  final String label;
  final IconData icon;
  const _FilterOption(this.label, this.icon);
}

class _FilterChipRow extends ConsumerWidget {
  const _FilterChipRow();

  static const _filters = [
    _FilterOption('All', Icons.apps),
    _FilterOption('Remote', Icons.home_work_outlined),
    _FilterOption('Full-time', Icons.work_outline),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // watch: this row must rebuild to show which chip is selected.
    final selected = ref.watch(selectedFilterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final filter in _filters)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                avatar: Icon(
                  filter.icon,
                  size: 18,
                  color: selected == filter.label
                      ? colorScheme.onTertiaryContainer
                      : colorScheme.onSurfaceVariant,
                ),
                label: Text(filter.label),
                selected: selected == filter.label,
                // Coral accent (tertiaryContainer) for the selected chip -
                // a deliberate use of the app's accent colour on the one
                // interactive choice the user is actively making.
                selectedColor: colorScheme.tertiaryContainer,
                labelStyle: TextStyle(
                  color: selected == filter.label
                      ? colorScheme.onTertiaryContainer
                      : colorScheme.onSurface,
                ),
                onSelected: (_) {
                  // read: a one-off write inside a callback, not a
                  // subscription.
                  ref.read(selectedFilterProvider.notifier).state =
                      filter.label;
                },
              ),
            ),
        ],
      ),
    );
  }
}