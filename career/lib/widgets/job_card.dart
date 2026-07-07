import 'package:flutter/material.dart';
import '../models/job.dart';

/// Displays one job listing.
///
/// Takes the whole JobListing instead of separate fields, so this widget
/// can never get out of sync with the model, and passing a job around the
/// app only ever means passing one object.
class JobCard extends StatelessWidget {
  final JobListing job;

  const JobCard({super.key, required this.job});

  @override
  Widget build(BuildContext context) {
    // canApply (not a hardcoded bool) drives the open/closed status shown
    // on the card, so the visual always matches the model's business rule.
    final isOpen = job.canApply;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title + status chip on one row, so status is visible at a
            // glance while scanning a list of cards.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    job.title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                _StatusChip(isOpen: isOpen),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              job.company,
              style: const TextStyle(fontSize: 15, color: Colors.black87),
            ),

            // Location - collection-if means a missing location produces no
            // widget at all, not a blank line or "N/A".
            if (job.location != null) ...[
              const SizedBox(height: 4),
              Text(
                '📍 ${job.location}',
                style: const TextStyle(color: Colors.black54),
              ),
            ],

            // Employment type - same rule: absent means no line.
            if (job.employmentType != null) ...[
              const SizedBox(height: 4),
              Text(
                job.employmentType!,
                style: const TextStyle(color: Colors.black54),
              ),
            ],

            const SizedBox(height: 8),

            // Salary always renders, but the widget never reads job.salary
            // directly - displaySalary is the single source of truth for
            // how salary looks on screen, confidential or not.
            Text(
              job.displaySalary,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),

            // Closing date - only rendered when one exists. No closing date
            // means no "Closes: " line at all, not "Closes: null".
            if (job.closingDate != null) ...[
              const SizedBox(height: 4),
              Text(
                'Closes: ${_formatDate(job.closingDate!)}',
                style: const TextStyle(fontSize: 12, color: Colors.black45),
              ),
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

/// Small coloured chip that shows "Open" or "Closed" at a glance, so a user
/// can tell a card's status without reading the rest of the text.
class _StatusChip extends StatelessWidget {
  final bool isOpen;

  const _StatusChip({required this.isOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isOpen ? Colors.green.shade100 : Colors.red.shade100,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isOpen ? Colors.green : Colors.red),
      ),
      child: Text(
        isOpen ? 'Open' : 'Closed',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: isOpen ? Colors.green.shade800 : Colors.red.shade800,
        ),
      ),
    );
  }
}