// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_dto.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$JobDto {

 String get id; String get title;// Defaults preserve the old hand-written fromJson's `?? ''` fallback -
// no behaviour change, just declared differently.
 String get description;// A flat string, e.g. "PoneloPele" - NOT a nested company object. The
// raw Job entity has a Company navigation property, but the API's own
// DTO flattens it down to just the name before sending it. This is
// exactly the kind of thing Question 1 warned about: the wire format
// is not the same as the C# entity shape.
 String get company; String get location;// e.g. "FullTime", "PartTime", "Contract", "Internship" - confirmed
// against real data, matches JobListing's _employmentTypeLabel mapping.
 String get type;// DateTime fields - json_serializable parses/writes these as ISO8601
// strings automatically just from the declared type, no annotation
// needed.
 DateTime get closingDate; DateTime get postedAt; bool get isActive;// Already formatted server-side, e.g. "R30 333 – R40 444 pm". Not used
// yet (our model formats its own displaySalary), but captured in case
// we want the API's formatting later instead of our own.
 String get salaryDisplay; double? get salaryMin; double? get salaryMax; int get applicationCount;
/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobDtoCopyWith<JobDto> get copyWith => _$JobDtoCopyWithImpl<JobDto>(this as JobDto, _$identity);

  /// Serializes this JobDto to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.company, company) || other.company == company)&&(identical(other.location, location) || other.location == location)&&(identical(other.type, type) || other.type == type)&&(identical(other.closingDate, closingDate) || other.closingDate == closingDate)&&(identical(other.postedAt, postedAt) || other.postedAt == postedAt)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.salaryDisplay, salaryDisplay) || other.salaryDisplay == salaryDisplay)&&(identical(other.salaryMin, salaryMin) || other.salaryMin == salaryMin)&&(identical(other.salaryMax, salaryMax) || other.salaryMax == salaryMax)&&(identical(other.applicationCount, applicationCount) || other.applicationCount == applicationCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,company,location,type,closingDate,postedAt,isActive,salaryDisplay,salaryMin,salaryMax,applicationCount);

@override
String toString() {
  return 'JobDto(id: $id, title: $title, description: $description, company: $company, location: $location, type: $type, closingDate: $closingDate, postedAt: $postedAt, isActive: $isActive, salaryDisplay: $salaryDisplay, salaryMin: $salaryMin, salaryMax: $salaryMax, applicationCount: $applicationCount)';
}


}

