// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_job.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminJob {

 String get id; AdminJobKind get kind; String get conflictGroup; AdminJobStatus get status; JobParameters get parameters; int get total; int get processed; int get failed; int get attempt; bool get cancelRequested; List<JobError> get recentErrors; Map<String, int> get summary; DateTime get createdAt; String? get errorMessage; DateTime? get startedAt; DateTime? get lastProgressAt; DateTime? get finishedAt; double? get itemsPerMinute; DateTime? get estimatedFinishAt;
/// Create a copy of AdminJob
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminJobCopyWith<AdminJob> get copyWith => _$AdminJobCopyWithImpl<AdminJob>(this as AdminJob, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminJob;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminJob&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.conflictGroup, _this.conflictGroup) || other.conflictGroup == _this.conflictGroup)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.parameters, _this.parameters) || other.parameters == _this.parameters)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.processed, _this.processed) || other.processed == _this.processed)&&(identical(other.failed, _this.failed) || other.failed == _this.failed)&&(identical(other.attempt, _this.attempt) || other.attempt == _this.attempt)&&(identical(other.cancelRequested, _this.cancelRequested) || other.cancelRequested == _this.cancelRequested)&&const DeepCollectionEquality().equals(other.recentErrors, _this.recentErrors)&&const DeepCollectionEquality().equals(other.summary, _this.summary)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.errorMessage, _this.errorMessage) || other.errorMessage == _this.errorMessage)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.lastProgressAt, _this.lastProgressAt) || other.lastProgressAt == _this.lastProgressAt)&&(identical(other.finishedAt, _this.finishedAt) || other.finishedAt == _this.finishedAt)&&(identical(other.itemsPerMinute, _this.itemsPerMinute) || other.itemsPerMinute == _this.itemsPerMinute)&&(identical(other.estimatedFinishAt, _this.estimatedFinishAt) || other.estimatedFinishAt == _this.estimatedFinishAt));
}


@override
int get hashCode {
  final _this = this as AdminJob;
  return Object.hashAll([runtimeType,_this.id,_this.kind,_this.conflictGroup,_this.status,_this.parameters,_this.total,_this.processed,_this.failed,_this.attempt,_this.cancelRequested,const DeepCollectionEquality().hash(_this.recentErrors),const DeepCollectionEquality().hash(_this.summary),_this.createdAt,_this.errorMessage,_this.startedAt,_this.lastProgressAt,_this.finishedAt,_this.itemsPerMinute,_this.estimatedFinishAt]);
}

@override
String toString() {
  final _this = this as AdminJob;
  return 'AdminJob(id: ${_this.id}, kind: ${_this.kind}, conflictGroup: ${_this.conflictGroup}, status: ${_this.status}, parameters: ${_this.parameters}, total: ${_this.total}, processed: ${_this.processed}, failed: ${_this.failed}, attempt: ${_this.attempt}, cancelRequested: ${_this.cancelRequested}, recentErrors: ${_this.recentErrors}, summary: ${_this.summary}, createdAt: ${_this.createdAt}, errorMessage: ${_this.errorMessage}, startedAt: ${_this.startedAt}, lastProgressAt: ${_this.lastProgressAt}, finishedAt: ${_this.finishedAt}, itemsPerMinute: ${_this.itemsPerMinute}, estimatedFinishAt: ${_this.estimatedFinishAt})';
}


}

