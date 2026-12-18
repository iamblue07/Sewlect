// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonState {

 TryonPhase get phase; TryonQuota? get quota; bool get submitting; AppFailure? get pollError; bool get resultImageFailed; Uri? get frontPhotoUrl; bool get saving; bool get sharing; bool get premiumRequired;
/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonStateCopyWith<TryonState> get copyWith => _$TryonStateCopyWithImpl<TryonState>(this as TryonState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonState&&(identical(other.phase, _this.phase) || other.phase == _this.phase)&&(identical(other.quota, _this.quota) || other.quota == _this.quota)&&(identical(other.submitting, _this.submitting) || other.submitting == _this.submitting)&&(identical(other.pollError, _this.pollError) || other.pollError == _this.pollError)&&(identical(other.resultImageFailed, _this.resultImageFailed) || other.resultImageFailed == _this.resultImageFailed)&&(identical(other.frontPhotoUrl, _this.frontPhotoUrl) || other.frontPhotoUrl == _this.frontPhotoUrl)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.sharing, _this.sharing) || other.sharing == _this.sharing)&&(identical(other.premiumRequired, _this.premiumRequired) || other.premiumRequired == _this.premiumRequired));
}


@override
int get hashCode {
  final _this = this as TryonState;
  return Object.hash(runtimeType,_this.phase,_this.quota,_this.submitting,_this.pollError,_this.resultImageFailed,_this.frontPhotoUrl,_this.saving,_this.sharing,_this.premiumRequired);
}

@override
String toString() {
  final _this = this as TryonState;
  return 'TryonState(phase: ${_this.phase}, quota: ${_this.quota}, submitting: ${_this.submitting}, pollError: ${_this.pollError}, resultImageFailed: ${_this.resultImageFailed}, frontPhotoUrl: ${_this.frontPhotoUrl}, saving: ${_this.saving}, sharing: ${_this.sharing}, premiumRequired: ${_this.premiumRequired})';
}


}

/// @nodoc
abstract mixin class $TryonStateCopyWith<$Res>  {
  factory $TryonStateCopyWith(TryonState value, $Res Function(TryonState) _then) = _$TryonStateCopyWithImpl;
@useResult
$Res call({
 TryonPhase phase, TryonQuota? quota, bool submitting, AppFailure? pollError, bool resultImageFailed, Uri? frontPhotoUrl, bool saving, bool sharing, bool premiumRequired
});


$TryonPhaseCopyWith<$Res> get phase;$TryonQuotaCopyWith<$Res>? get quota;$AppFailureCopyWith<$Res>? get pollError;

}
/// @nodoc
class _$TryonStateCopyWithImpl<$Res>
    implements $TryonStateCopyWith<$Res> {
  _$TryonStateCopyWithImpl(this._self, this._then);

  final TryonState _self;
  final $Res Function(TryonState) _then;

/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? quota = freezed,Object? submitting = null,Object? pollError = freezed,Object? resultImageFailed = null,Object? frontPhotoUrl = freezed,Object? saving = null,Object? sharing = null,Object? premiumRequired = null,}) {
  return _then(TryonState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as TryonPhase,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryonQuota?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,pollError: freezed == pollError ? _self.pollError : pollError // ignore: cast_nullable_to_non_nullable
as AppFailure?,resultImageFailed: null == resultImageFailed ? _self.resultImageFailed : resultImageFailed // ignore: cast_nullable_to_non_nullable
as bool,frontPhotoUrl: freezed == frontPhotoUrl ? _self.frontPhotoUrl : frontPhotoUrl // ignore: cast_nullable_to_non_nullable
as Uri?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,sharing: null == sharing ? _self.sharing : sharing // ignore: cast_nullable_to_non_nullable
as bool,premiumRequired: null == premiumRequired ? _self.premiumRequired : premiumRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryonPhaseCopyWith<$Res> get phase {
  
  return $TryonPhaseCopyWith<$Res>(_self.phase, (value) {
    return _then(_self.copyWith(phase: value));
  });
}/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryonQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $TryonQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get pollError {
    if (_self.pollError == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.pollError!, (value) {
    return _then(_self.copyWith(pollError: value));
  });
}
}


/// Adds pattern-matching-related methods to [TryonState].
extension TryonStatePatterns on TryonState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonState value)  $default,){
final _that = this;
switch (_that) {
case _TryonState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonState value)?  $default,){
final _that = this;
switch (_that) {
case _TryonState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TryonPhase phase,  TryonQuota? quota,  bool submitting,  AppFailure? pollError,  bool resultImageFailed,  Uri? frontPhotoUrl,  bool saving,  bool sharing,  bool premiumRequired)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonState() when $default != null:
return $default(_that.phase,_that.quota,_that.submitting,_that.pollError,_that.resultImageFailed,_that.frontPhotoUrl,_that.saving,_that.sharing,_that.premiumRequired);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TryonPhase phase,  TryonQuota? quota,  bool submitting,  AppFailure? pollError,  bool resultImageFailed,  Uri? frontPhotoUrl,  bool saving,  bool sharing,  bool premiumRequired)  $default,) {final _that = this;
switch (_that) {
case _TryonState():
return $default(_that.phase,_that.quota,_that.submitting,_that.pollError,_that.resultImageFailed,_that.frontPhotoUrl,_that.saving,_that.sharing,_that.premiumRequired);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TryonPhase phase,  TryonQuota? quota,  bool submitting,  AppFailure? pollError,  bool resultImageFailed,  Uri? frontPhotoUrl,  bool saving,  bool sharing,  bool premiumRequired)?  $default,) {final _that = this;
switch (_that) {
case _TryonState() when $default != null:
return $default(_that.phase,_that.quota,_that.submitting,_that.pollError,_that.resultImageFailed,_that.frontPhotoUrl,_that.saving,_that.sharing,_that.premiumRequired);case _:
  return null;

}
}

}