/// @nodoc
abstract mixin class $JobDtoCopyWith<$Res>  {
  factory $JobDtoCopyWith(JobDto value, $Res Function(JobDto) _then) = _$JobDtoCopyWithImpl;
@useResult
$Res call({
 String id, String title, String description, String company, String location, String type, DateTime closingDate, DateTime postedAt, bool isActive, String salaryDisplay, double? salaryMin, double? salaryMax, int applicationCount
});




}
/// @nodoc
class _$JobDtoCopyWithImpl<$Res>
    implements $JobDtoCopyWith<$Res> {
  _$JobDtoCopyWithImpl(this._self, this._then);

  final JobDto _self;
  final $Res Function(JobDto) _then;

/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = null,Object? company = null,Object? location = null,Object? type = null,Object? closingDate = null,Object? postedAt = null,Object? isActive = null,Object? salaryDisplay = null,Object? salaryMin = freezed,Object? salaryMax = freezed,Object? applicationCount = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,company: null == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,closingDate: null == closingDate ? _self.closingDate : closingDate // ignore: cast_nullable_to_non_nullable
as DateTime,postedAt: null == postedAt ? _self.postedAt : postedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,salaryDisplay: null == salaryDisplay ? _self.salaryDisplay : salaryDisplay // ignore: cast_nullable_to_non_nullable
as String,salaryMin: freezed == salaryMin ? _self.salaryMin : salaryMin // ignore: cast_nullable_to_non_nullable
as double?,salaryMax: freezed == salaryMax ? _self.salaryMax : salaryMax // ignore: cast_nullable_to_non_nullable
as double?,applicationCount: null == applicationCount ? _self.applicationCount : applicationCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [JobDto].
extension JobDtoPatterns on JobDto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobDto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobDto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobDto value)  $default,){
final _that = this;
switch (_that) {
case _JobDto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobDto value)?  $default,){
final _that = this;
switch (_that) {
case _JobDto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String company,  String location,  String type,  DateTime closingDate,  DateTime postedAt,  bool isActive,  String salaryDisplay,  double? salaryMin,  double? salaryMax,  int applicationCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobDto() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.company,_that.location,_that.type,_that.closingDate,_that.postedAt,_that.isActive,_that.salaryDisplay,_that.salaryMin,_that.salaryMax,_that.applicationCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String description,  String company,  String location,  String type,  DateTime closingDate,  DateTime postedAt,  bool isActive,  String salaryDisplay,  double? salaryMin,  double? salaryMax,  int applicationCount)  $default,) {final _that = this;
switch (_that) {
case _JobDto():
return $default(_that.id,_that.title,_that.description,_that.company,_that.location,_that.type,_that.closingDate,_that.postedAt,_that.isActive,_that.salaryDisplay,_that.salaryMin,_that.salaryMax,_that.applicationCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String description,  String company,  String location,  String type,  DateTime closingDate,  DateTime postedAt,  bool isActive,  String salaryDisplay,  double? salaryMin,  double? salaryMax,  int applicationCount)?  $default,) {final _that = this;
switch (_that) {
case _JobDto() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.company,_that.location,_that.type,_that.closingDate,_that.postedAt,_that.isActive,_that.salaryDisplay,_that.salaryMin,_that.salaryMax,_that.applicationCount);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobDto implements JobDto {
  const _JobDto({required this.id, required this.title, this.description = '', required this.company, required this.location, required this.type, required this.closingDate, required this.postedAt, required this.isActive, this.salaryDisplay = '', this.salaryMin, this.salaryMax, this.applicationCount = 0});
  factory _JobDto.fromJson(Map<String, dynamic> json) => _$JobDtoFromJson(json);

@override final  String id;
@override final  String title;
// Defaults preserve the old hand-written fromJson's `?? ''` fallback -
// no behaviour change, just declared differently.
@override@JsonKey() final  String description;
// A flat string, e.g. "PoneloPele" - NOT a nested company object. The
// raw Job entity has a Company navigation property, but the API's own
// DTO flattens it down to just the name before sending it. This is
// exactly the kind of thing Question 1 warned about: the wire format
// is not the same as the C# entity shape.
@override final  String company;
@override final  String location;
// e.g. "FullTime", "PartTime", "Contract", "Internship" - confirmed
// against real data, matches JobListing's _employmentTypeLabel mapping.
@override final  String type;
// DateTime fields - json_serializable parses/writes these as ISO8601
// strings automatically just from the declared type, no annotation
// needed.
@override final  DateTime closingDate;
@override final  DateTime postedAt;
@override final  bool isActive;
// Already formatted server-side, e.g. "R30 333 – R40 444 pm". Not used
// yet (our model formats its own displaySalary), but captured in case
// we want the API's formatting later instead of our own.
@override@JsonKey() final  String salaryDisplay;
@override final  double? salaryMin;
@override final  double? salaryMax;
@override@JsonKey() final  int applicationCount;

/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobDtoCopyWith<_JobDto> get copyWith => __$JobDtoCopyWithImpl<_JobDto>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobDtoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobDto&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.company, company) || other.company == company)&&(identical(other.location, location) || other.location == location)&&(identical(other.type, type) || other.type == type)&&(identical(other.closingDate, closingDate) || other.closingDate == closingDate)&&(identical(other.postedAt, postedAt) || other.postedAt == postedAt)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.salaryDisplay, salaryDisplay) || other.salaryDisplay == salaryDisplay)&&(identical(other.salaryMin, salaryMin) || other.salaryMin == salaryMin)&&(identical(other.salaryMax, salaryMax) || other.salaryMax == salaryMax)&&(identical(other.applicationCount, applicationCount) || other.applicationCount == applicationCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,title,description,company,location,type,closingDate,postedAt,isActive,salaryDisplay,salaryMin,salaryMax,applicationCount);

@override
String toString() {
  return 'JobDto(id: $id, title: $title, description: $description, company: $company, location: $location, type: $type, closingDate: $closingDate, postedAt: $postedAt, isActive: $isActive, salaryDisplay: $salaryDisplay, salaryMin: $salaryMin, salaryMax: $salaryMax, applicationCount: $applicationCount)';
}


}

/// @nodoc
abstract mixin class _$JobDtoCopyWith<$Res> implements $JobDtoCopyWith<$Res> {
  factory _$JobDtoCopyWith(_JobDto value, $Res Function(_JobDto) _then) = __$JobDtoCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String description, String company, String location, String type, DateTime closingDate, DateTime postedAt, bool isActive, String salaryDisplay, double? salaryMin, double? salaryMax, int applicationCount
});




}
/// @nodoc
class __$JobDtoCopyWithImpl<$Res>
    implements _$JobDtoCopyWith<$Res> {
  __$JobDtoCopyWithImpl(this._self, this._then);

  final _JobDto _self;
  final $Res Function(_JobDto) _then;

/// Create a copy of JobDto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = null,Object? company = null,Object? location = null,Object? type = null,Object? closingDate = null,Object? postedAt = null,Object? isActive = null,Object? salaryDisplay = null,Object? salaryMin = freezed,Object? salaryMax = freezed,Object? applicationCount = null,}) {
  return _then(_JobDto(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,company: null == company ? _self.company : company // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,closingDate: null == closingDate ? _self.closingDate : closingDate // ignore: cast_nullable_to_non_nullable
as DateTime,postedAt: null == postedAt ? _self.postedAt : postedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,salaryDisplay: null == salaryDisplay ? _self.salaryDisplay : salaryDisplay // ignore: cast_nullable_to_non_nullable
as String,salaryMin: freezed == salaryMin ? _self.salaryMin : salaryMin // ignore: cast_nullable_to_non_nullable
as double?,salaryMax: freezed == salaryMax ? _self.salaryMax : salaryMax // ignore: cast_nullable_to_non_nullable
as double?,applicationCount: null == applicationCount ? _self.applicationCount : applicationCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