/// @nodoc
abstract mixin class $AdminJobCopyWith<$Res>  {
  factory $AdminJobCopyWith(AdminJob value, $Res Function(AdminJob) _then) = _$AdminJobCopyWithImpl;
@useResult
$Res call({
 String id, AdminJobKind kind, String conflictGroup, AdminJobStatus status, JobParameters parameters, int total, int processed, int failed, int attempt, bool cancelRequested, List<JobError> recentErrors, Map<String, int> summary, DateTime createdAt, String? errorMessage, DateTime? startedAt, DateTime? lastProgressAt, DateTime? finishedAt, double? itemsPerMinute, DateTime? estimatedFinishAt
});


$JobParametersCopyWith<$Res> get parameters;

}
/// @nodoc
class _$AdminJobCopyWithImpl<$Res>
    implements $AdminJobCopyWith<$Res> {
  _$AdminJobCopyWithImpl(this._self, this._then);

  final AdminJob _self;
  final $Res Function(AdminJob) _then;

/// Create a copy of AdminJob
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? kind = null,Object? conflictGroup = null,Object? status = null,Object? parameters = null,Object? total = null,Object? processed = null,Object? failed = null,Object? attempt = null,Object? cancelRequested = null,Object? recentErrors = null,Object? summary = null,Object? createdAt = null,Object? errorMessage = freezed,Object? startedAt = freezed,Object? lastProgressAt = freezed,Object? finishedAt = freezed,Object? itemsPerMinute = freezed,Object? estimatedFinishAt = freezed,}) {
  return _then(AdminJob(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AdminJobKind,conflictGroup: null == conflictGroup ? _self.conflictGroup : conflictGroup // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminJobStatus,parameters: null == parameters ? _self.parameters : parameters // ignore: cast_nullable_to_non_nullable
as JobParameters,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,processed: null == processed ? _self.processed : processed // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as int,attempt: null == attempt ? _self.attempt : attempt // ignore: cast_nullable_to_non_nullable
as int,cancelRequested: null == cancelRequested ? _self.cancelRequested : cancelRequested // ignore: cast_nullable_to_non_nullable
as bool,recentErrors: null == recentErrors ? _self.recentErrors : recentErrors // ignore: cast_nullable_to_non_nullable
as List<JobError>,summary: null == summary ? _self.summary : summary // ignore: cast_nullable_to_non_nullable
as Map<String, int>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastProgressAt: freezed == lastProgressAt ? _self.lastProgressAt : lastProgressAt // ignore: cast_nullable_to_non_nullable
as DateTime?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,itemsPerMinute: freezed == itemsPerMinute ? _self.itemsPerMinute : itemsPerMinute // ignore: cast_nullable_to_non_nullable
as double?,estimatedFinishAt: freezed == estimatedFinishAt ? _self.estimatedFinishAt : estimatedFinishAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of AdminJob
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobParametersCopyWith<$Res> get parameters {
  
  return $JobParametersCopyWith<$Res>(_self.parameters, (value) {
    return _then(_self.copyWith(parameters: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminJob].
extension AdminJobPatterns on AdminJob {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminJob value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminJob() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminJob value)  $default,){
final _that = this;
switch (_that) {
case _AdminJob():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminJob value)?  $default,){
final _that = this;
switch (_that) {
case _AdminJob() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  AdminJobKind kind,  String conflictGroup,  AdminJobStatus status,  JobParameters parameters,  int total,  int processed,  int failed,  int attempt,  bool cancelRequested,  List<JobError> recentErrors,  Map<String, int> summary,  DateTime createdAt,  String? errorMessage,  DateTime? startedAt,  DateTime? lastProgressAt,  DateTime? finishedAt,  double? itemsPerMinute,  DateTime? estimatedFinishAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminJob() when $default != null:
return $default(_that.id,_that.kind,_that.conflictGroup,_that.status,_that.parameters,_that.total,_that.processed,_that.failed,_that.attempt,_that.cancelRequested,_that.recentErrors,_that.summary,_that.createdAt,_that.errorMessage,_that.startedAt,_that.lastProgressAt,_that.finishedAt,_that.itemsPerMinute,_that.estimatedFinishAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  AdminJobKind kind,  String conflictGroup,  AdminJobStatus status,  JobParameters parameters,  int total,  int processed,  int failed,  int attempt,  bool cancelRequested,  List<JobError> recentErrors,  Map<String, int> summary,  DateTime createdAt,  String? errorMessage,  DateTime? startedAt,  DateTime? lastProgressAt,  DateTime? finishedAt,  double? itemsPerMinute,  DateTime? estimatedFinishAt)  $default,) {final _that = this;
switch (_that) {
case _AdminJob():
return $default(_that.id,_that.kind,_that.conflictGroup,_that.status,_that.parameters,_that.total,_that.processed,_that.failed,_that.attempt,_that.cancelRequested,_that.recentErrors,_that.summary,_that.createdAt,_that.errorMessage,_that.startedAt,_that.lastProgressAt,_that.finishedAt,_that.itemsPerMinute,_that.estimatedFinishAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  AdminJobKind kind,  String conflictGroup,  AdminJobStatus status,  JobParameters parameters,  int total,  int processed,  int failed,  int attempt,  bool cancelRequested,  List<JobError> recentErrors,  Map<String, int> summary,  DateTime createdAt,  String? errorMessage,  DateTime? startedAt,  DateTime? lastProgressAt,  DateTime? finishedAt,  double? itemsPerMinute,  DateTime? estimatedFinishAt)?  $default,) {final _that = this;
switch (_that) {
case _AdminJob() when $default != null:
return $default(_that.id,_that.kind,_that.conflictGroup,_that.status,_that.parameters,_that.total,_that.processed,_that.failed,_that.attempt,_that.cancelRequested,_that.recentErrors,_that.summary,_that.createdAt,_that.errorMessage,_that.startedAt,_that.lastProgressAt,_that.finishedAt,_that.itemsPerMinute,_that.estimatedFinishAt);case _:
  return null;

}
}

}

/// @nodoc


class _AdminJob extends AdminJob {
  const _AdminJob({required this.id, required this.kind, required this.conflictGroup, required this.status, required this.parameters, required this.total, required this.processed, required this.failed, required this.attempt, required this.cancelRequested, required  List<JobError> recentErrors, required  Map<String, int> summary, required this.createdAt, this.errorMessage, this.startedAt, this.lastProgressAt, this.finishedAt, this.itemsPerMinute, this.estimatedFinishAt}): _recentErrors = recentErrors,_summary = summary,super._();
  

@override final  String id;
@override final  AdminJobKind kind;
@override final  String conflictGroup;
@override final  AdminJobStatus status;
@override final  JobParameters parameters;
@override final  int total;
@override final  int processed;
@override final  int failed;
@override final  int attempt;
@override final  bool cancelRequested;
 final  List<JobError> _recentErrors;
@override List<JobError> get recentErrors {
  if (_recentErrors is EqualUnmodifiableListView) return _recentErrors;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recentErrors);
}

 final  Map<String, int> _summary;
@override Map<String, int> get summary {
  if (_summary is EqualUnmodifiableMapView) return _summary;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_summary);
}

@override final  DateTime createdAt;
@override final  String? errorMessage;
@override final  DateTime? startedAt;
@override final  DateTime? lastProgressAt;
@override final  DateTime? finishedAt;
@override final  double? itemsPerMinute;
@override final  DateTime? estimatedFinishAt;

/// Create a copy of AdminJob
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminJobCopyWith<_AdminJob> get copyWith => __$AdminJobCopyWithImpl<_AdminJob>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminJob&&(identical(other.id, id) || other.id == id)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.conflictGroup, conflictGroup) || other.conflictGroup == conflictGroup)&&(identical(other.status, status) || other.status == status)&&(identical(other.parameters, parameters) || other.parameters == parameters)&&(identical(other.total, total) || other.total == total)&&(identical(other.processed, processed) || other.processed == processed)&&(identical(other.failed, failed) || other.failed == failed)&&(identical(other.attempt, attempt) || other.attempt == attempt)&&(identical(other.cancelRequested, cancelRequested) || other.cancelRequested == cancelRequested)&&const DeepCollectionEquality().equals(other.recentErrors, _recentErrors)&&const DeepCollectionEquality().equals(other.summary, _summary)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.errorMessage, errorMessage) || other.errorMessage == errorMessage)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.lastProgressAt, lastProgressAt) || other.lastProgressAt == lastProgressAt)&&(identical(other.finishedAt, finishedAt) || other.finishedAt == finishedAt)&&(identical(other.itemsPerMinute, itemsPerMinute) || other.itemsPerMinute == itemsPerMinute)&&(identical(other.estimatedFinishAt, estimatedFinishAt) || other.estimatedFinishAt == estimatedFinishAt));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,kind,conflictGroup,status,parameters,total,processed,failed,attempt,cancelRequested,const DeepCollectionEquality().hash(_recentErrors),const DeepCollectionEquality().hash(_summary),createdAt,errorMessage,startedAt,lastProgressAt,finishedAt,itemsPerMinute,estimatedFinishAt]);
}