/// @nodoc


class _TryonState implements TryonState {
  const _TryonState({this.phase = const TryonPhase.checking(), this.quota, this.submitting = false, this.pollError, this.resultImageFailed = false, this.frontPhotoUrl, this.saving = false, this.sharing = false, this.premiumRequired = false});
  

@override@JsonKey() final  TryonPhase phase;
@override final  TryonQuota? quota;
@override@JsonKey() final  bool submitting;
@override final  AppFailure? pollError;
@override@JsonKey() final  bool resultImageFailed;
@override final  Uri? frontPhotoUrl;
@override@JsonKey() final  bool saving;
@override@JsonKey() final  bool sharing;
@override@JsonKey() final  bool premiumRequired;

/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonStateCopyWith<_TryonState> get copyWith => __$TryonStateCopyWithImpl<_TryonState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.quota, quota) || other.quota == quota)&&(identical(other.submitting, submitting) || other.submitting == submitting)&&(identical(other.pollError, pollError) || other.pollError == pollError)&&(identical(other.resultImageFailed, resultImageFailed) || other.resultImageFailed == resultImageFailed)&&(identical(other.frontPhotoUrl, frontPhotoUrl) || other.frontPhotoUrl == frontPhotoUrl)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.sharing, sharing) || other.sharing == sharing)&&(identical(other.premiumRequired, premiumRequired) || other.premiumRequired == premiumRequired));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phase,quota,submitting,pollError,resultImageFailed,frontPhotoUrl,saving,sharing,premiumRequired);
}

@override
String toString() {
    return 'TryonState(phase: $phase, quota: $quota, submitting: $submitting, pollError: $pollError, resultImageFailed: $resultImageFailed, frontPhotoUrl: $frontPhotoUrl, saving: $saving, sharing: $sharing, premiumRequired: $premiumRequired)';
}


}

/// @nodoc
abstract mixin class _$TryonStateCopyWith<$Res> implements $TryonStateCopyWith<$Res> {
  factory _$TryonStateCopyWith(_TryonState value, $Res Function(_TryonState) _then) = __$TryonStateCopyWithImpl;
@override @useResult
$Res call({
 TryonPhase phase, TryonQuota? quota, bool submitting, AppFailure? pollError, bool resultImageFailed, Uri? frontPhotoUrl, bool saving, bool sharing, bool premiumRequired
});


@override $TryonPhaseCopyWith<$Res> get phase;@override $TryonQuotaCopyWith<$Res>? get quota;@override $AppFailureCopyWith<$Res>? get pollError;

}
/// @nodoc
class __$TryonStateCopyWithImpl<$Res>
    implements _$TryonStateCopyWith<$Res> {
  __$TryonStateCopyWithImpl(this._self, this._then);

  final _TryonState _self;
  final $Res Function(_TryonState) _then;

/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? quota = freezed,Object? submitting = null,Object? pollError = freezed,Object? resultImageFailed = null,Object? frontPhotoUrl = freezed,Object? saving = null,Object? sharing = null,Object? premiumRequired = null,}) {
  return _then(_TryonState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as TryonPhase,quota: freezed == quota ? _self.quota : quota // ignore: cast_nullable_to_non_nullable
as TryonQuota?,submitting: null == submitting ? _self.submitting : submitting // ignore: cast_nullable_to_non_nullable
as bool,pollError: freezed == pollError ? _self.pollError : pollError // ignore: cast_nullable_to_non_nullable
as AppFailure?,resultImageFailed: null == resultImageFailed ? _self.resultImageFailed : resultImageFailed // ignore: cast_nullable_to_non_nullable
as bool,frontPhotoUrl: freezed == frontPhotoUrl ? _self.frontPhotoUrl : frontPhotoUrl // ignore: cast_nullable_to_non_nullable
as Uri?,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,sharing: null == sharing ? _self.sharing : sharing // ignore: cast_nullable_to_non_nullable
as bool,premiumRequired: null == premiumRequired ? _self.premiumRequired : premiumRequired // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryonPhaseCopyWith<$Res> get phase {
  
  return $TryonPhaseCopyWith<$Res>(_self.phase, (value) {
    return _then(_self.copyWith(phase: value));
  });
}/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryonQuotaCopyWith<$Res>? get quota {
    if (_self.quota == null) {
    return null;
  }

  return $TryonQuotaCopyWith<$Res>(_self.quota!, (value) {
    return _then(_self.copyWith(quota: value));
  });
}/// Create a copy of TryonState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get pollError {
    if (_self.pollError == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.pollError!, (value) {
    return _then(_self.copyWith(pollError: value));
  });
}
}

// dart format on
