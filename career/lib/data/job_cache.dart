// Third representation of a job, alongside Job (domain) and JobDto
// (network). Its only purpose is on-device storage.
//
// UPDATE: originally substituted with a JSON/SharedPreferences version
// because isar_generator conflicted with freezed 3.x + riverpod_generator.
// That conflict is resolved now (see Part 2) by bumping the whole
// Riverpod ecosystem to 3.0, which let isar_community_generator's
// constraints line up. This is the real Isar @collection version the
// brief originally asked for.
//
// NOTE: import path is a best guess (package:isar_community/isar.dart,
// mirroring the original package:isar/isar.dart structure). If your IDE
// shows this import as unresolved, check what isar_community actually
// exposes and adjust.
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

  // NOTE: our Job domain model doesn't have a real Dart enum field yet -
  // employmentType is a plain String, so there's no enum-to-.name mapping
  // to demonstrate here. If a JobType enum gets introduced later, this
  // field would store its .name, with a safe fallback (not a throw) when
  // reconstructing - matching Part 1 Question 2's answer.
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