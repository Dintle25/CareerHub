import 'package:flutter/material.dart';
import '../models/job.dart';
import '../widgets/job_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Static final, per Assignment 1.2: built once, not on every rebuild.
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('CareerHub')),
      // Column instead of a lone ListView, so we can pin the filter chips
      // above the list. Expanded is the Question 1 fix: it gives
      // ListView.builder a bounded height instead of the infinite height
      // a Column would otherwise pass down, which is what caused the crash.
      body: Column(
        children: [
          _FilterChipRow(),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _jobs.length,
              itemBuilder: (context, index) => JobCard(job: _jobs[index]),
            ),
          ),
        ],
      ),
    );
  }
}

// Visual-only filter chips for now — no filtering logic yet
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