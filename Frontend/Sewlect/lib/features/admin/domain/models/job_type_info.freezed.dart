// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_type_info.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$JobTypeInfo {

 AdminJobKind get kind; String get conflictGroup; Set<JobParameter> get parameters; bool get available; JobUnavailableReason? get unavailableReason;
/// Create a copy of JobTypeInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobTypeInfoCopyWith<JobTypeInfo> get copyWith => _$JobTypeInfoCopyWithImpl<JobTypeInfo>(this as JobTypeInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as JobTypeInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobTypeInfo&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.conflictGroup, _this.conflictGroup) || other.conflictGroup == _this.conflictGroup)&&const DeepCollectionEquality().equals(other.parameters, _this.parameters)&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.unavailableReason, _this.unavailableReason) || other.unavailableReason == _this.unavailableReason));
}


@override
int get hashCode {
  final _this = this as JobTypeInfo;
  return Object.hash(runtimeType,_this.kind,_this.conflictGroup,const DeepCollectionEquality().hash(_this.parameters),_this.available,_this.unavailableReason);
}

@override
String toString() {
  final _this = this as JobTypeInfo;
  return 'JobTypeInfo(kind: ${_this.kind}, conflictGroup: ${_this.conflictGroup}, parameters: ${_this.parameters}, available: ${_this.available}, unavailableReason: ${_this.unavailableReason})';
}


}

/// @nodoc
abstract mixin class $JobTypeInfoCopyWith<$Res>  {
  factory $JobTypeInfoCopyWith(JobTypeInfo value, $Res Function(JobTypeInfo) _then) = _$JobTypeInfoCopyWithImpl;
@useResult
$Res call({
 AdminJobKind kind, String conflictGroup, Set<JobParameter> parameters, bool available, JobUnavailableReason? unavailableReason
});




}
/// @nodoc
class _$JobTypeInfoCopyWithImpl<$Res>
    implements $JobTypeInfoCopyWith<$Res> {
  _$JobTypeInfoCopyWithImpl(this._self, this._then);

  final JobTypeInfo _self;
  final $Res Function(JobTypeInfo) _then;

/// Create a copy of JobTypeInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? conflictGroup = null,Object? parameters = null,Object? available = null,Object? unavailableReason = freezed,}) {
  return _then(JobTypeInfo(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AdminJobKind,conflictGroup: null == conflictGroup ? _self.conflictGroup : conflictGroup // ignore: cast_nullable_to_non_nullable
as String,parameters: null == parameters ? _self.parameters : parameters // ignore: cast_nullable_to_non_nullable
as Set<JobParameter>,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,unavailableReason: freezed == unavailableReason ? _self.unavailableReason : unavailableReason // ignore: cast_nullable_to_non_nullable
as JobUnavailableReason?,
  ));
}

}


/// Adds pattern-matching-related methods to [JobTypeInfo].
extension JobTypeInfoPatterns on JobTypeInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobTypeInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobTypeInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobTypeInfo value)  $default,){
final _that = this;
switch (_that) {
case _JobTypeInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobTypeInfo value)?  $default,){
final _that = this;
switch (_that) {
case _JobTypeInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AdminJobKind kind,  String conflictGroup,  Set<JobParameter> parameters,  bool available,  JobUnavailableReason? unavailableReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobTypeInfo() when $default != null:
return $default(_that.kind,_that.conflictGroup,_that.parameters,_that.available,_that.unavailableReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AdminJobKind kind,  String conflictGroup,  Set<JobParameter> parameters,  bool available,  JobUnavailableReason? unavailableReason)  $default,) {final _that = this;
switch (_that) {
case _JobTypeInfo():
return $default(_that.kind,_that.conflictGroup,_that.parameters,_that.available,_that.unavailableReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AdminJobKind kind,  String conflictGroup,  Set<JobParameter> parameters,  bool available,  JobUnavailableReason? unavailableReason)?  $default,) {final _that = this;
switch (_that) {
case _JobTypeInfo() when $default != null:
return $default(_that.kind,_that.conflictGroup,_that.parameters,_that.available,_that.unavailableReason);case _:
  return null;

}
}

}

/// @nodoc


class _JobTypeInfo implements JobTypeInfo {
  const _JobTypeInfo({required this.kind, required this.conflictGroup, required  Set<JobParameter> parameters, this.available = true, this.unavailableReason}): _parameters = parameters;
  

@override final  AdminJobKind kind;
@override final  String conflictGroup;
 final  Set<JobParameter> _parameters;
@override Set<JobParameter> get parameters {
  if (_parameters is EqualUnmodifiableSetView) return _parameters;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_parameters);
}

@override@JsonKey() final  bool available;
@override final  JobUnavailableReason? unavailableReason;

/// Create a copy of JobTypeInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobTypeInfoCopyWith<_JobTypeInfo> get copyWith => __$JobTypeInfoCopyWithImpl<_JobTypeInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobTypeInfo&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.conflictGroup, conflictGroup) || other.conflictGroup == conflictGroup)&&const DeepCollectionEquality().equals(other.parameters, _parameters)&&(identical(other.available, available) || other.available == available)&&(identical(other.unavailableReason, unavailableReason) || other.unavailableReason == unavailableReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,conflictGroup,const DeepCollectionEquality().hash(_parameters),available,unavailableReason);
}

@override
String toString() {
    return 'JobTypeInfo(kind: $kind, conflictGroup: $conflictGroup, parameters: $parameters, available: $available, unavailableReason: $unavailableReason)';
}


}

/// @nodoc
abstract mixin class _$JobTypeInfoCopyWith<$Res> implements $JobTypeInfoCopyWith<$Res> {
  factory _$JobTypeInfoCopyWith(_JobTypeInfo value, $Res Function(_JobTypeInfo) _then) = __$JobTypeInfoCopyWithImpl;
@override @useResult
$Res call({
 AdminJobKind kind, String conflictGroup, Set<JobParameter> parameters, bool available, JobUnavailableReason? unavailableReason
});




}
/// @nodoc
class __$JobTypeInfoCopyWithImpl<$Res>
    implements _$JobTypeInfoCopyWith<$Res> {
  __$JobTypeInfoCopyWithImpl(this._self, this._then);

  final _JobTypeInfo _self;
  final $Res Function(_JobTypeInfo) _then;

/// Create a copy of JobTypeInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? conflictGroup = null,Object? parameters = null,Object? available = null,Object? unavailableReason = freezed,}) {
  return _then(_JobTypeInfo(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as AdminJobKind,conflictGroup: null == conflictGroup ? _self.conflictGroup : conflictGroup // ignore: cast_nullable_to_non_nullable
as String,parameters: null == parameters ? _self._parameters : parameters // ignore: cast_nullable_to_non_nullable
as Set<JobParameter>,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,unavailableReason: freezed == unavailableReason ? _self.unavailableReason : unavailableReason // ignore: cast_nullable_to_non_nullable
as JobUnavailableReason?,
  ));
}


}

// dart format on
