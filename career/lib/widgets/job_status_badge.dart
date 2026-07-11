import 'package:flutter/material.dart';

/// Shows whether a job is Open or Closed.
///
/// Extracted into its own widget (see Assignment 1.2, Question 4): it has
/// one job, is reusable outside JobCard, and only needs a bool to test.
/// Every colour here comes from colorScheme, so it adapts to dark mode.
class JobStatusBadge extends StatelessWidget {
  final bool isOpen;

  const JobStatusBadge({super.key, required this.isOpen});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    // The app's tertiary role is now the coral accent (see main.dart), so
    // Open still gets its own dedicated green scheme rather than sharing
    // tertiary with the rest of the app.
    final greenScheme =
        ColorScheme.fromSeed(seedColor: Colors.green, brightness: brightness);

    final background =
        isOpen ? greenScheme.tertiaryContainer : colorScheme.errorContainer;
    final border = isOpen ? greenScheme.tertiary : colorScheme.error;
    final textColor =
        isOpen ? greenScheme.onTertiaryContainer : colorScheme.onErrorContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isOpen ? Icons.check_circle_outline : Icons.cancel_outlined,
            size: 14,
            color: textColor,
          ),
          const SizedBox(width: 4),
          Text(
            isOpen ? 'Open' : 'Closed',
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
          ),
        ],
      ),
    );
  }
}