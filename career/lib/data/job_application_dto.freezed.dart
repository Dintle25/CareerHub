// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_application_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JobApplicationDto {

 String get id; String get jobId; String get fullName; String get email; String? get phone; int get yearsOfExperience; String get coverLetter; String? get linkedInUrl; bool get availableImmediately; int get noticePeriodWeeks; DateTime get appliedAt; String get status; JobDto get job;
/// Create a copy of JobApplicationDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobApplicationDtoCopyWith<JobApplicationDto> get copyWith => _$JobApplicationDtoCopyWithImpl<JobApplicationDto>(this as JobApplicationDto, _$identity);

  /// Serializes this JobApplicationDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobApplicationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.yearsOfExperience, yearsOfExperience) || other.yearsOfExperience == yearsOfExperience)&&(identical(other.coverLetter, coverLetter) || other.coverLetter == coverLetter)&&(identical(other.linkedInUrl, linkedInUrl) || other.linkedInUrl == linkedInUrl)&&(identical(other.availableImmediately, availableImmediately) || other.availableImmediately == availableImmediately)&&(identical(other.noticePeriodWeeks, noticePeriodWeeks) || other.noticePeriodWeeks == noticePeriodWeeks)&&(identical(other.appliedAt, appliedAt) || other.appliedAt == appliedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.job, job) || other.job == job));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,jobId,fullName,email,phone,yearsOfExperience,coverLetter,linkedInUrl,availableImmediately,noticePeriodWeeks,appliedAt,status,job);

@override
String toString() {
  return 'JobApplicationDto(id: $id, jobId: $jobId, fullName: $fullName, email: $email, phone: $phone, yearsOfExperience: $yearsOfExperience, coverLetter: $coverLetter, linkedInUrl: $linkedInUrl, availableImmediately: $availableImmediately, noticePeriodWeeks: $noticePeriodWeeks, appliedAt: $appliedAt, status: $status, job: $job)';
}


}

/// @nodoc
abstract mixin class $JobApplicationDtoCopyWith<$Res>  {
  factory $JobApplicationDtoCopyWith(JobApplicationDto value, $Res Function(JobApplicationDto) _then) = _$JobApplicationDtoCopyWithImpl;
@useResult
$Res call({
 String id, String jobId, String fullName, String email, String? phone, int yearsOfExperience, String coverLetter, String? linkedInUrl, bool availableImmediately, int noticePeriodWeeks, DateTime appliedAt, String status, JobDto job
});


$JobDtoCopyWith<$Res> get job;

}
/// @nodoc
class _$JobApplicationDtoCopyWithImpl<$Res>
    implements $JobApplicationDtoCopyWith<$Res> {
  _$JobApplicationDtoCopyWithImpl(this._self, this._then);

  final JobApplicationDto _self;
  final $Res Function(JobApplicationDto) _then;

/// Create a copy of JobApplicationDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? jobId = null,Object? fullName = null,Object? email = null,Object? phone = freezed,Object? yearsOfExperience = null,Object? coverLetter = null,Object? linkedInUrl = freezed,Object? availableImmediately = null,Object? noticePeriodWeeks = null,Object? appliedAt = null,Object? status = null,Object? job = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,yearsOfExperience: null == yearsOfExperience ? _self.yearsOfExperience : yearsOfExperience // ignore: cast_nullable_to_non_nullable
as int,coverLetter: null == coverLetter ? _self.coverLetter : coverLetter // ignore: cast_nullable_to_non_nullable
as String,linkedInUrl: freezed == linkedInUrl ? _self.linkedInUrl : linkedInUrl // ignore: cast_nullable_to_non_nullable
as String?,availableImmediately: null == availableImmediately ? _self.availableImmediately : availableImmediately // ignore: cast_nullable_to_non_nullable
as bool,noticePeriodWeeks: null == noticePeriodWeeks ? _self.noticePeriodWeeks : noticePeriodWeeks // ignore: cast_nullable_to_non_nullable
as int,appliedAt: null == appliedAt ? _self.appliedAt : appliedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as JobDto,
  ));
}
/// Create a copy of JobApplicationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobDtoCopyWith<$Res> get job {
  
  return $JobDtoCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// Adds pattern-matching-related methods to [JobApplicationDto].
