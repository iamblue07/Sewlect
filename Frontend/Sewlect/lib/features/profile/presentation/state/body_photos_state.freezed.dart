// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'body_photos_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BodyPhotosState {

 Map<PhotoType, Uri> get urls; PhotoType? get replacing;
/// Create a copy of BodyPhotosState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BodyPhotosStateCopyWith<BodyPhotosState> get copyWith => _$BodyPhotosStateCopyWithImpl<BodyPhotosState>(this as BodyPhotosState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BodyPhotosState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BodyPhotosState&&const DeepCollectionEquality().equals(other.urls, _this.urls)&&(identical(other.replacing, _this.replacing) || other.replacing == _this.replacing));
}


@override
int get hashCode {
  final _this = this as BodyPhotosState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.urls),_this.replacing);
}

@override
String toString() {
  final _this = this as BodyPhotosState;
  return 'BodyPhotosState(urls: ${_this.urls}, replacing: ${_this.replacing})';
}


}

/// @nodoc
abstract mixin class $BodyPhotosStateCopyWith<$Res>  {
  factory $BodyPhotosStateCopyWith(BodyPhotosState value, $Res Function(BodyPhotosState) _then) = _$BodyPhotosStateCopyWithImpl;
@useResult
$Res call({
 Map<PhotoType, Uri> urls, PhotoType? replacing
});




}
/// @nodoc
class _$BodyPhotosStateCopyWithImpl<$Res>
    implements $BodyPhotosStateCopyWith<$Res> {
  _$BodyPhotosStateCopyWithImpl(this._self, this._then);

  final BodyPhotosState _self;
  final $Res Function(BodyPhotosState) _then;

/// Create a copy of BodyPhotosState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? urls = null,Object? replacing = freezed,}) {
  return _then(BodyPhotosState(
urls: null == urls ? _self.urls : urls // ignore: cast_nullable_to_non_nullable
as Map<PhotoType, Uri>,replacing: freezed == replacing ? _self.replacing : replacing // ignore: cast_nullable_to_non_nullable
as PhotoType?,
  ));
}

}


/// Adds pattern-matching-related methods to [BodyPhotosState].
extension BodyPhotosStatePatterns on BodyPhotosState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BodyPhotosState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BodyPhotosState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BodyPhotosState value)  $default,){
final _that = this;
switch (_that) {
case _BodyPhotosState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BodyPhotosState value)?  $default,){
final _that = this;
switch (_that) {
case _BodyPhotosState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Map<PhotoType, Uri> urls,  PhotoType? replacing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BodyPhotosState() when $default != null:
return $default(_that.urls,_that.replacing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Map<PhotoType, Uri> urls,  PhotoType? replacing)  $default,) {final _that = this;
switch (_that) {
case _BodyPhotosState():
return $default(_that.urls,_that.replacing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Map<PhotoType, Uri> urls,  PhotoType? replacing)?  $default,) {final _that = this;
switch (_that) {
case _BodyPhotosState() when $default != null:
return $default(_that.urls,_that.replacing);case _:
  return null;

}
}

}

/// @nodoc


class _BodyPhotosState extends BodyPhotosState {
  const _BodyPhotosState({ Map<PhotoType, Uri> urls = const <PhotoType, Uri>{}, this.replacing}): _urls = urls,super._();
  

 final  Map<PhotoType, Uri> _urls;
@override@JsonKey() Map<PhotoType, Uri> get urls {
  if (_urls is EqualUnmodifiableMapView) return _urls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_urls);
}

@override final  PhotoType? replacing;

/// Create a copy of BodyPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BodyPhotosStateCopyWith<_BodyPhotosState> get copyWith => __$BodyPhotosStateCopyWithImpl<_BodyPhotosState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BodyPhotosState&&const DeepCollectionEquality().equals(other.urls, _urls)&&(identical(other.replacing, replacing) || other.replacing == replacing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_urls),replacing);
}

@override
String toString() {
    return 'BodyPhotosState(urls: $urls, replacing: $replacing)';
}


}

/// @nodoc
abstract mixin class _$BodyPhotosStateCopyWith<$Res> implements $BodyPhotosStateCopyWith<$Res> {
  factory _$BodyPhotosStateCopyWith(_BodyPhotosState value, $Res Function(_BodyPhotosState) _then) = __$BodyPhotosStateCopyWithImpl;
@override @useResult
$Res call({
 Map<PhotoType, Uri> urls, PhotoType? replacing
});




}
/// @nodoc
class __$BodyPhotosStateCopyWithImpl<$Res>
    implements _$BodyPhotosStateCopyWith<$Res> {
  __$BodyPhotosStateCopyWithImpl(this._self, this._then);

  final _BodyPhotosState _self;
  final $Res Function(_BodyPhotosState) _then;

/// Create a copy of BodyPhotosState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? urls = null,Object? replacing = freezed,}) {
  return _then(_BodyPhotosState(
urls: null == urls ? _self._urls : urls // ignore: cast_nullable_to_non_nullable
as Map<PhotoType, Uri>,replacing: freezed == replacing ? _self.replacing : replacing // ignore: cast_nullable_to_non_nullable
as PhotoType?,
  ));
}


}

// dart format on
