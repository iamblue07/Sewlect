// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wear_facts_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WearFactsState {

 WearProfile get profile;/// The facts picked but not saved yet, each with the value picked.
 Map<WearAttribute, String> get pending; bool get saving;/// The server's reason for refusing the last save, shown in the sheet.
 ValidationFailure? get refused;
/// Create a copy of WearFactsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WearFactsStateCopyWith<WearFactsState> get copyWith => _$WearFactsStateCopyWithImpl<WearFactsState>(this as WearFactsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WearFactsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WearFactsState&&(identical(other.profile, _this.profile) || other.profile == _this.profile)&&const DeepCollectionEquality().equals(other.pending, _this.pending)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&const DeepCollectionEquality().equals(other.refused, _this.refused));
}


@override
int get hashCode {
  final _this = this as WearFactsState;
  return Object.hash(runtimeType,_this.profile,const DeepCollectionEquality().hash(_this.pending),_this.saving,const DeepCollectionEquality().hash(_this.refused));
}

@override
String toString() {
  final _this = this as WearFactsState;
  return 'WearFactsState(profile: ${_this.profile}, pending: ${_this.pending}, saving: ${_this.saving}, refused: ${_this.refused})';
}


}

/// @nodoc
abstract mixin class $WearFactsStateCopyWith<$Res>  {
  factory $WearFactsStateCopyWith(WearFactsState value, $Res Function(WearFactsState) _then) = _$WearFactsStateCopyWithImpl;
@useResult
$Res call({
 WearProfile profile, Map<WearAttribute, String> pending, bool saving, ValidationFailure? refused
});


$WearProfileCopyWith<$Res> get profile;

}
/// @nodoc
class _$WearFactsStateCopyWithImpl<$Res>
    implements $WearFactsStateCopyWith<$Res> {
  _$WearFactsStateCopyWithImpl(this._self, this._then);

  final WearFactsState _self;
  final $Res Function(WearFactsState) _then;

/// Create a copy of WearFactsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? profile = null,Object? pending = null,Object? saving = null,Object? refused = freezed,}) {
  return _then(WearFactsState(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as WearProfile,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as Map<WearAttribute, String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,refused: freezed == refused ? _self.refused : refused // ignore: cast_nullable_to_non_nullable
as ValidationFailure?,
  ));
}
/// Create a copy of WearFactsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WearProfileCopyWith<$Res> get profile {
  
  return $WearProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}


/// Adds pattern-matching-related methods to [WearFactsState].
extension WearFactsStatePatterns on WearFactsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WearFactsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WearFactsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WearFactsState value)  $default,){
final _that = this;
switch (_that) {
case _WearFactsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WearFactsState value)?  $default,){
final _that = this;
switch (_that) {
case _WearFactsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( WearProfile profile,  Map<WearAttribute, String> pending,  bool saving,  ValidationFailure? refused)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WearFactsState() when $default != null:
return $default(_that.profile,_that.pending,_that.saving,_that.refused);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( WearProfile profile,  Map<WearAttribute, String> pending,  bool saving,  ValidationFailure? refused)  $default,) {final _that = this;
switch (_that) {
case _WearFactsState():
return $default(_that.profile,_that.pending,_that.saving,_that.refused);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( WearProfile profile,  Map<WearAttribute, String> pending,  bool saving,  ValidationFailure? refused)?  $default,) {final _that = this;
switch (_that) {
case _WearFactsState() when $default != null:
return $default(_that.profile,_that.pending,_that.saving,_that.refused);case _:
  return null;

}
}

}

/// @nodoc


class _WearFactsState extends WearFactsState {
  const _WearFactsState({required this.profile,  Map<WearAttribute, String> pending = const <WearAttribute, String>{}, this.saving = false, this.refused}): _pending = pending,super._();
  

@override final  WearProfile profile;
/// The facts picked but not saved yet, each with the value picked.
 final  Map<WearAttribute, String> _pending;
/// The facts picked but not saved yet, each with the value picked.
@override@JsonKey() Map<WearAttribute, String> get pending {
  if (_pending is EqualUnmodifiableMapView) return _pending;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_pending);
}

@override@JsonKey() final  bool saving;
/// The server's reason for refusing the last save, shown in the sheet.
@override final  ValidationFailure? refused;

/// Create a copy of WearFactsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WearFactsStateCopyWith<_WearFactsState> get copyWith => __$WearFactsStateCopyWithImpl<_WearFactsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WearFactsState&&(identical(other.profile, profile) || other.profile == profile)&&const DeepCollectionEquality().equals(other.pending, _pending)&&(identical(other.saving, saving) || other.saving == saving)&&const DeepCollectionEquality().equals(other.refused, refused));
}


@override
int get hashCode {
    return Object.hash(runtimeType,profile,const DeepCollectionEquality().hash(_pending),saving,const DeepCollectionEquality().hash(refused));
}

@override
String toString() {
    return 'WearFactsState(profile: $profile, pending: $pending, saving: $saving, refused: $refused)';
}


}

/// @nodoc
abstract mixin class _$WearFactsStateCopyWith<$Res> implements $WearFactsStateCopyWith<$Res> {
  factory _$WearFactsStateCopyWith(_WearFactsState value, $Res Function(_WearFactsState) _then) = __$WearFactsStateCopyWithImpl;
@override @useResult
$Res call({
 WearProfile profile, Map<WearAttribute, String> pending, bool saving, ValidationFailure? refused
});


@override $WearProfileCopyWith<$Res> get profile;

}
/// @nodoc
class __$WearFactsStateCopyWithImpl<$Res>
    implements _$WearFactsStateCopyWith<$Res> {
  __$WearFactsStateCopyWithImpl(this._self, this._then);

  final _WearFactsState _self;
  final $Res Function(_WearFactsState) _then;

/// Create a copy of WearFactsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? profile = null,Object? pending = null,Object? saving = null,Object? refused = freezed,}) {
  return _then(_WearFactsState(
profile: null == profile ? _self.profile : profile // ignore: cast_nullable_to_non_nullable
as WearProfile,pending: null == pending ? _self._pending : pending // ignore: cast_nullable_to_non_nullable
as Map<WearAttribute, String>,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,refused: freezed == refused ? _self.refused : refused // ignore: cast_nullable_to_non_nullable
as ValidationFailure?,
  ));
}

/// Create a copy of WearFactsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$WearProfileCopyWith<$Res> get profile {
  
  return $WearProfileCopyWith<$Res>(_self.profile, (value) {
    return _then(_self.copyWith(profile: value));
  });
}
}

// dart format on
