// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_jobs_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminJobsState {

 PagedListState<AdminJob> get jobs;
/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminJobsStateCopyWith<AdminJobsState> get copyWith => _$AdminJobsStateCopyWithImpl<AdminJobsState>(this as AdminJobsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminJobsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminJobsState&&(identical(other.jobs, _this.jobs) || other.jobs == _this.jobs));
}


@override
int get hashCode {
  final _this = this as AdminJobsState;
  return Object.hash(runtimeType,_this.jobs);
}

@override
String toString() {
  final _this = this as AdminJobsState;
  return 'AdminJobsState(jobs: ${_this.jobs})';
}


}

/// @nodoc
abstract mixin class $AdminJobsStateCopyWith<$Res>  {
  factory $AdminJobsStateCopyWith(AdminJobsState value, $Res Function(AdminJobsState) _then) = _$AdminJobsStateCopyWithImpl;
@useResult
$Res call({
 PagedListState<AdminJob> jobs
});


$PagedListStateCopyWith<AdminJob, $Res> get jobs;

}
/// @nodoc
class _$AdminJobsStateCopyWithImpl<$Res>
    implements $AdminJobsStateCopyWith<$Res> {
  _$AdminJobsStateCopyWithImpl(this._self, this._then);

  final AdminJobsState _self;
  final $Res Function(AdminJobsState) _then;

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jobs = null,}) {
  return _then(AdminJobsState(
jobs: null == jobs ? _self.jobs : jobs // ignore: cast_nullable_to_non_nullable
as PagedListState<AdminJob>,
  ));
}
/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<AdminJob, $Res> get jobs {
  
  return $PagedListStateCopyWith<AdminJob, $Res>(_self.jobs, (value) {
    return _then(_self.copyWith(jobs: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminJobsState].
extension AdminJobsStatePatterns on AdminJobsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminJobsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminJobsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminJobsState value)  $default,){
final _that = this;
switch (_that) {
case _AdminJobsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminJobsState value)?  $default,){
final _that = this;
switch (_that) {
case _AdminJobsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PagedListState<AdminJob> jobs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminJobsState() when $default != null:
return $default(_that.jobs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PagedListState<AdminJob> jobs)  $default,) {final _that = this;
switch (_that) {
case _AdminJobsState():
return $default(_that.jobs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PagedListState<AdminJob> jobs)?  $default,) {final _that = this;
switch (_that) {
case _AdminJobsState() when $default != null:
return $default(_that.jobs);case _:
  return null;

}
}

}

/// @nodoc


class _AdminJobsState extends AdminJobsState {
  const _AdminJobsState({required this.jobs}): super._();
  

@override final  PagedListState<AdminJob> jobs;

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminJobsStateCopyWith<_AdminJobsState> get copyWith => __$AdminJobsStateCopyWithImpl<_AdminJobsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminJobsState&&(identical(other.jobs, jobs) || other.jobs == jobs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,jobs);
}

@override
String toString() {
    return 'AdminJobsState(jobs: $jobs)';
}


}

/// @nodoc
abstract mixin class _$AdminJobsStateCopyWith<$Res> implements $AdminJobsStateCopyWith<$Res> {
  factory _$AdminJobsStateCopyWith(_AdminJobsState value, $Res Function(_AdminJobsState) _then) = __$AdminJobsStateCopyWithImpl;
@override @useResult
$Res call({
 PagedListState<AdminJob> jobs
});


@override $PagedListStateCopyWith<AdminJob, $Res> get jobs;

}
/// @nodoc
class __$AdminJobsStateCopyWithImpl<$Res>
    implements _$AdminJobsStateCopyWith<$Res> {
  __$AdminJobsStateCopyWithImpl(this._self, this._then);

  final _AdminJobsState _self;
  final $Res Function(_AdminJobsState) _then;

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jobs = null,}) {
  return _then(_AdminJobsState(
jobs: null == jobs ? _self.jobs : jobs // ignore: cast_nullable_to_non_nullable
as PagedListState<AdminJob>,
  ));
}

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<AdminJob, $Res> get jobs {
  
  return $PagedListStateCopyWith<AdminJob, $Res>(_self.jobs, (value) {
    return _then(_self.copyWith(jobs: value));
  });
}
}

// dart format on
