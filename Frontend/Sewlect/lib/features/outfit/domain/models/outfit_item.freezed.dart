// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutfitItem {

 String get itemId; String get productId; double get basePrice; GarmentRole get role; bool get removable; bool get available; String? get productName; Uri? get imageUrl;
/// Create a copy of OutfitItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitItemCopyWith<OutfitItem> get copyWith => _$OutfitItemCopyWithImpl<OutfitItem>(this as OutfitItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutfitItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitItem&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&(identical(other.basePrice, _this.basePrice) || other.basePrice == _this.basePrice)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.removable, _this.removable) || other.removable == _this.removable)&&(identical(other.available, _this.available) || other.available == _this.available)&&(identical(other.productName, _this.productName) || other.productName == _this.productName)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl));
}


@override
int get hashCode {
  final _this = this as OutfitItem;
  return Object.hash(runtimeType,_this.itemId,_this.productId,_this.basePrice,_this.role,_this.removable,_this.available,_this.productName,_this.imageUrl);
}

@override
String toString() {
  final _this = this as OutfitItem;
  return 'OutfitItem(itemId: ${_this.itemId}, productId: ${_this.productId}, basePrice: ${_this.basePrice}, role: ${_this.role}, removable: ${_this.removable}, available: ${_this.available}, productName: ${_this.productName}, imageUrl: ${_this.imageUrl})';
}


}

/// @nodoc
abstract mixin class $OutfitItemCopyWith<$Res>  {
  factory $OutfitItemCopyWith(OutfitItem value, $Res Function(OutfitItem) _then) = _$OutfitItemCopyWithImpl;
@useResult
$Res call({
 String itemId, String productId, double basePrice, GarmentRole role, bool removable, bool available, String? productName, Uri? imageUrl
});




}
/// @nodoc
class _$OutfitItemCopyWithImpl<$Res>
    implements $OutfitItemCopyWith<$Res> {
  _$OutfitItemCopyWithImpl(this._self, this._then);

  final OutfitItem _self;
  final $Res Function(OutfitItem) _then;

/// Create a copy of OutfitItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? productId = null,Object? basePrice = null,Object? role = null,Object? removable = null,Object? available = null,Object? productName = freezed,Object? imageUrl = freezed,}) {
  return _then(OutfitItem(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,basePrice: null == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GarmentRole,removable: null == removable ? _self.removable : removable // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}

}


/// Adds pattern-matching-related methods to [OutfitItem].
extension OutfitItemPatterns on OutfitItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitItem value)  $default,){
final _that = this;
switch (_that) {
case _OutfitItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitItem value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  String productId,  double basePrice,  GarmentRole role,  bool removable,  bool available,  String? productName,  Uri? imageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitItem() when $default != null:
return $default(_that.itemId,_that.productId,_that.basePrice,_that.role,_that.removable,_that.available,_that.productName,_that.imageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  String productId,  double basePrice,  GarmentRole role,  bool removable,  bool available,  String? productName,  Uri? imageUrl)  $default,) {final _that = this;
switch (_that) {
case _OutfitItem():
return $default(_that.itemId,_that.productId,_that.basePrice,_that.role,_that.removable,_that.available,_that.productName,_that.imageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  String productId,  double basePrice,  GarmentRole role,  bool removable,  bool available,  String? productName,  Uri? imageUrl)?  $default,) {final _that = this;
switch (_that) {
case _OutfitItem() when $default != null:
return $default(_that.itemId,_that.productId,_that.basePrice,_that.role,_that.removable,_that.available,_that.productName,_that.imageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _OutfitItem implements OutfitItem {
  const _OutfitItem({required this.itemId, required this.productId, required this.basePrice, required this.role, required this.removable, this.available = true, this.productName, this.imageUrl});
  

@override final  String itemId;
@override final  String productId;
@override final  double basePrice;
@override final  GarmentRole role;
@override final  bool removable;
@override@JsonKey() final  bool available;
@override final  String? productName;
@override final  Uri? imageUrl;

/// Create a copy of OutfitItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitItemCopyWith<_OutfitItem> get copyWith => __$OutfitItemCopyWithImpl<_OutfitItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitItem&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.productId, productId) || other.productId == productId)&&(identical(other.basePrice, basePrice) || other.basePrice == basePrice)&&(identical(other.role, role) || other.role == role)&&(identical(other.removable, removable) || other.removable == removable)&&(identical(other.available, available) || other.available == available)&&(identical(other.productName, productName) || other.productName == productName)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl));
}


@override
int get hashCode {
    return Object.hash(runtimeType,itemId,productId,basePrice,role,removable,available,productName,imageUrl);
}

@override
String toString() {
    return 'OutfitItem(itemId: $itemId, productId: $productId, basePrice: $basePrice, role: $role, removable: $removable, available: $available, productName: $productName, imageUrl: $imageUrl)';
}


}

/// @nodoc
abstract mixin class _$OutfitItemCopyWith<$Res> implements $OutfitItemCopyWith<$Res> {
  factory _$OutfitItemCopyWith(_OutfitItem value, $Res Function(_OutfitItem) _then) = __$OutfitItemCopyWithImpl;
@override @useResult
$Res call({
 String itemId, String productId, double basePrice, GarmentRole role, bool removable, bool available, String? productName, Uri? imageUrl
});




}
/// @nodoc
class __$OutfitItemCopyWithImpl<$Res>
    implements _$OutfitItemCopyWith<$Res> {
  __$OutfitItemCopyWithImpl(this._self, this._then);

  final _OutfitItem _self;
  final $Res Function(_OutfitItem) _then;

/// Create a copy of OutfitItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? productId = null,Object? basePrice = null,Object? role = null,Object? removable = null,Object? available = null,Object? productName = freezed,Object? imageUrl = freezed,}) {
  return _then(_OutfitItem(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,basePrice: null == basePrice ? _self.basePrice : basePrice // ignore: cast_nullable_to_non_nullable
as double,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GarmentRole,removable: null == removable ? _self.removable : removable // ignore: cast_nullable_to_non_nullable
as bool,available: null == available ? _self.available : available // ignore: cast_nullable_to_non_nullable
as bool,productName: freezed == productName ? _self.productName : productName // ignore: cast_nullable_to_non_nullable
as String?,imageUrl: freezed == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,
  ));
}


}

// dart format on
