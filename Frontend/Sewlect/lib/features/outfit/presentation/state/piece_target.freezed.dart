// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'piece_target.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PieceTarget {

 String get productId; GarmentRole get role; PieceAction get action; double get basePrice; bool get available; String? get itemId; String? get productName; Uri? get imageUrl;
/// Create a copy of PieceTarget
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PieceTargetCopyWith<PieceTarget> get copyWith => _$PieceTargetCopyWithImpl<PieceTarget>(this as PieceTarget, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PieceTarget;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PieceTarget&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.basePrice, _this.basePrice) || other.basePrice == _this.basePrice)&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}


@override
int get hashCode {
  final _this = this as PieceTarget;
  return Object.hash(runtimeType,_this.productId,_this.role,_this.action,_this.basePrice,_this.available,_this.itemId,_this.productName,_this.imageUrl);
}

@override
String toString() {
  final _this = this as PieceTarget;
  return 'PieceTarget(productId: ${_this.productId}, role: ${_this.role}, action: ${_this.action}, basePrice: ${_this.basePrice}, available: ${_this.available}, itemId: ${_this.itemId}, productName: ${_this.productName}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $PieceTargetCopyWith<$Res>  {
  factory $PieceTargetCopyWith(PieceTarget value, $Res Function(PieceTarget) _then) = _$PieceTargetCopyWithImpl;
@useResult
$Res call({
 String productId, GarmentRole role, PieceAction action, double basePrice, bool available, String? itemId, String? productName, Uri? imageUrl
});




}
/// @nodoc
class _$PieceTargetCopyWithImpl<$Res>
    implements $PieceTargetCopyWith<$Res> {
  _$PieceTargetCopyWithImpl(this._self, this._then);

  final PieceTarget _self;
  final $Res Function(PieceTarget) _then;

/// Create a copy of PieceTarget
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? role = null,Object? action = null,Object? basePrice = null,Object? available = null,Object? itemId = freezed,Object? productName = freezed,Object? imageUrl = freezed,}) {
  return _then(PieceTarget(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GarmentRole,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as PieceAction,basePrice: null == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}


/// Adds pattern-matching-related methods to [PieceTarget].
extension PieceTargetPatterns on PieceTarget {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PieceTarget value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PieceTarget() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PieceTarget value)  $default,){
final _that = this;
switch (_that) {
case _PieceTarget():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PieceTarget value)?  $default,){
final _that = this;
switch (_that) {
case _PieceTarget() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  GarmentRole role,  PieceAction action,  double basePrice,  bool available,  String? itemId,  String? productName,  Uri? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PieceTarget() when $default != null:
return $default(_that.productId,_that.role,_that.action,_that.basePrice,_that.available,_that.itemId,_that.productName,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  GarmentRole role,  PieceAction action,  double basePrice,  bool available,  String? itemId,  String? productName,  Uri? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _PieceTarget():
return $default(_that.productId,_that.role,_that.action,_that.basePrice,_that.available,_that.itemId,_that.productName,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  GarmentRole role,  PieceAction action,  double basePrice,  bool available,  String? itemId,  String? productName,  Uri? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _PieceTarget() when $default != null:
return $default(_that.productId,_that.role,_that.action,_that.basePrice,_that.available,_that.itemId,_that.productName,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _PieceTarget implements PieceTarget {
  const _PieceTarget({required this.productId, required this.role, required this.action, required this.basePrice, this.available = true, this.itemId, this.productName, this.imageUrl});
  

@override final  String productId;
@override final  GarmentRole role;
@override final  PieceAction action;
@override final  double basePrice;
@override@JsonKey() final  bool available;
@override final  String? itemId;
@override final  String? productName;
@override final  Uri? imageUrl;

/// Create a copy of PieceTarget
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PieceTargetCopyWith<_PieceTarget> get copyWith => __$PieceTargetCopyWithImpl<_PieceTarget>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PieceTarget&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.role, role) || other.role == role)&&(identical(other.action, action) || other.action == action)&&(identical(other.basePrice, basePrice) || other.basePrice == basePrice)&&(identical(other.available, available) || other.available == available)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId,role,action,basePrice,available,itemId,productName,imageUrl);
}

@override
String toString() {
    return 'PieceTarget(productId: $productId, role: $role, action: $action, basePrice: $basePrice, available: $available, itemId: $itemId, productName: $productName, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$PieceTargetCopyWith<$Res> implements $PieceTargetCopyWith<$Res> {
  factory _$PieceTargetCopyWith(_PieceTarget value, $Res Function(_PieceTarget) _then) = __$PieceTargetCopyWithImpl;
@override @useResult
$Res call({
 String productId, GarmentRole role, PieceAction action, double basePrice, bool available, String? itemId, String? productName, Uri? imageUrl
});




}
/// @nodoc
class __$PieceTargetCopyWithImpl<$Res>
    implements _$PieceTargetCopyWith<$Res> {
  __$PieceTargetCopyWithImpl(this._self, this._then);

  final _PieceTarget _self;
  final $Res Function(_PieceTarget) _then;

/// Create a copy of PieceTarget
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? role = null,Object? action = null,Object? basePrice = null,Object? available = null,Object? itemId = freezed,Object? productName = freezed,Object? imageUrl = freezed,}) {
  return _then(_PieceTarget(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GarmentRole,action: null == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as PieceAction,basePrice: null == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

// dart format on
