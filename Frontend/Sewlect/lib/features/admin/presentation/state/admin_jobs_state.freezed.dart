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

 List<AdminJob> get jobs; int get page; bool get hasMore; bool get loadingMore; AppFailure? get loadMoreFailure;
/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminJobsStateCopyWith<AdminJobsState> get copyWith => _$AdminJobsStateCopyWithImpl<AdminJobsState>(this as AdminJobsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminJobsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminJobsState&&const DeepCollectionEquality().equals(other.jobs, _this.jobs)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure));
}


@override
int get hashCode {
  final _this = this as AdminJobsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.jobs),_this.page,_this.hasMore,_this.loadingMore,_this.loadMoreFailure);
}

@override
String toString() {
  final _this = this as AdminJobsState;
  return 'AdminJobsState(jobs: ${_this.jobs}, page: ${_this.page}, hasMore: ${_this.hasMore}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure})';
}


}

/// @nodoc
abstract mixin class $AdminJobsStateCopyWith<$Res>  {
  factory $AdminJobsStateCopyWith(AdminJobsState value, $Res Function(AdminJobsState) _then) = _$AdminJobsStateCopyWithImpl;
@useResult
$Res call({
 List<AdminJob> jobs, int page, bool hasMore, bool loadingMore, AppFailure? loadMoreFailure
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$AdminJobsStateCopyWithImpl<$Res>
    implements $AdminJobsStateCopyWith<$Res> {
  _$AdminJobsStateCopyWithImpl(this._self, this._then);

  final AdminJobsState _self;
  final $Res Function(AdminJobsState) _then;

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? jobs = null,Object? page = null,Object? hasMore = null,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(AdminJobsState(
jobs: null == jobs ? _self.jobs : jobs // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get loadMoreFailure {
    if (_self.loadMoreFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.loadMoreFailure!, (value) {
    return _then(_self.copyWith(loadMoreFailure: value));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AdminJob> jobs,  int page,  bool hasMore,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminJobsState() when $default != null:
return $default(_that.jobs,_that.page,_that.hasMore,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AdminJob> jobs,  int page,  bool hasMore,  bool loadingMore,  AppFailure? loadMoreFailure)  $default,) {final _that = this;
switch (_that) {
case _AdminJobsState():
return $default(_that.jobs,_that.page,_that.hasMore,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AdminJob> jobs,  int page,  bool hasMore,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,) {final _that = this;
switch (_that) {
case _AdminJobsState() when $default != null:
return $default(_that.jobs,_that.page,_that.hasMore,_that.loadingMore,_that.loadMoreFailure);case _:
  return null;

}
}

}

/// @nodoc


class _AdminJobsState extends AdminJobsState {
  const _AdminJobsState({required  List<AdminJob> jobs, required this.page, required this.hasMore, this.loadingMore = false, this.loadMoreFailure}): _jobs = jobs,super._();
  

 final  List<AdminJob> _jobs;
@override List<AdminJob> get jobs {
  if (_jobs is EqualUnmodifiableListView) return _jobs;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_jobs);
}

@override final  int page;
@override final  bool hasMore;
@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminJobsStateCopyWith<_AdminJobsState> get copyWith => __$AdminJobsStateCopyWithImpl<_AdminJobsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminJobsState&&const DeepCollectionEquality().equals(other.jobs, _jobs)&&(identical(other.page, page) || other.page == page)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_jobs),page,hasMore,loadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'AdminJobsState(jobs: $jobs, page: $page, hasMore: $hasMore, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class _$AdminJobsStateCopyWith<$Res> implements $AdminJobsStateCopyWith<$Res> {
  factory _$AdminJobsStateCopyWith(_AdminJobsState value, $Res Function(_AdminJobsState) _then) = __$AdminJobsStateCopyWithImpl;
@override @useResult
$Res call({
 List<AdminJob> jobs, int page, bool hasMore, bool loadingMore, AppFailure? loadMoreFailure
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$AdminJobsStateCopyWithImpl<$Res>
    implements _$AdminJobsStateCopyWith<$Res> {
  __$AdminJobsStateCopyWithImpl(this._self, this._then);

  final _AdminJobsState _self;
  final $Res Function(_AdminJobsState) _then;

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? jobs = null,Object? page = null,Object? hasMore = null,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(_AdminJobsState(
jobs: null == jobs ? _self._jobs : jobs // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of AdminJobsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get loadMoreFailure {
    if (_self.loadMoreFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.loadMoreFailure!, (value) {
    return _then(_self.copyWith(loadMoreFailure: value));
  });
}
}

// dart format on
