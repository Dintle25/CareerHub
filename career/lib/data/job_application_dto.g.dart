// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_application_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobApplicationDto _$JobApplicationDtoFromJson(Map<String, dynamic> json) =>
    _JobApplicationDto(
      id: json['id'] as String,
      jobId: json['jobId'] as String,
      fullName: json['fullName'] as String,
      email: json['email'] as String,
      phone: json['phone'] as String?,
      yearsOfExperience: (json['yearsOfExperience'] as num).toInt(),
      coverLetter: json['coverLetter'] as String,
      linkedInUrl: json['linkedInUrl'] as String?,
      availableImmediately: json['availableImmediately'] as bool,
      noticePeriodWeeks: (json['noticePeriodWeeks'] as num).toInt(),
      appliedAt: DateTime.parse(json['appliedAt'] as String),
      status: json['status'] as String,
      job: JobDto.fromJson(json['job'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$JobApplicationDtoToJson(_JobApplicationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'jobId': instance.jobId,
      'fullName': instance.fullName,
      'email': instance.email,
      'phone': instance.phone,
      'yearsOfExperience': instance.yearsOfExperience,
      'coverLetter': instance.coverLetter,
      'linkedInUrl': instance.linkedInUrl,
      'availableImmediately': instance.availableImmediately,
      'noticePeriodWeeks': instance.noticePeriodWeeks,
      'appliedAt': instance.appliedAt.toIso8601String(),
      'status': instance.status,
      'job': instance.job,
    };

_ApplicationsPageDto _$ApplicationsPageDtoFromJson(Map<String, dynamic> json) =>
    _ApplicationsPageDto(
      data: (json['data'] as List<dynamic>)
          .map((e) => JobApplicationDto.fromJson(e as Map<String, dynamic>))
          .toList(),
      page: (json['page'] as num).toInt(),
      pageSize: (json['pageSize'] as num).toInt(),
      totalCount: (json['totalCount'] as num).toInt(),
    );

Map<String, dynamic> _$ApplicationsPageDtoToJson(
  _ApplicationsPageDto instance,
) => <String, dynamic>{
  'data': instance.data,
  'page': instance.page,
  'pageSize': instance.pageSize,
  'totalCount': instance.totalCount,
};
