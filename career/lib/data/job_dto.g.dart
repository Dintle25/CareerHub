// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'job_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_JobDto _$JobDtoFromJson(Map<String, dynamic> json) => _JobDto(
  id: json['id'] as String,
  title: json['title'] as String,
  description: json['description'] as String? ?? '',
  company: json['company'] as String,
  location: json['location'] as String,
  type: json['type'] as String,
  closingDate: DateTime.parse(json['closingDate'] as String),
  postedAt: DateTime.parse(json['postedAt'] as String),
  isActive: json['isActive'] as bool,
  salaryDisplay: json['salaryDisplay'] as String? ?? '',
  salaryMin: (json['salaryMin'] as num?)?.toDouble(),
  salaryMax: (json['salaryMax'] as num?)?.toDouble(),
  applicationCount: (json['applicationCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$JobDtoToJson(_JobDto instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'description': instance.description,
  'company': instance.company,
  'location': instance.location,
  'type': instance.type,
  'closingDate': instance.closingDate.toIso8601String(),
  'postedAt': instance.postedAt.toIso8601String(),
  'isActive': instance.isActive,
  'salaryDisplay': instance.salaryDisplay,
  'salaryMin': instance.salaryMin,
  'salaryMax': instance.salaryMax,
  'applicationCount': instance.applicationCount,
};
