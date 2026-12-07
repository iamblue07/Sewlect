// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_job_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminJobState {

 AdminJob get job; bool get acting;
/// Create a copy of AdminJobState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminJobStateCopyWith<AdminJobState> get copyWith => _$AdminJobStateCopyWithImpl<AdminJobState>(this as AdminJobState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminJobState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminJobState&&(identical(other.job, _this.job) || other.job == _this.job)&&(identical(other.acting, _this.acting) || other.acting == _this.acting));
}


@override
int get hashCode {
  final _this = this as AdminJobState;
  return Object.hash(runtimeType,_this.job,_this.acting);
}

@override
String toString() {
  final _this = this as AdminJobState;
  return 'AdminJobState(job: ${_this.job}, acting: ${_this.acting})';
}


}

/// @nodoc
abstract mixin class $AdminJobStateCopyWith<$Res>  {
  factory $AdminJobStateCopyWith(AdminJobState value, $Res Function(AdminJobState) _then) = _$AdminJobStateCopyWithImpl;
@useResult
$Res call({
 AdminJob job, bool acting
});


$AdminJobCopyWith<$Res> get job;

}
/// @nodoc
class _$AdminJobStateCopyWithImpl<$Res>
    implements $AdminJobStateCopyWith<$Res> {
  _$AdminJobStateCopyWithImpl(this._self, this._then);

  final AdminJobState _self;
  final $Res Function(AdminJobState) _then;

/// Create a copy of AdminJobState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? job = null,Object? acting = null,}) {
  return _then(AdminJobState(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as AdminJob,acting: null == acting ? _self.acting : acting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AdminJobState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminJobCopyWith<$Res> get job {
  
  return $AdminJobCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminJobState].
extension AdminJobStatePatterns on AdminJobState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminJobState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminJobState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminJobState value)  $default,){
final _that = this;
switch (_that) {
case _AdminJobState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminJobState value)?  $default,){
final _that = this;
switch (_that) {
case _AdminJobState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AdminJob job,  bool acting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminJobState() when $default != null:
return $default(_that.job,_that.acting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AdminJob job,  bool acting)  $default,) {final _that = this;
switch (_that) {
case _AdminJobState():
return $default(_that.job,_that.acting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AdminJob job,  bool acting)?  $default,) {final _that = this;
switch (_that) {
case _AdminJobState() when $default != null:
return $default(_that.job,_that.acting);case _:
  return null;

}
}

}

/// @nodoc


class _AdminJobState implements AdminJobState {
  const _AdminJobState({required this.job, this.acting = false});
  

@override final  AdminJob job;
@override@JsonKey() final  bool acting;

/// Create a copy of AdminJobState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminJobStateCopyWith<_AdminJobState> get copyWith => __$AdminJobStateCopyWithImpl<_AdminJobState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminJobState&&(identical(other.job, job) || other.job == job)&&(identical(other.acting, acting) || other.acting == acting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,job,acting);
}

@override
String toString() {
    return 'AdminJobState(job: $job, acting: $acting)';
}


}

/// @nodoc
abstract mixin class _$AdminJobStateCopyWith<$Res> implements $AdminJobStateCopyWith<$Res> {
  factory _$AdminJobStateCopyWith(_AdminJobState value, $Res Function(_AdminJobState) _then) = __$AdminJobStateCopyWithImpl;
@override @useResult
$Res call({
 AdminJob job, bool acting
});


@override $AdminJobCopyWith<$Res> get job;

}
/// @nodoc
class __$AdminJobStateCopyWithImpl<$Res>
    implements _$AdminJobStateCopyWith<$Res> {
  __$AdminJobStateCopyWithImpl(this._self, this._then);

  final _AdminJobState _self;
  final $Res Function(_AdminJobState) _then;

/// Create a copy of AdminJobState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? job = null,Object? acting = null,}) {
  return _then(_AdminJobState(
job: null == job ? _self.job : job // ignore: cast_nullable_to_non_nullable
as AdminJob,acting: null == acting ? _self.acting : acting // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AdminJobState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminJobCopyWith<$Res> get job {
  
  return $AdminJobCopyWith<$Res>(_self.job, (value) {
    return _then(_self.copyWith(job: value));
  });
}
}

// dart format on
