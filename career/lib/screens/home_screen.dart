import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/job.dart';
import '../providers/applications_notifier.dart';
import '../providers/applications_providers.dart';
import '../providers/auth_notifier.dart';
import '../providers/filter_notifier.dart';
import '../providers/connectivity_provider.dart';
import '../providers/job_providers.dart';
import '../providers/jobs_notifier.dart';
import '../widgets/job_card.dart';
import '../widgets/jobs_shimmer.dart';

// ConsumerStatefulWidget instead of ConsumerWidget: the search TextField
// needs a TextEditingController, and controllers have a lifecycle (create
// once in initState, dispose in dispose) - that lifecycle needs State.
//
// This class no longer watches visibleJobsProvider or filterProvider at
// all - both were moved into _JobList and _FilterChips respectively (Part
// 3). That means tapping a filter chip never reruns THIS build() at all -
// only the two small widgets that actually watch those providers rebuild.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    // read, not watch: grab the current value once to seed the controller.
    // This widget doesn't need to rebuild just because the query changes -
    // the controller already displays whatever the user typed.
    _searchController =
        TextEditingController(text: ref.read(searchQueryProvider));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The only provider this screen's own build() still watches. It's
    // unrelated to the filter/jobs providers below, so tapping a filter
    // chip never triggers this build() to rerun.
    final isOffline = ref.watch(isOfflineProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('CareerHub'),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () {
              // Invalidate every user-specific data provider BEFORE
              // calling logout() - this way the app controls exactly
              // when in-flight requests get cancelled and providers get
              // disposed, instead of leaving it to whatever order
              // Riverpod's automatic disposal runs in during the
              // redirect to /login (see Part 1, Question 4).
              ref.invalidate(jobsProvider);
              ref.invalidate(applicationsProvider);
              ref.invalidate(applicationsFilterProvider);

              ref.read(authProvider.notifier).logout();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (isOffline) const _OfflineBanner(),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                hintText: 'Search job titles...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
              onChanged: (value) {
                // read inside a callback: a one-off write, not a
                // subscription.
                ref.read(searchQueryProvider.notifier).state = value;
              },
            ),
          ),
          // Both const, both parameterless - this is what the assignment's
          // minimal `body: const Column(children: [_FilterChips(),
          // Expanded(child: _JobList())])` example is demonstrating. Our
          // real screen also has a search field, sort toggle, and offline
          // banner around them (existing features from earlier
          // assignments), so the whole Column itself isn't literally
          // const - but _FilterChips() and _JobList() are, and neither
          // one ever gets rebuilt by anything happening in this Column,
          // which is the actual point being taught.
          const _FilterChips(),
          const _SortToggle(),
          const Expanded(child: _JobList()),
        ],
      ),
    );
  }
}

// Appears automatically whenever isOfflineProvider is true, disappears the
// moment it flips back to false - driven entirely by watching the
// provider, no user interaction involved either way.
class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      color: colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Icon(Icons.cloud_off, size: 18, color: colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              "You're offline - showing cached jobs.",
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: colorScheme.onErrorContainer),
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

// STEP 3.2 — extracted from HomeScreen.build(). Owns the ref.watch on
// filterNotifierProvider, the filter option list, the scrollable Row, the
// ChoiceChips, and their onSelected handlers. const constructor, no
// parameters - HomeScreen never has to rebuild this from the outside.
class _FilterOption {
  final String label;
  final IconData icon;
  const _FilterOption(this.label, this.icon);
}

class _FilterChips extends ConsumerStatefulWidget {
  const _FilterChips();

  static const _filters = [
    _FilterOption('All', Icons.apps),
    _FilterOption('Full-time', Icons.work_outline),
    _FilterOption('Part-time', Icons.schedule_outlined),
    _FilterOption('Contract', Icons.description_outlined),
  ];

  @override
  ConsumerState<_FilterChips> createState() => _FilterChipsState();
}

class _FilterChipsState extends ConsumerState<_FilterChips> {
  // Owned here (not created fresh in build()) so the Scrollbar has a
  // stable controller to attach to, and scroll position survives rebuilds
  // (e.g. when a different chip gets selected).
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(filterProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Scrollbar(
      controller: _scrollController,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            for (final filter in _FilterChips._filters)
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
                  selectedColor: colorScheme.tertiaryContainer,
                  labelStyle: TextStyle(
                    color: selected == filter.label
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onSurface,
                  ),
                  onSelected: (_) {
                    ref.read(filterProvider.notifier).select(filter.label);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Sort toggle - its own ConsumerWidget, watches only sortOrderProvider.
class _SortToggle extends ConsumerWidget {
  const _SortToggle();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortOrder = ref.watch(sortOrderProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        children: [
          Icon(Icons.sort, size: 16, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(
            'Sort:',
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colorScheme.onSurfaceVariant),
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('A-Z'),
            selected: sortOrder == SortOrder.aToZ,
            onSelected: (_) =>
                ref.read(sortOrderProvider.notifier).state = SortOrder.aToZ,
          ),
          const SizedBox(width: 8),
          ChoiceChip(
            label: const Text('Z-A'),
            selected: sortOrder == SortOrder.zToA,
            onSelected: (_) =>
                ref.read(sortOrderProvider.notifier).state = SortOrder.zToA,
          ),
        ],
      ),
    );
  }
}

// STEP 3.3 — extracted from HomeScreen.build(). Owns the ref.watch on
// visibleJobsProvider and the full loading/error/data when() block,
// including the responsive list/grid layout. const constructor, no
// parameters.
class _JobList extends ConsumerWidget {
  const _JobList();

  // Shared by both the list and the grid, so the card-building logic only
  // lives in one place regardless of which layout is active.
  Widget _buildCard(BuildContext context, List<Job> jobs, int index) {
    final job = jobs[index];
    return GestureDetector(
      // A stable key, not left to the default index-based identity -
      // this is what lets Flutter recognise "this is still the same
      // job's card" across a filter change and reuse it, instead of
      // rebuilding every card fresh just because the list itself
      // rebuilt. Without this, even a job that was visible before AND
      // after a filter change gets treated as a brand-new widget.
      key: ValueKey(job.id),
      // job.id, never `index` - the index only means something relative to
      // whatever filter/sort/search is currently active, and would point
      // at a different job the moment either of those changes.
      onTap: () => context.push('/jobs/${job.id}'),
      child: JobCard(job: job),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final visibleJobsAsync = ref.watch(visibleJobsProvider);

    return visibleJobsAsync.when(
      loading: () => const JobsShimmer(),
      error: (error, stackTrace) => _ErrorState(
        onRetry: () => ref.invalidate(jobsProvider),
      ),
      data: (jobs) {
        if (jobs.isEmpty) {
          return const _EmptyState();
        }
        // Same LayoutBuilder / list-vs-grid logic from Assignment 1.2 -
        // only the data source changed.
        return LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= 600) {
              // RepaintBoundary wraps only the scroll view itself - not
              // the LayoutBuilder, not the when() call, not the loading/
              // error arms above. During a scroll, only this isolated
              // layer needs to be re-rasterised; the AppBar and filter
              // row above stay on their own untouched layer.
              return RepaintBoundary(
                child: GridView.builder(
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
                ),
              );
            }
            return RepaintBoundary(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: jobs.length,
                itemBuilder: (context, index) =>
                    _buildCard(context, jobs, index),
              ),
            );
          },
        );
      },
    );
  }
}