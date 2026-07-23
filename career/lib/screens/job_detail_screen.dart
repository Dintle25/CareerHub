import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../models/job.dart';
import '../providers/jobs_notifier.dart';
import '../widgets/job_status_badge.dart';

class JobDetailScreen extends ConsumerWidget {
  final String jobId;

  const JobDetailScreen({super.key, required this.jobId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch the raw jobsProvider, NOT visibleJobsProvider: this
    // screen must be able to show a job even if the current
    // filter/search/sort would have hidden it from the list. The URL is a
    // direct reference to one specific job - it shouldn't depend on
    // whatever the list happens to be showing right now.
    final jobsAsync = ref.watch(jobsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Job Details')),
      body: jobsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) => _ErrorState(
          onRetry: () => ref.invalidate(jobsProvider),
        ),
        data: (jobs) {
          final matches = jobs.where((job) => job.id == jobId);
          if (matches.isEmpty) {
            return const _NotFound();
          }
          return _JobDetailBody(job: matches.first);
        },
      ),
    );
  }
}

class _JobDetailBody extends StatelessWidget {
  final Job job;

  const _JobDetailBody({required this.job});

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _HeaderSection(job: job),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _SalaryHighlight(job: job),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    if (job.location != null)
                      _InfoTile(
                        icon: Icons.location_on_outlined,
                        label: 'Location',
                        value: job.location!,
                      ),
                    if (job.employmentType != null)
                      _InfoTile(
                        icon: Icons.work_outline,
                        label: 'Employment type',
                        value: job.employmentType!,
                      ),
                    if (job.closingDate != null)
                      _InfoTile(
                        icon: Icons.event_outlined,
                        label: 'Closing date',
                        value: _formatDate(job.closingDate!),
                      ),
                  ],
                ),
                if (job.description != null) ...[
                  const SizedBox(height: 28),
                  Text(
                    'About this role',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    job.description!,
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(height: 1.5),
                  ),
                ],
                const SizedBox(height: 28),
                _ApplySection(job: job),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Open job -> a real Apply button that opens the form.
// Closed job -> a short explanation instead, no button at all - so it's
// never ambiguous whether tapping would do anything.
class _ApplySection extends StatelessWidget {
  final Job job;

  const _ApplySection({required this.job});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    if (!job.canApply) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(Icons.block, size: 20, color: colorScheme.onErrorContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                "This job is closed - you can't apply.",
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onErrorContainer,
                    ),
              ),
            ),
          ],
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton.icon(
        // Route-based navigation to the full ApplyScreen (Assignment 3.1,
        // Part 7), replacing the earlier quick-apply dialog - the real
        // form needs its own screen, not a popup.
        onPressed: () => context.push('/jobs/${job.id}/apply'),
        icon: const Icon(Icons.send_outlined),
        label: const Text('Apply for this job'),
      ),
    );
  }
}

// Coloured block at the top with a company "avatar", the title, company
// name, and status badge - gives the screen an identity instead of just
// starting straight into plain text.
class _HeaderSection extends StatelessWidget {
  final Job job;

  const _HeaderSection({required this.job});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: colorScheme.tertiaryContainer,
                child: Icon(
                  Icons.apartment_outlined,
                  color: colorScheme.onTertiaryContainer,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      job.title,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      job.company,
                      style: textTheme.titleMedium
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          JobStatusBadge(isOpen: job.canApply),
        ],
      ),
    );
  }
}

// Salary gets its own prominent block instead of blending in with the rest
// of the meta info - it's usually the first thing a job seeker looks for.
class _SalaryHighlight extends StatelessWidget {
  final Job job;

  const _SalaryHighlight({required this.job});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(Icons.payments_outlined, color: colorScheme.tertiary, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Salary',
                style: textTheme.labelSmall
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
              Text(
                job.displaySalary,
                style: textTheme.titleLarge?.copyWith(
                  color: colorScheme.tertiary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Small bordered tile used for each piece of meta info, so location,
// employment type, and closing date read as a scannable row of facts
// instead of a stack of plain text lines.
class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      constraints: const BoxConstraints(minWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: textTheme.labelSmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
                Text(
                  value,
                  style: textTheme.bodyMedium,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Shown when the id in the URL doesn't match any job - e.g. a stale
// bookmark or notification for a job that was later removed. Never a
// crash, always a clear, recoverable message.
class _NotFound extends StatelessWidget {
  const _NotFound();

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
            "This job doesn't exist or has been removed.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => context.go('/jobs'),
            child: const Text('Back to jobs'),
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
            "Couldn't load this job.",
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}