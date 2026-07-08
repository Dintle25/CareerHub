import 'package:flutter/material.dart';
import '../models/job.dart';
import 'job_status_badge.dart';

/// Displays one job listing.
///
/// Takes the whole [JobListing] instead of separate fields, so this widget
/// can never get out of sync with the model.
class JobCard extends StatelessWidget {
  final JobListing job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    final isOpen = job.canApply;
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final mutedStyle =
        textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + status badge on one row, so status is visible at a
            // glance while scanning a list of cards.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(job.title, style: textTheme.titleMedium),
                ),
                JobStatusBadge(isOpen: isOpen),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              job.company,
              style: textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),

            // Location - collection-if means a missing location produces no
            // widget at all, not a blank line or "N/A".
            if (job.location != null) ...[
              const SizedBox(height: 4),
              Text(' ${job.location}', style: mutedStyle),
            ],

            // Employment type - same rule: absent means no line.
            if (job.employmentType != null) ...[
              const SizedBox(height: 4),
              Text(job.employmentType!, style: mutedStyle),
            ],

            const SizedBox(height: 8),

            // Salary always renders, but the widget never reads job.salary
            // directly - displaySalary decides between a formatted amount
            // and "Market-related".
            Text(
              job.displaySalary,
              style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
            ),

            // Closing date - only rendered when one exists.
            if (job.closingDate != null) ...[
              const SizedBox(height: 4),
              Text('Closes: ${_formatDate(job.closingDate!)}', style: mutedStyle),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}