import 'package:flutter/material.dart';
import '../models/job.dart';
import '../widgets/job_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Static final, built once, not on every rebuild.
  // NOTE: because it's static final, editing a job here needs a hot RESTART
  // to show up, not just hot reload — that's expected with this pattern.
  static final List<JobListing> _jobs = [
    JobListing(
      title: 'Junior Flutter Developer',
      company: 'Nova Digital',
      location: 'Bloemfontein, Free State',
      salary: 35000.0,
      employmentType: 'Full-time',
      isOpen: true,
      closingDate: DateTime.now().add(const Duration(days: 14)),
      description: 'Build and maintain our Flutter mobile app.',
    ),
    JobListing(
      title: 'Backend Intern',
      company: 'Kopano Systems',
      isOpen: true,
    ),
    JobListing.expired(
      title: 'Sales Consultant',
      company: 'Retail Plus',
      closingDate: DateTime.now().subtract(const Duration(days: 5)),
      location: 'Johannesburg, Gauteng',
      employmentType: 'Full-time',
    ),
    JobListing.draft(
      title: 'Remote Customer Support Agent',
      company: 'CloudDesk',
      location: 'Remote',
      employmentType: 'Part-time',
    ),
  ];

  // Shared by both the list and the grid, so the card-building logic only
  // lives in one place regardless of which layout is active.
  Widget _buildCard(BuildContext context, int index) {
    return JobCard(job: _jobs[index]);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub')),
      body: Column(
        children: [
          const _FilterChipRow(),
          // LayoutBuilder wraps only the scrollable area below the chips —
          // not the Scaffold, not the chip row — so only this part reacts
          // to the available width.
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth >= 600) {
                  return GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      // From Question 2b: 280px wide / 160px tall cell.
                      childAspectRatio: 1.75,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: _jobs.length,
                    itemBuilder: _buildCard,
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _jobs.length,
                  itemBuilder: _buildCard,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Visual-only filter chips for now — no filtering logic yet (that's Day 3).
class _FilterChipRow extends StatelessWidget {
  const _FilterChipRow();

  static const _labels = ['All', 'Remote', 'Full-time'];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: [
          for (final label in _labels)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(label),
                selected: label == 'All',
                onSelected: (_) {}, // no-op for now
              ),
            ),
        ],
      ),
    );
  }
}