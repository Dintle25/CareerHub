import 'package:freezed_annotation/freezed_annotation.dart';
import '../../../data/job_dto.dart';

part 'job_application_dto.freezed.dart';
part 'job_application_dto.g.dart';

@freezed
abstract class JobApplicationDto with _$JobApplicationDto {
  const factory JobApplicationDto({
    required String id,
    required String jobId,
    required String fullName,
    required String email,
    String? phone,
    required int yearsOfExperience,
    required String coverLetter,
    String? linkedInUrl,
    required bool availableImmediately,
    required int noticePeriodWeeks,
    required DateTime appliedAt,
    required String status,

    required JobDto job,
  }) = _JobApplicationDto;

  factory JobApplicationDto.fromJson(Map<String, dynamic> json) =>
      _$JobApplicationDtoFromJson(json);
}

// Same paginated envelope shape as /jobs - ASSUMED, verify against the
// real /applications response.
@freezed
abstract class ApplicationsPageDto with _$ApplicationsPageDto {
  const factory ApplicationsPageDto({
    required List<JobApplicationDto> data,
    required int page,
    required int pageSize,
    required int totalCount,
  }) = _ApplicationsPageDto;

  factory ApplicationsPageDto.fromJson(Map<String, dynamic> json) =>
      _$ApplicationsPageDtoFromJson(json);
}