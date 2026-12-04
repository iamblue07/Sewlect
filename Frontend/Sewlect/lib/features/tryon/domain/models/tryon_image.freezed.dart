// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_image.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonImage {

 Uint8List get bytes; String get mimeType;
/// Create a copy of TryonImage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonImageCopyWith<TryonImage> get copyWith => _$TryonImageCopyWithImpl<TryonImage>(this as TryonImage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonImage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonImage&&const DeepCollectionEquality().equals(other.bytes, _this.bytes)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType));
}


@override
int get hashCode {
  final _this = this as TryonImage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.bytes),_this.mimeType);
}

@override
String toString() {
  final _this = this as TryonImage;
  return 'TryonImage(bytes: ${_this.bytes}, mimeType: ${_this.mimeType})';
}


}

/// @nodoc
abstract mixin class $TryonImageCopyWith<$Res>  {
  factory $TryonImageCopyWith(TryonImage value, $Res Function(TryonImage) _then) = _$TryonImageCopyWithImpl;
@useResult
$Res call({
 Uint8List bytes, String mimeType
});




}
/// @nodoc
class _$TryonImageCopyWithImpl<$Res>
    implements $TryonImageCopyWith<$Res> {
  _$TryonImageCopyWithImpl(this._self, this._then);

  final TryonImage _self;
  final $Res Function(TryonImage) _then;

/// Create a copy of TryonImage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? bytes = null,Object? mimeType = null,}) {
  return _then(TryonImage(
bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TryonImage].
extension TryonImagePatterns on TryonImage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonImage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonImage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonImage value)  $default,){
final _that = this;
switch (_that) {
case _TryonImage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonImage value)?  $default,){
final _that = this;
switch (_that) {
case _TryonImage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uint8List bytes,  String mimeType)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonImage() when $default != null:
return $default(_that.bytes,_that.mimeType);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uint8List bytes,  String mimeType)  $default,) {final _that = this;
switch (_that) {
case _TryonImage():
return $default(_that.bytes,_that.mimeType);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uint8List bytes,  String mimeType)?  $default,) {final _that = this;
switch (_that) {
case _TryonImage() when $default != null:
return $default(_that.bytes,_that.mimeType);case _:
  return null;

}
}

}

/// @nodoc


class _TryonImage implements TryonImage {
  const _TryonImage({required this.bytes, required this.mimeType});
  

@override final  Uint8List bytes;
@override final  String mimeType;

/// Create a copy of TryonImage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonImageCopyWith<_TryonImage> get copyWith => __$TryonImageCopyWithImpl<_TryonImage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonImage&&const DeepCollectionEquality().equals(other.bytes, bytes)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(bytes),mimeType);
}

@override
String toString() {
    return 'TryonImage(bytes: $bytes, mimeType: $mimeType)';
}


}

/// @nodoc
abstract mixin class _$TryonImageCopyWith<$Res> implements $TryonImageCopyWith<$Res> {
  factory _$TryonImageCopyWith(_TryonImage value, $Res Function(_TryonImage) _then) = __$TryonImageCopyWithImpl;
@override @useResult
$Res call({
 Uint8List bytes, String mimeType
});




}
/// @nodoc
class __$TryonImageCopyWithImpl<$Res>
    implements _$TryonImageCopyWith<$Res> {
  __$TryonImageCopyWithImpl(this._self, this._then);

  final _TryonImage _self;
  final $Res Function(_TryonImage) _then;

/// Create a copy of TryonImage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? bytes = null,Object? mimeType = null,}) {
  return _then(_TryonImage(
bytes: null == bytes ? _self.bytes : bytes // ignore: cast_nullable_to_non_nullable
as Uint8List,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
