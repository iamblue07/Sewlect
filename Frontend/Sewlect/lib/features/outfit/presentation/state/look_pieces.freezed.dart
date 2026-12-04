// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'look_pieces.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LookPieces {

 List<String> get productIds;
/// Create a copy of LookPieces
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LookPiecesCopyWith<LookPieces> get copyWith => _$LookPiecesCopyWithImpl<LookPieces>(this as LookPieces, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LookPieces;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LookPieces&&const DeepCollectionEquality().equals(other.productIds, _this.productIds));
}


@override
int get hashCode {
  final _this = this as LookPieces;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.productIds));
}

@override
String toString() {
  final _this = this as LookPieces;
  return 'LookPieces(productIds: ${_this.productIds})';
}


}

/// @nodoc
abstract mixin class $LookPiecesCopyWith<$Res>  {
  factory $LookPiecesCopyWith(LookPieces value, $Res Function(LookPieces) _then) = _$LookPiecesCopyWithImpl;
@useResult
$Res call({
 List<String> productIds
});




}
/// @nodoc
class _$LookPiecesCopyWithImpl<$Res>
    implements $LookPiecesCopyWith<$Res> {
  _$LookPiecesCopyWithImpl(this._self, this._then);

  final LookPieces _self;
  final $Res Function(LookPieces) _then;

/// Create a copy of LookPieces
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productIds = null,}) {
  return _then(LookPieces(
null == productIds ? _self.productIds : productIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [LookPieces].
extension LookPiecesPatterns on LookPieces {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LookPieces value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LookPieces() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LookPieces value)  $default,){
final _that = this;
switch (_that) {
case _LookPieces():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LookPieces value)?  $default,){
final _that = this;
switch (_that) {
case _LookPieces() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<String> productIds)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LookPieces() when $default != null:
return $default(_that.productIds);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<String> productIds)  $default,) {final _that = this;
switch (_that) {
case _LookPieces():
return $default(_that.productIds);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<String> productIds)?  $default,) {final _that = this;
switch (_that) {
case _LookPieces() when $default != null:
return $default(_that.productIds);case _:
  return null;

}
}

}

/// @nodoc


class _LookPieces implements LookPieces {
  const _LookPieces( List<String> productIds): _productIds = productIds;
  

 final  List<String> _productIds;
@override List<String> get productIds {
  if (_productIds is EqualUnmodifiableListView) return _productIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productIds);
}


/// Create a copy of LookPieces
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LookPiecesCopyWith<_LookPieces> get copyWith => __$LookPiecesCopyWithImpl<_LookPieces>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LookPieces&&const DeepCollectionEquality().equals(other.productIds, _productIds));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_productIds));
}

@override
String toString() {
    return 'LookPieces(productIds: $productIds)';
}


}

/// @nodoc
abstract mixin class _$LookPiecesCopyWith<$Res> implements $LookPiecesCopyWith<$Res> {
  factory _$LookPiecesCopyWith(_LookPieces value, $Res Function(_LookPieces) _then) = __$LookPiecesCopyWithImpl;
@override @useResult
$Res call({
 List<String> productIds
});




}
/// @nodoc
class __$LookPiecesCopyWithImpl<$Res>
    implements _$LookPiecesCopyWith<$Res> {
  __$LookPiecesCopyWithImpl(this._self, this._then);

  final _LookPieces _self;
  final $Res Function(_LookPieces) _then;

/// Create a copy of LookPieces
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productIds = null,}) {
  return _then(_LookPieces(
null == productIds ? _self._productIds : productIds // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
