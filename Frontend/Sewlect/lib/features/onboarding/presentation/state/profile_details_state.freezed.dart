// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'profile_details_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ProfileDetailsState {

 String get name; String get birthDate; String get height; String get weight; String get footLength; bool get submitted; AppFailure? get failure;
/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProfileDetailsStateCopyWith<ProfileDetailsState> get copyWith => _$ProfileDetailsStateCopyWithImpl<ProfileDetailsState>(this as ProfileDetailsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProfileDetailsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProfileDetailsState&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.birthDate, _this.birthDate) || other.birthDate == _this.birthDate)&&(identical(other.height, _this.height) || other.height == _this.height)&&(identical(other.weight, _this.weight) || other.weight == _this.weight)&&(identical(other.footLength, _this.footLength) || other.footLength == _this.footLength)&&(identical(other.submitted, _this.submitted) || other.submitted == _this.submitted)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as ProfileDetailsState;
  return Object.hash(runtimeType,_this.name,_this.birthDate,_this.height,_this.weight,_this.footLength,_this.submitted,_this.failure);
}

@override
String toString() {
  final _this = this as ProfileDetailsState;
  return 'ProfileDetailsState(name: ${_this.name}, birthDate: ${_this.birthDate}, height: ${_this.height}, weight: ${_this.weight}, footLength: ${_this.footLength}, submitted: ${_this.submitted}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $ProfileDetailsStateCopyWith<$Res>  {
  factory $ProfileDetailsStateCopyWith(ProfileDetailsState value, $Res Function(ProfileDetailsState) _then) = _$ProfileDetailsStateCopyWithImpl;
@useResult
$Res call({
 String name, String birthDate, String height, String weight, String footLength, bool submitted, AppFailure? failure
});


$AppFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class _$ProfileDetailsStateCopyWithImpl<$Res>
    implements $ProfileDetailsStateCopyWith<$Res> {
  _$ProfileDetailsStateCopyWithImpl(this._self, this._then);

  final ProfileDetailsState _self;
  final $Res Function(ProfileDetailsState) _then;

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? birthDate = null,Object? height = null,Object? weight = null,Object? footLength = null,Object? submitted = null,Object? failure = freezed,}) {
  return _then(ProfileDetailsState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,footLength: null == footLength ? _self.footLength : footLength // ignore: cast_nullable_to_non_nullable
as String,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of ProfileDetailsState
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


/// Adds pattern-matching-related methods to [ProfileDetailsState].
extension ProfileDetailsStatePatterns on ProfileDetailsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProfileDetailsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProfileDetailsState value)  $default,){
final _that = this;
switch (_that) {
case _ProfileDetailsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProfileDetailsState value)?  $default,){
final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String birthDate,  String height,  String weight,  String footLength,  bool submitted,  AppFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
return $default(_that.name,_that.birthDate,_that.height,_that.weight,_that.footLength,_that.submitted,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String birthDate,  String height,  String weight,  String footLength,  bool submitted,  AppFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _ProfileDetailsState():
return $default(_that.name,_that.birthDate,_that.height,_that.weight,_that.footLength,_that.submitted,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String birthDate,  String height,  String weight,  String footLength,  bool submitted,  AppFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _ProfileDetailsState() when $default != null:
return $default(_that.name,_that.birthDate,_that.height,_that.weight,_that.footLength,_that.submitted,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _ProfileDetailsState extends ProfileDetailsState {
  const _ProfileDetailsState({this.name = '', this.birthDate = '', this.height = '', this.weight = '', this.footLength = '', this.submitted = false, this.failure}): super._();
  

@override@JsonKey() final  String name;
@override@JsonKey() final  String birthDate;
@override@JsonKey() final  String height;
@override@JsonKey() final  String weight;
@override@JsonKey() final  String footLength;
@override@JsonKey() final  bool submitted;
@override final  AppFailure? failure;

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProfileDetailsStateCopyWith<_ProfileDetailsState> get copyWith => __$ProfileDetailsStateCopyWithImpl<_ProfileDetailsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProfileDetailsState&&(identical(other.name, name) || other.name == name)&&(identical(other.birthDate, birthDate) || other.birthDate == birthDate)&&(identical(other.height, height) || other.height == height)&&(identical(other.weight, weight) || other.weight == weight)&&(identical(other.footLength, footLength) || other.footLength == footLength)&&(identical(other.submitted, submitted) || other.submitted == submitted)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,birthDate,height,weight,footLength,submitted,failure);
}

@override
String toString() {
    return 'ProfileDetailsState(name: $name, birthDate: $birthDate, height: $height, weight: $weight, footLength: $footLength, submitted: $submitted, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$ProfileDetailsStateCopyWith<$Res> implements $ProfileDetailsStateCopyWith<$Res> {
  factory _$ProfileDetailsStateCopyWith(_ProfileDetailsState value, $Res Function(_ProfileDetailsState) _then) = __$ProfileDetailsStateCopyWithImpl;
@override @useResult
$Res call({
 String name, String birthDate, String height, String weight, String footLength, bool submitted, AppFailure? failure
});


@override $AppFailureCopyWith<$Res>? get failure;

}
/// @nodoc
class __$ProfileDetailsStateCopyWithImpl<$Res>
    implements _$ProfileDetailsStateCopyWith<$Res> {
  __$ProfileDetailsStateCopyWithImpl(this._self, this._then);

  final _ProfileDetailsState _self;
  final $Res Function(_ProfileDetailsState) _then;

/// Create a copy of ProfileDetailsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? birthDate = null,Object? height = null,Object? weight = null,Object? footLength = null,Object? submitted = null,Object? failure = freezed,}) {
  return _then(_ProfileDetailsState(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,birthDate: null == birthDate ? _self.birthDate : birthDate // ignore: cast_nullable_to_non_nullable
as String,height: null == height ? _self.height : height // ignore: cast_nullable_to_non_nullable
as String,weight: null == weight ? _self.weight : weight // ignore: cast_nullable_to_non_nullable
as String,footLength: null == footLength ? _self.footLength : footLength // ignore: cast_nullable_to_non_nullable
as String,submitted: null == submitted ? _self.submitted : submitted // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of ProfileDetailsState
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
