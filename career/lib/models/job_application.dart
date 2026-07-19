import 'package:freezed_annotation/freezed_annotation.dart';
import 'application_status.dart';
import '../data/job_application_dto.dart';
import '../../../models/job.dart';

part 'job_application.freezed.dart';

@freezed
abstract class JobApplication with _$JobApplication {
  const JobApplication._();

  const factory JobApplication({
    required String id,
    required String jobTitle,
    required String company,
    required DateTime appliedDate,
    required ApplicationStatus status,
  }) = _JobApplication;

  static JobApplication fromDto(JobApplicationDto dto, {Job? job}) {
    return JobApplication(
      id: dto.id,
      jobTitle: job?.title ?? 'Unknown job',
      company: job?.company ?? 'Unknown company',
      appliedDate: dto.submittedAt,
      status: _statusFromApi(dto.status),
    );
  }
}

ApplicationStatus _statusFromApi(String raw) {
  return switch (raw) {
    'Submitted' => ApplicationStatus.pending,
    'UnderReview' => ApplicationStatus.reviewed,
    'Shortlisted' => ApplicationStatus.reviewed,
    'Offered' => ApplicationStatus.accepted,
    'Rejected' => ApplicationStatus.rejected,
    _ => ApplicationStatus.pending,
  };
}