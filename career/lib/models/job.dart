// Job listing model for CareerHub.
//
// Field nullability follows the Part 1 decisions:
// - title, company, isOpen: always known, so non-nullable.
// - location, salary, employmentType, closingDate, description: may be
//   missing (drafts, undecided location, undisclosed salary, no deadline),
//   so nullable.
import 'package:freezed_annotation/freezed_annotation.dart';
import '../data/job_dto.dart';

part 'job.freezed.dart';

// No json_serializable here - Job is never deserialized directly from
// JSON. JobDto is the only class that reads raw API responses; Job.fromDto
// is the one place that translates from one to the other.
@freezed
abstract class Job with _$Job {
  // Required so Freezed's generated mixin (and the methods/getters below)
  // have somewhere to attach - see Assignment 2.2 Question 3.
  const Job._();

  const factory Job({
    // Stable identity for this job - used as the URL parameter (e.g.
    // /jobs/3). Never the list index or the title: both of those can point
    // to a different job once the list is filtered, sorted, or searched.
    //
    // String, not int: the real CareerHub API's Job.Id is a C# Guid, which
    // arrives over JSON as a string - not a number.
    required String id,
    required String title,
    required String company,
    required bool isOpen,
    String? location,
    double? salary,
    String? employmentType,
    DateTime? closingDate,
    String? description,
  }) = _Job;

  // Business scenario: an employer starts a new listing and saves it before
  // it is finished. A draft is never open for applications, and it has no
  // salary or closing date yet because those decisions have not been made.
  //
  // Static method, not a constructor: Freezed only allows the private
  // Job._() constructor plus the single const factory above - it can't
  // also host a custom named constructor with its own initializer list
  // the way the pre-Freezed version did. A static method that calls the
  // main Job(...) constructor achieves the same thing from outside.
  static Job draft({
    required String id,
    required String title,
    required String company,
    String? location,
    String? employmentType,
    String? description,
  }) {
    return Job(
      id: id,
      title: title,
      company: company,
      isOpen: false,
      location: location,
      salary: null,
      employmentType: employmentType,
      closingDate: null,
      description: description,
    );
  }

  // Business scenario: a scheduled system job runs, finds listings whose
  // closing date has passed, and needs to close them. Guarantees isOpen is
  // always false whenever a listing is created this way. Same reasoning
  // as draft() above for why this is a static method.
  static Job expired({
    required String id,
    required String title,
    required String company,
    required DateTime closingDate,
    String? location,
    double? salary,
    String? employmentType,
    String? description,
  }) {
    return Job(
      id: id,
      title: title,
      company: company,
      isOpen: false,
      location: location,
      salary: salary,
      employmentType: employmentType,
      closingDate: closingDate,
      description: description,
    );
  }

  // Translation layer between the API's shape and this model's shape.
  // The DTO side uses the API's names (isActive, salaryMin/salaryMax, a
  // flat company string already). This side uses the names chosen for
  // readable UI code (isOpen, a single salary). Everywhere else in the
  // app only ever sees this side.
  //
  // Static method, not a factory constructor: once Job is @freezed, every
  // factory constructor is treated as a distinct union variant. fromDto
  // isn't a new shape, just a different way to build the same one - see
  // Assignment 2.2 Question 3. The call site (JobsRepository) is
  // unaffected: `Job.fromDto(dto)` looks identical either way.
  static Job fromDto(JobDto dto) {
    return Job(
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

  // Overrides Freezed's generated toString() with the same debug-friendly
  // format as before (including the computed canApply/displaySalary) -
  // a method declared directly in the class body takes priority over the
  // mixin's version, so this still works the same as pre-Freezed.
  @override
  String toString() {
    return 'Job('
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
  return switch (type) {
    'FullTime' => 'Full-time',
    'PartTime' => 'Part-time',
    'Contract' => 'Contract',
    'Internship' => 'Internship',
    _ => type,
  };
}

// Step 3.2 demonstration: a guard clause (`when`) attaches an extra
// condition to a pattern arm, for cases a plain value match can't express
// on its own - here, "does this string contain the word remote," not just
// "does it equal some fixed value." Not wired into the UI yet - this is a
// syntax demonstration on real data (the location field) without changing
// any existing behaviour.
String workModeFromLocation(String? location) {
  return switch (location) {
    null => 'Not specified',
    final loc when loc.toLowerCase().contains('remote') => 'Remote',
    _ => 'On-site',
  };
}