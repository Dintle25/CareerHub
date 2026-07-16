// Data Transfer Objects - shaped to match the JSON the CareerHub C# API
// actually sends (confirmed against a real response, not just the raw
// entity). This file is the ONLY place in the app allowed to know the
// API's exact field names and shape; everything else only ever touches
// JobListing.
import 'package:freezed_annotation/freezed_annotation.dart';

part 'job_dto.freezed.dart';
part 'job_dto.g.dart';

@freezed
abstract class JobDto with _$JobDto {
  const factory JobDto({
    required String id,
    required String title,

    // Defaults preserve the old hand-written fromJson's `?? ''` fallback -
    // no behaviour change, just declared differently.
    @Default('') String description,

    // A flat string, e.g. "PoneloPele" - NOT a nested company object. The
    // raw Job entity has a Company navigation property, but the API's own
    // DTO flattens it down to just the name before sending it. This is
    // exactly the kind of thing Question 1 warned about: the wire format
    // is not the same as the C# entity shape.
    required String company,

    required String location,

    // e.g. "FullTime", "PartTime", "Contract", "Internship" - confirmed
    // against real data, matches JobListing's _employmentTypeLabel mapping.
    required String type,

    // DateTime fields - json_serializable parses/writes these as ISO8601
    // strings automatically just from the declared type, no annotation
    // needed.
    required DateTime closingDate,
    required DateTime postedAt,

    required bool isActive,

    // Already formatted server-side, e.g. "R30 333 – R40 444 pm". Not used
    // yet (our model formats its own displaySalary), but captured in case
    // we want the API's formatting later instead of our own.
    @Default('') String salaryDisplay,

    double? salaryMin,
    double? salaryMax,

    @Default(0) int applicationCount,

    // NOTE: every field name above is identical to the real API's JSON key
    // - confirmed against an actual response, not assumed. That's the
    // whole point of a DTO mirroring the API exactly, so no @JsonKey
    // renaming is needed anywhere in this class. If the API ever does use
    // a different name than we want here, @JsonKey(name: 'apiName') on
    // that field is the mechanism.
  }) = _JobDto;

  factory JobDto.fromJson(Map<String, dynamic> json) =>
      _$JobDtoFromJson(json);
}

// The jobs endpoint returns a paginated envelope, not a bare array:
// { "data": [...], "page": 1, "pageSize": 20, "totalCount": 8, ... }
// getJobs() only needs `data` today, but the rest is captured here so a
// future "load more" feature doesn't need to touch this DTO again.
class JobsPageDto {
  final List<JobDto> data;
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;
  final bool hasNextPage;
  final bool hasPreviousPage;

  JobsPageDto({
    required this.data,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory JobsPageDto.fromJson(Map<String, dynamic> json) {
    return JobsPageDto(
      data: (json['data'] as List<dynamic>)
          .map((item) => JobDto.fromJson(item as Map<String, dynamic>))
          .toList(),
      page: json['page'] as int,
      pageSize: json['pageSize'] as int,
      totalCount: json['totalCount'] as int,
      totalPages: json['totalPages'] as int,
      hasNextPage: json['hasNextPage'] as bool,
      hasPreviousPage: json['hasPreviousPage'] as bool,
    );
  }
}