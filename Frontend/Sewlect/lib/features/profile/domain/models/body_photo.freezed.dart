// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'body_photo.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BodyPhoto {

 PhotoType get type; Uri get downloadUrl;
/// Create a copy of BodyPhoto
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BodyPhotoCopyWith<BodyPhoto> get copyWith => _$BodyPhotoCopyWithImpl<BodyPhoto>(this as BodyPhoto, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BodyPhoto;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BodyPhoto&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.downloadUrl, _this.downloadUrl) || other.downloadUrl == _this.downloadUrl));
}


@override
int get hashCode {
  final _this = this as BodyPhoto;
  return Object.hash(runtimeType,_this.type,_this.downloadUrl);
}

@override
String toString() {
  final _this = this as BodyPhoto;
  return 'BodyPhoto(type: ${_this.type}, downloadUrl: ${_this.downloadUrl})';
}


}

/// @nodoc
abstract mixin class $BodyPhotoCopyWith<$Res>  {
  factory $BodyPhotoCopyWith(BodyPhoto value, $Res Function(BodyPhoto) _then) = _$BodyPhotoCopyWithImpl;
@useResult
$Res call({
 PhotoType type, Uri downloadUrl
});




}
/// @nodoc
class _$BodyPhotoCopyWithImpl<$Res>
    implements $BodyPhotoCopyWith<$Res> {
  _$BodyPhotoCopyWithImpl(this._self, this._then);

  final BodyPhoto _self;
  final $Res Function(BodyPhoto) _then;

/// Create a copy of BodyPhoto
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? downloadUrl = null,}) {
  return _then(BodyPhoto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PhotoType,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}

}


/// Adds pattern-matching-related methods to [BodyPhoto].
extension BodyPhotoPatterns on BodyPhoto {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BodyPhoto value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BodyPhoto() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BodyPhoto value)  $default,){
final _that = this;
switch (_that) {
case _BodyPhoto():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BodyPhoto value)?  $default,){
final _that = this;
switch (_that) {
case _BodyPhoto() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PhotoType type,  Uri downloadUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BodyPhoto() when $default != null:
return $default(_that.type,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PhotoType type,  Uri downloadUrl)  $default,) {final _that = this;
switch (_that) {
case _BodyPhoto():
return $default(_that.type,_that.downloadUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PhotoType type,  Uri downloadUrl)?  $default,) {final _that = this;
switch (_that) {
case _BodyPhoto() when $default != null:
return $default(_that.type,_that.downloadUrl);case _:
  return null;

}
}

}

/// @nodoc


class _BodyPhoto implements BodyPhoto {
  const _BodyPhoto({required this.type, required this.downloadUrl});
  

@override final  PhotoType type;
@override final  Uri downloadUrl;

/// Create a copy of BodyPhoto
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BodyPhotoCopyWith<_BodyPhoto> get copyWith => __$BodyPhotoCopyWithImpl<_BodyPhoto>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BodyPhoto&&(identical(other.type, type) || other.type == type)&&(identical(other.downloadUrl, downloadUrl) || other.downloadUrl == downloadUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,type,downloadUrl);
}

@override
String toString() {
    return 'BodyPhoto(type: $type, downloadUrl: $downloadUrl)';
}


}

/// @nodoc
abstract mixin class _$BodyPhotoCopyWith<$Res> implements $BodyPhotoCopyWith<$Res> {
  factory _$BodyPhotoCopyWith(_BodyPhoto value, $Res Function(_BodyPhoto) _then) = __$BodyPhotoCopyWithImpl;
@override @useResult
$Res call({
 PhotoType type, Uri downloadUrl
});




}
/// @nodoc
class __$BodyPhotoCopyWithImpl<$Res>
    implements _$BodyPhotoCopyWith<$Res> {
  __$BodyPhotoCopyWithImpl(this._self, this._then);

  final _BodyPhoto _self;
  final $Res Function(_BodyPhoto) _then;

/// Create a copy of BodyPhoto
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? downloadUrl = null,}) {
  return _then(_BodyPhoto(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PhotoType,downloadUrl: null == downloadUrl ? _self.downloadUrl : downloadUrl // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}


}

// dart format on
