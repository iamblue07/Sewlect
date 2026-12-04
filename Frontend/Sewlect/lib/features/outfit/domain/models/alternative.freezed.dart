// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'alternative.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Alternative {

 String get productId; double get basePrice; String? get productName; Uri? get imageUrl;
/// Create a copy of Alternative
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AlternativeCopyWith<Alternative> get copyWith => _$AlternativeCopyWithImpl<Alternative>(this as Alternative, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Alternative;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Alternative&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.basePrice, _this.basePrice) || other.basePrice == _this.basePrice)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}


@override
int get hashCode {
  final _this = this as Alternative;
  return Object.hash(runtimeType,_this.productId,_this.basePrice,_this.productName,_this.imageUrl);
}

@override
String toString() {
  final _this = this as Alternative;
  return 'Alternative(productId: ${_this.productId}, basePrice: ${_this.basePrice}, productName: ${_this.productName}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $AlternativeCopyWith<$Res>  {
  factory $AlternativeCopyWith(Alternative value, $Res Function(Alternative) _then) = _$AlternativeCopyWithImpl;
@useResult
$Res call({
 String productId, double basePrice, String? productName, Uri? imageUrl
});




}
/// @nodoc
class _$AlternativeCopyWithImpl<$Res>
    implements $AlternativeCopyWith<$Res> {
  _$AlternativeCopyWithImpl(this._self, this._then);

  final Alternative _self;
  final $Res Function(Alternative) _then;

/// Create a copy of Alternative
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? basePrice = null,Object? productName = freezed,Object? imageUrl = freezed,}) {
  return _then(Alternative(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,basePrice: null == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}


/// Adds pattern-matching-related methods to [Alternative].
extension AlternativePatterns on Alternative {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Alternative value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Alternative() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Alternative value)  $default,){
final _that = this;
switch (_that) {
case _Alternative():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Alternative value)?  $default,){
final _that = this;
switch (_that) {
case _Alternative() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  double basePrice,  String? productName,  Uri? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Alternative() when $default != null:
return $default(_that.productId,_that.basePrice,_that.productName,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  double basePrice,  String? productName,  Uri? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _Alternative():
return $default(_that.productId,_that.basePrice,_that.productName,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  double basePrice,  String? productName,  Uri? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _Alternative() when $default != null:
return $default(_that.productId,_that.basePrice,_that.productName,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _Alternative implements Alternative {
  const _Alternative({required this.productId, required this.basePrice, this.productName, this.imageUrl});
  

@override final  String productId;
@override final  double basePrice;
@override final  String? productName;
@override final  Uri? imageUrl;

/// Create a copy of Alternative
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AlternativeCopyWith<_Alternative> get copyWith => __$AlternativeCopyWithImpl<_Alternative>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Alternative&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.basePrice, basePrice) || other.basePrice == basePrice)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId,basePrice,productName,imageUrl);
}

@override
String toString() {
    return 'Alternative(productId: $productId, basePrice: $basePrice, productName: $productName, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$AlternativeCopyWith<$Res> implements $AlternativeCopyWith<$Res> {
  factory _$AlternativeCopyWith(_Alternative value, $Res Function(_Alternative) _then) = __$AlternativeCopyWithImpl;
@override @useResult
$Res call({
 String productId, double basePrice, String? productName, Uri? imageUrl
});




}
/// @nodoc
class __$AlternativeCopyWithImpl<$Res>
    implements _$AlternativeCopyWith<$Res> {
  __$AlternativeCopyWithImpl(this._self, this._then);

  final _Alternative _self;
  final $Res Function(_Alternative) _then;

/// Create a copy of Alternative
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? basePrice = null,Object? productName = freezed,Object? imageUrl = freezed,}) {
  return _then(_Alternative(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,basePrice: null == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

// dart format on
