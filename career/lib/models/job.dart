// Job listing model for CareerHub.
//
// Field nullability follows the Part 1 decisions:
// - title, company, isOpen: always known, so non-nullable.
// - location, salary, employmentType, closingDate, description: may be
//   missing (drafts, undecided location, undisclosed salary, no deadline),
//   so nullable.
import 'package:career/data/job_dto.dart';

class JobListing {
  // Stable identity for this job - used as the URL parameter (e.g.
  // /jobs/3). Never the list index or the title: both of those can point
  // to a different job once the list is filtered, sorted, or searched.
  //
  // String, not int: the real CareerHub API's Job.Id is a C# Guid, which
  // arrives over JSON as a string - not a number.
  final String id;
  final String title;
  final String company;
  final String? location;
  final double? salary;
  final String? employmentType;
  final bool isOpen;
  final DateTime? closingDate;
  final String? description;

  // Default constructor: used when every field is already known and decided
  // (a normal, fully published listing).
  JobListing({
    required this.id,
    required this.title,
    required this.company,
    required this.isOpen,
    this.location,
    this.salary,
    this.employmentType,
    this.closingDate,
    this.description,
  });

  // Named constructor: draft.
  // Business scenario: an employer starts a new listing and saves it before
  // it is finished. A draft is never open for applications, and it has no
  // salary or closing date yet because those decisions have not been made.
  // The default constructor cannot represent this safely, because it would
  // force isOpen/salary/closingDate to be filled with fake values just to
  // satisfy the constructor call.
  JobListing.draft({
    required this.id,
    required this.title,
    required this.company,
    this.location,
    this.employmentType,
    this.description,
  })  : salary = null,
        closingDate = null,
        isOpen = false;

  // Named constructor: expired.
  // Business scenario: a scheduled system job runs, finds listings whose
  // closing date has passed, and needs to close them. This constructor
  // guarantees isOpen is always false whenever a listing is created this
  // way, so you can never accidentally end up with isOpen: true and a
  // closing date in the past (a state the default constructor would allow).
  JobListing.expired({
    required this.id,
    required this.title,
    required this.company,
    required this.closingDate,
    this.location,
    this.salary,
    this.employmentType,
    this.description,
  }) : isOpen = false;

  // Translation layer between the API's shape and this model's shape.
  // The DTO side uses the API's names (isActive, salaryMin/salaryMax, a
  // nested company object). This side uses the names chosen for readable
  // UI code (isOpen, a single salary, a flat company string). Everywhere
  // else in the app only ever sees this side.
  factory JobListing.fromDto(JobDto dto) {
    return JobListing(
      id: dto.id,
      title: dto.title,
      company: dto.company,
      location: dto.location,
      // Our model only stores one salary number, but the API gives a
      // min/max range (and its own pre-formatted salaryDisplay string).
      // Using the minimum as a conservative single figure for now -
      // dto.salaryMax and dto.salaryDisplay are still available on the
      // DTO if we later want to show the full range instead.
      salary: dto.salaryMin,
      employmentType: _employmentTypeLabel(dto.type),
      isOpen: dto.isActive,
      closingDate: dto.closingDate,
      description: dto.description,
    );
  }

  // A job seeker can only apply if the listing is currently open AND
  // (it has no closing date, or that date has not passed yet).
  // This logic lives here, not in a widget, because "can this be applied
  // to" is a business rule about the job, not about how it is displayed.
  bool get canApply {
    if (!isOpen) return false;
    if (closingDate != null && closingDate!.isBefore(DateTime.now())) {
      return false;
    }
    return true;
  }

  // Single source of truth for how salary is shown on screen.
  // Widgets must call this instead of reading `salary` directly, so the
  // "confidential salary" case is handled in exactly one place.
  String get displaySalary {
    if (salary == null) return 'Market-related';
    return 'R${_formatThousands(salary!)} per month';
  }

  // Turns 35000.0 into "35 000" (space as the thousands separator).
  String _formatThousands(double value) {
    final digits = value.round().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final remaining = digits.length - i;
      if (i != 0 && remaining % 3 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString();
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  String toString() {
    return 'JobListing('
        'title: $title, '
        'company: $company, '
        'location: ${location ?? 'Not specified'}, '
        'salary: $displaySalary, '
        'employmentType: ${employmentType ?? 'Not specified'}, '
        'isOpen: $isOpen, '
        'closingDate: ${closingDate != null ? _formatDate(closingDate!) : 'No closing date'}, '
        'canApply: $canApply'
        ')';
  }
}

// Confirmed against a real API response: the C# JobType enum serializes
// as its member name (e.g. "FullTime"), not a number.
String _employmentTypeLabel(String type) {
  switch (type) {
    case 'FullTime':
      return 'Full-time';
    case 'PartTime':
      return 'Part-time';
    case 'Contract':
      return 'Contract';
    case 'Internship':
      return 'Internship';
    default:
      return type;
  }
}