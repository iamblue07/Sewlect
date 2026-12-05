// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'change_password_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChangePasswordState {

 bool get saving; bool get currentMissing; bool get currentWrong; PasswordIssue? get newIssue; bool get unchanged; bool get mismatch; AppFailure? get failure;
/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChangePasswordStateCopyWith<ChangePasswordState> get copyWith => _$ChangePasswordStateCopyWithImpl<ChangePasswordState>(this as ChangePasswordState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ChangePasswordState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChangePasswordState&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.currentMissing, _this.currentMissing) || other.currentMissing == _this.currentMissing)&&(identical(other.currentWrong, _this.currentWrong) || other.currentWrong == _this.currentWrong)&&(identical(other.newIssue, _this.newIssue) || other.newIssue == _this.newIssue)&&(identical(other.unchanged, _this.unchanged) || other.unchanged == _this.unchanged)&&(identical(other.mismatch, _this.mismatch) || other.mismatch == _this.mismatch)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ChangePasswordState;
  return Object.hash(runtimeType,_this.saving,_this.currentMissing,_this.currentWrong,_this.newIssue,_this.unchanged,_this.mismatch,_this.failure);
}

@override
String toString() {
  final _this = this as ChangePasswordState;
  return 'ChangePasswordState(saving: ${_this.saving}, currentMissing: ${_this.currentMissing}, currentWrong: ${_this.currentWrong}, newIssue: ${_this.newIssue}, unchanged: ${_this.unchanged}, mismatch: ${_this.mismatch}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ChangePasswordStateCopyWith<$Res>  {
  factory $ChangePasswordStateCopyWith(ChangePasswordState value, $Res Function(ChangePasswordState) _then) = _$ChangePasswordStateCopyWithImpl;
@useResult
$Res call({
 bool saving, bool currentMissing, bool currentWrong, PasswordIssue? newIssue, bool unchanged, bool mismatch, AppFailure? failure
});


$AppFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ChangePasswordStateCopyWithImpl<$Res>
    implements $ChangePasswordStateCopyWith<$Res> {
  _$ChangePasswordStateCopyWithImpl(this._self, this._then);

  final ChangePasswordState _self;
  final $Res Function(ChangePasswordState) _then;

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? saving = null,Object? currentMissing = null,Object? currentWrong = null,Object? newIssue = freezed,Object? unchanged = null,Object? mismatch = null,Object? failure = freezed,}) {
  return _then(ChangePasswordState(
saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,currentMissing: null == currentMissing ? _self.currentMissing : currentMissing // ignore: cast_nullable_to_non_nullable
as bool,currentWrong: null == currentWrong ? _self.currentWrong : currentWrong // ignore: cast_nullable_to_non_nullable
as bool,newIssue: freezed == newIssue ? _self.newIssue : newIssue // ignore: cast_nullable_to_non_nullable
as PasswordIssue?,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,mismatch: null == mismatch ? _self.mismatch : mismatch // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}


/// Adds pattern-matching-related methods to [ChangePasswordState].
extension ChangePasswordStatePatterns on ChangePasswordState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChangePasswordState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChangePasswordState value)  $default,){
final _that = this;
switch (_that) {
case _ChangePasswordState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChangePasswordState value)?  $default,){
final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool saving,  bool currentMissing,  bool currentWrong,  PasswordIssue? newIssue,  bool unchanged,  bool mismatch,  AppFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
return $default(_that.saving,_that.currentMissing,_that.currentWrong,_that.newIssue,_that.unchanged,_that.mismatch,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool saving,  bool currentMissing,  bool currentWrong,  PasswordIssue? newIssue,  bool unchanged,  bool mismatch,  AppFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ChangePasswordState():
return $default(_that.saving,_that.currentMissing,_that.currentWrong,_that.newIssue,_that.unchanged,_that.mismatch,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool saving,  bool currentMissing,  bool currentWrong,  PasswordIssue? newIssue,  bool unchanged,  bool mismatch,  AppFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ChangePasswordState() when $default != null:
return $default(_that.saving,_that.currentMissing,_that.currentWrong,_that.newIssue,_that.unchanged,_that.mismatch,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ChangePasswordState implements ChangePasswordState {
  const _ChangePasswordState({this.saving = false, this.currentMissing = false, this.currentWrong = false, this.newIssue, this.unchanged = false, this.mismatch = false, this.failure});
  

@override@JsonKey() final  bool saving;
@override@JsonKey() final  bool currentMissing;
@override@JsonKey() final  bool currentWrong;
@override final  PasswordIssue? newIssue;
@override@JsonKey() final  bool unchanged;
@override@JsonKey() final  bool mismatch;
@override final  AppFailure? failure;

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChangePasswordStateCopyWith<_ChangePasswordState> get copyWith => __$ChangePasswordStateCopyWithImpl<_ChangePasswordState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChangePasswordState&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.currentMissing, currentMissing) || other.currentMissing == currentMissing)&&(identical(other.currentWrong, currentWrong) || other.currentWrong == currentWrong)&&(identical(other.newIssue, newIssue) || other.newIssue == newIssue)&&(identical(other.unchanged, unchanged) || other.unchanged == unchanged)&&(identical(other.mismatch, mismatch) || other.mismatch == mismatch)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,saving,currentMissing,currentWrong,newIssue,unchanged,mismatch,failure);
}

@override
String toString() {
    return 'ChangePasswordState(saving: $saving, currentMissing: $currentMissing, currentWrong: $currentWrong, newIssue: $newIssue, unchanged: $unchanged, mismatch: $mismatch, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ChangePasswordStateCopyWith<$Res> implements $ChangePasswordStateCopyWith<$Res> {
  factory _$ChangePasswordStateCopyWith(_ChangePasswordState value, $Res Function(_ChangePasswordState) _then) = __$ChangePasswordStateCopyWithImpl;
@override @useResult
$Res call({
 bool saving, bool currentMissing, bool currentWrong, PasswordIssue? newIssue, bool unchanged, bool mismatch, AppFailure? failure
});


@override $AppFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ChangePasswordStateCopyWithImpl<$Res>
    implements _$ChangePasswordStateCopyWith<$Res> {
  __$ChangePasswordStateCopyWithImpl(this._self, this._then);

  final _ChangePasswordState _self;
  final $Res Function(_ChangePasswordState) _then;

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? saving = null,Object? currentMissing = null,Object? currentWrong = null,Object? newIssue = freezed,Object? unchanged = null,Object? mismatch = null,Object? failure = freezed,}) {
  return _then(_ChangePasswordState(
saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,currentMissing: null == currentMissing ? _self.currentMissing : currentMissing // ignore: cast_nullable_to_non_nullable
as bool,currentWrong: null == currentWrong ? _self.currentWrong : currentWrong // ignore: cast_nullable_to_non_nullable
as bool,newIssue: freezed == newIssue ? _self.newIssue : newIssue // ignore: cast_nullable_to_non_nullable
as PasswordIssue?,unchanged: null == unchanged ? _self.unchanged : unchanged // ignore: cast_nullable_to_non_nullable
as bool,mismatch: null == mismatch ? _self.mismatch : mismatch // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ChangePasswordState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get failure {
    if (_self.failure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.failure!, (value) {
    return _then(_self.copyWith(failure: value));
  });
}
}

// dart format on