extension JobApplicationDtoPatterns on JobApplicationDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobApplicationDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobApplicationDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobApplicationDto value)  $default,){
final _that = this;
switch (_that) {
case _JobApplicationDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobApplicationDto value)?  $default,){
final _that = this;
switch (_that) {
case _JobApplicationDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String jobId,  String fullName,  String email,  String? phone,  int yearsOfExperience,  String coverLetter,  String? linkedInUrl,  bool availableImmediately,  int noticePeriodWeeks,  DateTime appliedAt,  String status,  JobDto job)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobApplicationDto() when $default != null:
return $default(_that.id,_that.jobId,_that.fullName,_that.email,_that.phone,_that.yearsOfExperience,_that.coverLetter,_that.linkedInUrl,_that.availableImmediately,_that.noticePeriodWeeks,_that.appliedAt,_that.status,_that.job);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String jobId,  String fullName,  String email,  String? phone,  int yearsOfExperience,  String coverLetter,  String? linkedInUrl,  bool availableImmediately,  int noticePeriodWeeks,  DateTime appliedAt,  String status,  JobDto job)  $default,) {final _that = this;
switch (_that) {
case _JobApplicationDto():
return $default(_that.id,_that.jobId,_that.fullName,_that.email,_that.phone,_that.yearsOfExperience,_that.coverLetter,_that.linkedInUrl,_that.availableImmediately,_that.noticePeriodWeeks,_that.appliedAt,_that.status,_that.job);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String jobId,  String fullName,  String email,  String? phone,  int yearsOfExperience,  String coverLetter,  String? linkedInUrl,  bool availableImmediately,  int noticePeriodWeeks,  DateTime appliedAt,  String status,  JobDto job)?  $default,) {final _that = this;
switch (_that) {
case _JobApplicationDto() when $default != null:
return $default(_that.id,_that.jobId,_that.fullName,_that.email,_that.phone,_that.yearsOfExperience,_that.coverLetter,_that.linkedInUrl,_that.availableImmediately,_that.noticePeriodWeeks,_that.appliedAt,_that.status,_that.job);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobApplicationDto implements JobApplicationDto {
  const _JobApplicationDto({required this.id, required this.jobId, required this.fullName, required this.email, this.phone, required this.yearsOfExperience, required this.coverLetter, this.linkedInUrl, required this.availableImmediately, required this.noticePeriodWeeks, required this.appliedAt, required this.status, required this.job});
  factory _JobApplicationDto.fromJson(Map<String, dynamic> json) => _$JobApplicationDtoFromJson(json);

@override final  String id;
@override final  String jobId;
@override final  String fullName;
@override final  String email;
@override final  String? phone;
@override final  int yearsOfExperience;
@override final  String coverLetter;
@override final  String? linkedInUrl;
@override final  bool availableImmediately;
@override final  int noticePeriodWeeks;
@override final  DateTime appliedAt;
@override final  String status;
@override final  JobDto job;

/// Create a copy of JobApplicationDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobApplicationDtoCopyWith<_JobApplicationDto> get copyWith => __$JobApplicationDtoCopyWithImpl<_JobApplicationDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobApplicationDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobApplicationDto&&(identical(other.id, id) || other.id == id)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.fullName, fullName) || other.fullName == fullName)&&(identical(other.email, email) || other.email == email)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.yearsOfExperience, yearsOfExperience) || other.yearsOfExperience == yearsOfExperience)&&(identical(other.coverLetter, coverLetter) || other.coverLetter == coverLetter)&&(identical(other.linkedInUrl, linkedInUrl) || other.linkedInUrl == linkedInUrl)&&(identical(other.availableImmediately, availableImmediately) || other.availableImmediately == availableImmediately)&&(identical(other.noticePeriodWeeks, noticePeriodWeeks) || other.noticePeriodWeeks == noticePeriodWeeks)&&(identical(other.appliedAt, appliedAt) || other.appliedAt == appliedAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.job, job) || other.job == job));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,jobId,fullName,email,phone,yearsOfExperience,coverLetter,linkedInUrl,availableImmediately,noticePeriodWeeks,appliedAt,status,job);

@override
String toString() {
  return 'JobApplicationDto(id: $id, jobId: $jobId, fullName: $fullName, email: $email, phone: $phone, yearsOfExperience: $yearsOfExperience, coverLetter: $coverLetter, linkedInUrl: $linkedInUrl, availableImmediately: $availableImmediately, noticePeriodWeeks: $noticePeriodWeeks, appliedAt: $appliedAt, status: $status, job: $job)';
}


}

/// @nodoc
abstract mixin class _$JobApplicationDtoCopyWith<$Res> implements $JobApplicationDtoCopyWith<$Res> {
  factory _$JobApplicationDtoCopyWith(_JobApplicationDto value, $Res Function(_JobApplicationDto) _then) = __$JobApplicationDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String jobId, String fullName, String email, String? phone, int yearsOfExperience, String coverLetter, String? linkedInUrl, bool availableImmediately, int noticePeriodWeeks, DateTime appliedAt, String status, JobDto job
});


@override $JobDtoCopyWith<$Res> get job;

}
/// @nodoc
class __$JobApplicationDtoCopyWithImpl<$Res>
    implements _$JobApplicationDtoCopyWith<$Res> {
  __$JobApplicationDtoCopyWithImpl(this._self, this._then);

  final _JobApplicationDto _self;
  final $Res Function(_JobApplicationDto) _then;

/// Create a copy of JobApplicationDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? jobId = null,Object? fullName = null,Object? email = null,Object? phone = freezed,Object? yearsOfExperience = null,Object? coverLetter = null,Object? linkedInUrl = freezed,Object? availableImmediately = null,Object? noticePeriodWeeks = null,Object? appliedAt = null,Object? status = null,Object? job = null,}) {
  return _then(_JobApplicationDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,fullName: null == fullName ? _self.fullName : fullName // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phone: freezed == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String?,yearsOfExperience: null == yearsOfExperience ? _self.yearsOfExperience : yearsOfExperience // ignore: cast_nullable_to_non_nullable
as int,coverLetter: null == coverLetter ? _self.coverLetter : coverLetter // ignore: cast_nullable_to_non_nullable
as String,linkedInUrl: freezed == linkedInUrl ? _self.linkedInUrl : linkedInUrl // ignore: cast_nullable_to_non_nullable
as String?,availableImmediately: null == availableImmediately ? _self.availableImmediately : availableImmediately // ignore: cast_nullable_to_non_nullable
as bool,noticePeriodWeeks: null == noticePeriodWeeks ? _self.noticePeriodWeeks : noticePeriodWeeks // ignore: cast_nullable_to_non_nullable
as int,appliedAt: null == appliedAt ? _self.appliedAt : appliedAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as String,job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as JobDto,
  ));
}

