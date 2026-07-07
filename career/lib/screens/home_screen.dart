import 'package:flutter/material.dart';
import '../models/job.dart';
import '../widgets/job_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  // Same four jobs from Part 2, reused here to prove JobCard handles every
  // case: full data, minimal data, a closed job, and a draft remote job.
  static final List<JobListing> _jobs = [
    JobListing(
      title: 'Junior Flutter Developer',
      company: 'Nova Digital',
      location: 'Bloemfontein, Free State',
      salary: 35000.0,
      employmentType: 'Full-time',
      isOpen: true, // flip to false, then hot reload, to test the chip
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
      body: ListView.builder(
        itemCount: _jobs.length,
        itemBuilder: (context, index) => JobCard(job: _jobs[index]),
      ),
    );
  }
}