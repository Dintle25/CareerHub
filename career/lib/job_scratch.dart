// Temporary scratch file to prove JobListing works as intended.
// Not part of the app - run with: dart run lib/job_scratch.dart
import 'models/job.dart';

void main() {
  // 1. Fully populated job - every field set, salary present.
  final fullJob = JobListing(
    id: '1',
    title: 'Junior Flutter Developer',
    company: 'Nova Digital',
    location: 'Bloemfontein, Free State',
    salary: 35000.0,
    employmentType: 'Full-time',
    isOpen: true,
    closingDate: DateTime.now().add(const Duration(days: 14)),
    description: 'Build and maintain our Flutter mobile app.',
  );

  // 2. Only required fields set - every nullable field omitted.
  final minimalJob = JobListing(
    id: '2',
    title: 'Backend Intern',
    company: 'Kopano Systems',
    isOpen: true,
  );

  // 3. A closed job, built with the .expired named constructor.
  final closedJob = JobListing.expired(
    id: '3',
    title: 'Sales Consultant',
    company: 'Retail Plus',
    closingDate: DateTime.now().subtract(const Duration(days: 5)),
    location: 'Johannesburg, Gauteng',
    employmentType: 'Full-time',
  );

  // 4. A remote job, built with the .draft named constructor
  // (an employer has started the listing but has not published it yet).
  final remoteDraftJob = JobListing.draft(
    id: '4',
    title: 'Remote Customer Support Agent',
    company: 'CloudDesk',
    location: 'Remote',
    employmentType: 'Part-time',
  );

  final jobs = [fullJob, minimalJob, closedJob, remoteDraftJob];

  for (final job in jobs) {
    print(job);
  }

  print('');
  print('canApply -> full: ${fullJob.canApply}, minimal: ${minimalJob.canApply}, '
      'closed: ${closedJob.canApply}, remoteDraft: ${remoteDraftJob.canApply}');
  print('displaySalary -> full: "${fullJob.displaySalary}", minimal: "${minimalJob.displaySalary}"');
}