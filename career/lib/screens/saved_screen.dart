import 'package:flutter/material.dart';

// Placeholder for now - saving jobs isn't built yet, this just proves the
// second tab exists and switches correctly.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Saved Jobs')),
      body: Center(
        child: Text(
          'No saved jobs yet.',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}