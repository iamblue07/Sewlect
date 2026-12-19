// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'season_update.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SeasonUpdate {

 UserProfile get profile;/// Whether the person's unseen feed was thrown away. False when the reset
/// budget was spent: the setting is saved and the feed stays as it is.
 bool get feedCleared;
/// Create a copy of SeasonUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SeasonUpdateCopyWith<SeasonUpdate> get copyWith => _$SeasonUpdateCopyWithImpl<SeasonUpdate>(this as SeasonUpdate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SeasonUpdate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SeasonUpdate&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&(identical(other.feedCleared, _this.feedCleared) || other.feedCleared == _this.feedCleared));
}


@override
int get hashCode {
  final _this = this as SeasonUpdate;
  return Object.hash(runtimeType,_this.profile,_this.feedCleared);
}

@override
String toString() {
  final _this = this as SeasonUpdate;
  return 'SeasonUpdate(profile: ${_this.profile}, feedCleared: ${_this.feedCleared})';
}


}

/// @nodoc
abstract mixin class $SeasonUpdateCopyWith<$Res>  {
  factory $SeasonUpdateCopyWith(SeasonUpdate value, $Res Function(SeasonUpdate) _then) = _$SeasonUpdateCopyWithImpl;
@useResult
$Res call({
 UserProfile profile, bool feedCleared
});


$UserProfileCopyWith<$Res> get profile;

}
/// @nodoc
class _$SeasonUpdateCopyWithImpl<$Res>
    implements $SeasonUpdateCopyWith<$Res> {
  _$SeasonUpdateCopyWithImpl(this._self, this._then);

  final SeasonUpdate _self;
  final $Res Function(SeasonUpdate) _then;

/// Create a copy of SeasonUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profile = null,Object? feedCleared = null,}) {
  return _then(SeasonUpdate(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserProfile,feedCleared: null == feedCleared ? _self.feedCleared : feedCleared // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SeasonUpdate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get profile {
  
  return $UserProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [SeasonUpdate].
extension SeasonUpdatePatterns on SeasonUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SeasonUpdate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SeasonUpdate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SeasonUpdate value)  $default,){
final _that = this;
switch (_that) {
case _SeasonUpdate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SeasonUpdate value)?  $default,){
final _that = this;
switch (_that) {
case _SeasonUpdate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( UserProfile profile,  bool feedCleared)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SeasonUpdate() when $default != null:
return $default(_that.profile,_that.feedCleared);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( UserProfile profile,  bool feedCleared)  $default,) {final _that = this;
switch (_that) {
case _SeasonUpdate():
return $default(_that.profile,_that.feedCleared);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( UserProfile profile,  bool feedCleared)?  $default,) {final _that = this;
switch (_that) {
case _SeasonUpdate() when $default != null:
return $default(_that.profile,_that.feedCleared);case _:
  return null;

}
}

}

/// @nodoc


class _SeasonUpdate implements SeasonUpdate {
  const _SeasonUpdate({required this.profile, required this.feedCleared});
  

@override final  UserProfile profile;
/// Whether the person's unseen feed was thrown away. False when the reset
/// budget was spent: the setting is saved and the feed stays as it is.
@override final  bool feedCleared;

/// Create a copy of SeasonUpdate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SeasonUpdateCopyWith<_SeasonUpdate> get copyWith => __$SeasonUpdateCopyWithImpl<_SeasonUpdate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SeasonUpdate&&(identical(other.profile, profile) || other.profile == profile)&&(identical(other.feedCleared, feedCleared) || other.feedCleared == feedCleared));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profile,feedCleared);
}

@override
String toString() {
    return 'SeasonUpdate(profile: $profile, feedCleared: $feedCleared)';
}


}

/// @nodoc
abstract mixin class _$SeasonUpdateCopyWith<$Res> implements $SeasonUpdateCopyWith<$Res> {
  factory _$SeasonUpdateCopyWith(_SeasonUpdate value, $Res Function(_SeasonUpdate) _then) = __$SeasonUpdateCopyWithImpl;
@override @useResult
$Res call({
 UserProfile profile, bool feedCleared
});


@override $UserProfileCopyWith<$Res> get profile;

}
/// @nodoc
class __$SeasonUpdateCopyWithImpl<$Res>
    implements _$SeasonUpdateCopyWith<$Res> {
  __$SeasonUpdateCopyWithImpl(this._self, this._then);

  final _SeasonUpdate _self;
  final $Res Function(_SeasonUpdate) _then;

/// Create a copy of SeasonUpdate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profile = null,Object? feedCleared = null,}) {
  return _then(_SeasonUpdate(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as UserProfile,feedCleared: null == feedCleared ? _self.feedCleared : feedCleared // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SeasonUpdate
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$UserProfileCopyWith<$Res> get profile {
  
  return $UserProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
