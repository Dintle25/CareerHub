import 'package:career/models/application_status.dart';
import 'package:flutter/material.dart';

class ApplicationStatusBadge extends StatelessWidget {
  final ApplicationStatus status;

  const ApplicationStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    final greenScheme =
        ColorScheme.fromSeed(seedColor: Colors.green, brightness: brightness);

    final (background, border, foreground, icon) = switch (status) {
      ApplicationStatus.pending => (
          colorScheme.secondaryContainer,
          colorScheme.secondary,
          colorScheme.onSecondaryContainer,
          Icons.hourglass_empty,
        ),
      ApplicationStatus.reviewed => (
          colorScheme.tertiaryContainer,
          colorScheme.tertiary,
          colorScheme.onTertiaryContainer,
          Icons.visibility_outlined,
        ),
      ApplicationStatus.accepted => (
          greenScheme.tertiaryContainer,
          greenScheme.tertiary,
          greenScheme.onTertiaryContainer,
          Icons.check_circle_outline,
        ),
      ApplicationStatus.rejected => (
          colorScheme.errorContainer,
          colorScheme.error,
          colorScheme.onErrorContainer,
          Icons.cancel_outlined,
        ),
    };

    return Semantics(
      label: 'Status: ${status.displayLabel}',
      // The Row/Icon/Text underneath become one merged announcement
      // instead of a screen reader piecing together an icon (with no
      // label of its own) and separate text fragments.
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
            Text(
              status.displayLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: foreground,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}