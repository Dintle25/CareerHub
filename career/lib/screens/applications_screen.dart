import 'package:career/models/application_status.dart';
import 'package:career/models/job_application.dart';
import 'package:career/providers/applications_providers.dart';
import 'package:career/widgets/application_card.dart';
import 'package:career/widgets/offline_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/applications_notifier.dart';

class ApplicationsScreen extends ConsumerWidget {
  const ApplicationsScreen({super.key});

  Widget _buildCard(List<JobApplication> applications, int index) {
    final application = applications[index];
    return ApplicationCard(
      jobTitle: application.jobTitle,
      company: application.company,
      appliedDate: application.appliedDate,
      status: application.status,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final applicationsAsync = ref.watch(filteredApplicationsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Applications')),
      body: Column(
        children: [
          const OfflineBanner(),
          const _FilterChipRow(),
          Expanded(
            child: applicationsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _ErrorState(
                onRetry: () =>
                    ref.read(applicationsNotifierProvider.notifier).refresh(),
              ),
              data: (applications) {
                if (applications.isEmpty) {
                  return const _EmptyState();
                }
                return LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth >= 600) {
                      return GridView.builder(
                        padding: const EdgeInsets.all(8),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 2.2,
                          crossAxisSpacing: 8,
                          mainAxisSpacing: 8,
                        ),
                        itemCount: applications.length,
                        itemBuilder: (context, index) =>
                            _buildCard(applications, index),
                      );
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: applications.length,
                      itemBuilder: (context, index) =>
                          _buildCard(applications, index),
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
            "Couldn't load your applications.",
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
          Icon(Icons.assignment_outlined,
              size: 48, color: colorScheme.onSurfaceVariant),
          const SizedBox(height: 12),
          Text(
            'No applications match this filter.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _FilterChipRow extends ConsumerStatefulWidget {
  const _FilterChipRow();

  @override
  ConsumerState<_FilterChipRow> createState() => _FilterChipRowState();
}

class _FilterChipRowState extends ConsumerState<_FilterChipRow> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selected = ref.watch(applicationsFilterNotifierProvider);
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
            _buildChip(label: 'All', value: null, selected: selected == null),
            for (final status in ApplicationStatus.values)
              _buildChip(
                label: status.displayLabel,
                value: status,
                selected: selected == status,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip({
    required String label,
    required ApplicationStatus? value,
    required bool selected,
  }) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: colorScheme.tertiaryContainer,
        labelStyle: TextStyle(
          color: selected
              ? colorScheme.onTertiaryContainer
              : colorScheme.onSurface,
        ),
        onSelected: (_) {
          ref.read(applicationsFilterNotifierProvider.notifier).select(value);
        },
      ),
    );
  }
}