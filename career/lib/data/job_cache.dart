// Third representation of a job, alongside Job (domain) and JobDto
// (network). Its only purpose is on-device storage.

import 'package:isar_community/isar.dart';
import '../models/job.dart';

part 'job_cache.g.dart';

@collection
class JobCacheEntry {
  Id id = Isar.autoIncrement;

  // The real, API-issued identifier (a Guid string) - indexed and unique
  // so re-caching the same job updates its row instead of duplicating it.
  @Index(unique: true, replace: true)
  late String jobId;

  late String title;
  late String company;
  String? location;
  double? salary;

  String? employmentType;

  late bool isOpen;
  DateTime? closingDate;
  String? description;
}

extension JobCacheEntryMapper on JobCacheEntry {
  Job toJob() {
    return Job(
      id: jobId,
      title: title,
      company: company,
      location: location,
      salary: salary,
      employmentType: employmentType,
      isOpen: isOpen,
      closingDate: closingDate,
      description: description,
    );
  }
}

extension JobToCacheEntry on Job {
  JobCacheEntry toCacheEntry() {
    return JobCacheEntry()
      ..jobId = id
      ..title = title
      ..company = company
      ..location = location
      ..salary = salary
      ..employmentType = employmentType
      ..isOpen = isOpen
      ..closingDate = closingDate
      ..description = description;
  }
}