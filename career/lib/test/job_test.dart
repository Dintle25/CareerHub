import 'package:flutter_test/flutter_test.dart';
import 'package:career/models/job.dart';

void main() {
  group('JobListing.canApply', () {
    test('true when open and no closing date', () {
      final job = JobListing(id: '1', title: 'A', company: 'B', isOpen: true);
      expect(job.canApply, isTrue);
    });

    test('true when open and closing date is in the future', () {
      final job = JobListing(
        id: '1',
        title: 'A',
        company: 'B',
        isOpen: true,
        closingDate: DateTime.now().add(const Duration(days: 1)),
      );
      expect(job.canApply, isTrue);
    });

    test('false when closed', () {
      final job = JobListing(id: '1', title: 'A', company: 'B', isOpen: false);
      expect(job.canApply, isFalse);
    });

    test('false when open but closing date has passed', () {
      final job = JobListing(
        id: '1',
        title: 'A',
        company: 'B',
        isOpen: true,
        closingDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(job.canApply, isFalse);
    });
  });

  group('JobListing.displaySalary', () {
    test('formats a present salary', () {
      final job =
          JobListing(id: '1', title: 'A', company: 'B', isOpen: true, salary: 35000.0);
      expect(job.displaySalary, 'R35 000 per month');
    });

    test('shows Market-related when salary is absent', () {
      final job = JobListing(id: '1', title: 'A', company: 'B', isOpen: true);
      expect(job.displaySalary, 'Market-related');
    });
  });

  group('named constructors', () {
    test('.draft() creates a closed, salary-free job', () {
      final job = JobListing.draft(id: '1', title: 'A', company: 'B');
      expect(job.isOpen, isFalse);
      expect(job.salary, isNull);
      expect(job.closingDate, isNull);
    });

    test('.expired() always creates a closed job', () {
      final job = JobListing.expired(
        id: '1',
        title: 'A',
        company: 'B',
        closingDate: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(job.isOpen, isFalse);
    });
  });
}