import 'package:career/models/application_status.dart';
import 'package:flutter/material.dart';
import 'application_status_badge.dart';

class ApplicationCard extends StatelessWidget {
  final String jobTitle;
  final String company;
  final DateTime appliedDate;
  final ApplicationStatus status;

  const ApplicationCard({
    super.key,
    required this.jobTitle,
    required this.company,
    required this.appliedDate,
    required this.status,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(jobTitle, style: textTheme.titleMedium),
                ),
                ApplicationStatusBadge(status: status),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              company,
              style: textTheme.bodyMedium
                  ?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.event_outlined,
                    size: 16, color: colorScheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Text(
                  'Applied ${_formatDate(appliedDate)}',
                  style: textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}