/// Create a copy of JobApplicationDto
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobDtoCopyWith<$Res> get job {
  
  return $JobDtoCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// @nodoc
mixin _$ApplicationsPageDto {

 List<JobApplicationDto> get data; int get page; int get pageSize; int get totalCount;
/// Create a copy of ApplicationsPageDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationsPageDtoCopyWith<ApplicationsPageDto> get copyWith => _$ApplicationsPageDtoCopyWithImpl<ApplicationsPageDto>(this as ApplicationsPageDto, _$identity);

  /// Serializes this ApplicationsPageDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationsPageDto&&const DeepCollectionEquality().equals(other.data, data)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(data),page,pageSize,totalCount);

@override
String toString() {
  return 'ApplicationsPageDto(data: $data, page: $page, pageSize: $pageSize, totalCount: $totalCount)';
}


}

/// @nodoc
abstract mixin class $ApplicationsPageDtoCopyWith<$Res>  {
  factory $ApplicationsPageDtoCopyWith(ApplicationsPageDto value, $Res Function(ApplicationsPageDto) _then) = _$ApplicationsPageDtoCopyWithImpl;
@useResult
$Res call({
 List<JobApplicationDto> data, int page, int pageSize, int totalCount
});




}
/// @nodoc
class _$ApplicationsPageDtoCopyWithImpl<$Res>
    implements $ApplicationsPageDtoCopyWith<$Res> {
  _$ApplicationsPageDtoCopyWithImpl(this._self, this._then);

  final ApplicationsPageDto _self;
  final $Res Function(ApplicationsPageDto) _then;

/// Create a copy of ApplicationsPageDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? data = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,}) {
  return _then(_self.copyWith(
data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as List<JobApplicationDto>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ApplicationsPageDto].
extension ApplicationsPageDtoPatterns on ApplicationsPageDto {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplicationsPageDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplicationsPageDto() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplicationsPageDto value)  $default,){
final _that = this;
switch (_that) {
case _ApplicationsPageDto():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplicationsPageDto value)?  $default,){
final _that = this;
switch (_that) {
case _ApplicationsPageDto() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<JobApplicationDto> data,  int page,  int pageSize,  int totalCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplicationsPageDto() when $default != null:
return $default(_that.data,_that.page,_that.pageSize,_that.totalCount);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<JobApplicationDto> data,  int page,  int pageSize,  int totalCount)  $default,) {final _that = this;
switch (_that) {
case _ApplicationsPageDto():
return $default(_that.data,_that.page,_that.pageSize,_that.totalCount);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<JobApplicationDto> data,  int page,  int pageSize,  int totalCount)?  $default,) {final _that = this;
switch (_that) {
case _ApplicationsPageDto() when $default != null:
return $default(_that.data,_that.page,_that.pageSize,_that.totalCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ApplicationsPageDto implements ApplicationsPageDto {
  const _ApplicationsPageDto({required final  List<JobApplicationDto> data, required this.page, required this.pageSize, required this.totalCount}): _data = data;
  factory _ApplicationsPageDto.fromJson(Map<String, dynamic> json) => _$ApplicationsPageDtoFromJson(json);

 final  List<JobApplicationDto> _data;
@override List<JobApplicationDto> get data {
  if (_data is EqualUnmodifiableListView) return _data;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_data);
}

@override final  int page;
@override final  int pageSize;
@override final  int totalCount;

/// Create a copy of ApplicationsPageDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplicationsPageDtoCopyWith<_ApplicationsPageDto> get copyWith => __$ApplicationsPageDtoCopyWithImpl<_ApplicationsPageDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApplicationsPageDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplicationsPageDto&&const DeepCollectionEquality().equals(other._data, _data)&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_data),page,pageSize,totalCount);

@override
String toString() {
  return 'ApplicationsPageDto(data: $data, page: $page, pageSize: $pageSize, totalCount: $totalCount)';
}


}

/// @nodoc
abstract mixin class _$ApplicationsPageDtoCopyWith<$Res> implements $ApplicationsPageDtoCopyWith<$Res> {
  factory _$ApplicationsPageDtoCopyWith(_ApplicationsPageDto value, $Res Function(_ApplicationsPageDto) _then) = __$ApplicationsPageDtoCopyWithImpl;
@override @useResult
$Res call({
 List<JobApplicationDto> data, int page, int pageSize, int totalCount
});




}
/// @nodoc
class __$ApplicationsPageDtoCopyWithImpl<$Res>
    implements _$ApplicationsPageDtoCopyWith<$Res> {
  __$ApplicationsPageDtoCopyWithImpl(this._self, this._then);

  final _ApplicationsPageDto _self;
  final $Res Function(_ApplicationsPageDto) _then;

/// Create a copy of ApplicationsPageDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? data = null,Object? page = null,Object? pageSize = null,Object? totalCount = null,}) {
  return _then(_ApplicationsPageDto(
data: null == data ? _self._data : data // ignore: cast_nullable_to_non_nullable
as List<JobApplicationDto>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,pageSize: null == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
