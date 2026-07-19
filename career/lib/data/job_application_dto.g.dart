// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_application_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobApplicationDto _$JobApplicationDtoFromJson(Map<String, dynamic> json) =>
    _JobApplicationDto(
      id: json['id'] as String,
      jobId: json['jobId'] as String,
      email: json['email'] as String,
      submittedAt: DateTime.parse(json['submittedAt'] as String),
      status: json['status'] as String,
    );

Map<String, dynamic> _$JobApplicationDtoToJson(_JobApplicationDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'jobId': instance.jobId,
      'email': instance.email,
      'submittedAt': instance.submittedAt.toIso8601String(),
      'status': instance.status,
    };