@override
String toString() {
    return 'AdminJob(id: $id, kind: $kind, conflictGroup: $conflictGroup, status: $status, parameters: $parameters, total: $total, processed: $processed, failed: $failed, attempt: $attempt, cancelRequested: $cancelRequested, recentErrors: $recentErrors, summary: $summary, createdAt: $createdAt, errorMessage: $errorMessage, startedAt: $startedAt, lastProgressAt: $lastProgressAt, finishedAt: $finishedAt, itemsPerMinute: $itemsPerMinute, estimatedFinishAt: $estimatedFinishAt)';
}


}

/// @nodoc
abstract mixin class _$AdminJobCopyWith<$Res> implements $AdminJobCopyWith<$Res> {
  factory _$AdminJobCopyWith(_AdminJob value, $Res Function(_AdminJob) _then) = __$AdminJobCopyWithImpl;
@override @useResult
$Res call({
 String id, AdminJobKind kind, String conflictGroup, AdminJobStatus status, JobParameters parameters, int total, int processed, int failed, int attempt, bool cancelRequested, List<JobError> recentErrors, Map<String, int> summary, DateTime createdAt, String? errorMessage, DateTime? startedAt, DateTime? lastProgressAt, DateTime? finishedAt, double? itemsPerMinute, DateTime? estimatedFinishAt
});


@override $JobParametersCopyWith<$Res> get parameters;

}
/// @nodoc
class __$AdminJobCopyWithImpl<$Res>
    implements _$AdminJobCopyWith<$Res> {
  __$AdminJobCopyWithImpl(this._self, this._then);

  final _AdminJob _self;
  final $Res Function(_AdminJob) _then;

/// Create a copy of AdminJob
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? kind = null,Object? conflictGroup = null,Object? status = null,Object? parameters = null,Object? total = null,Object? processed = null,Object? failed = null,Object? attempt = null,Object? cancelRequested = null,Object? recentErrors = null,Object? summary = null,Object? createdAt = null,Object? errorMessage = freezed,Object? startedAt = freezed,Object? lastProgressAt = freezed,Object? finishedAt = freezed,Object? itemsPerMinute = freezed,Object? estimatedFinishAt = freezed,}) {
  return _then(_AdminJob(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AdminJobKind,conflictGroup: null == conflictGroup ? _self.conflictGroup : conflictGroup // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AdminJobStatus,parameters: null == parameters ? _self.parameters : parameters // ignore: cast_nullable_to_non_nullable
as JobParameters,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,processed: null == processed ? _self.processed : processed // ignore: cast_nullable_to_non_nullable
as int,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as int,attempt: null == attempt ? _self.attempt : attempt // ignore: cast_nullable_to_non_nullable
as int,cancelRequested: null == cancelRequested ? _self.cancelRequested : cancelRequested // ignore: cast_nullable_to_non_nullable
as bool,recentErrors: null == recentErrors ? _self._recentErrors : recentErrors // ignore: cast_nullable_to_non_nullable
as List<JobError>,summary: null == summary ? _self._summary : summary // ignore: cast_nullable_to_non_nullable
as Map<String, int>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,errorMessage: freezed == errorMessage ? _self.errorMessage : errorMessage // ignore: cast_nullable_to_non_nullable
as String?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastProgressAt: freezed == lastProgressAt ? _self.lastProgressAt : lastProgressAt // ignore: cast_nullable_to_non_nullable
as DateTime?,finishedAt: freezed == finishedAt ? _self.finishedAt : finishedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,itemsPerMinute: freezed == itemsPerMinute ? _self.itemsPerMinute : itemsPerMinute // ignore: cast_nullable_to_non_nullable
as double?,estimatedFinishAt: freezed == estimatedFinishAt ? _self.estimatedFinishAt : estimatedFinishAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of AdminJob
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$JobParametersCopyWith<$Res> get parameters {
  
  return $JobParametersCopyWith<$Res>(_self.parameters, (value) {
    return _then(_self.copyWith(parameters: value));
  });
}
}

// dart format on
