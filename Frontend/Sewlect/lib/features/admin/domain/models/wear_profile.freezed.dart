// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wear_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WearProfile {

 String get productId; List<WearFact> get facts; String? get name; String? get articleType;/// The piece's garment role as the server names it, such as `TOP`.
 String? get garmentRole;/// When the piece was profiled. Null while it isn't.
 DateTime? get profiledAt;
/// Create a copy of WearProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WearProfileCopyWith<WearProfile> get copyWith => _$WearProfileCopyWithImpl<WearProfile>(this as WearProfile, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WearProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WearProfile&&(identical(other.productId, _this.productId) || other.productId == _this.productId)&&const DeepCollectionEquality().equals(other.facts, _this.facts)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.articleType, _this.articleType) || other.articleType == _this.articleType)&&(identical(other.garmentRole, _this.garmentRole) || other.garmentRole == _this.garmentRole)&&(identical(other.profiledAt, _this.profiledAt) || other.profiledAt == _this.profiledAt));
}


@override
int get hashCode {
  final _this = this as WearProfile;
  return Object.hash(runtimeType,_this.productId,const DeepCollectionEquality().hash(_this.facts),_this.name,_this.articleType,_this.garmentRole,_this.profiledAt);
}

@override
String toString() {
  final _this = this as WearProfile;
  return 'WearProfile(productId: ${_this.productId}, facts: ${_this.facts}, name: ${_this.name}, articleType: ${_this.articleType}, garmentRole: ${_this.garmentRole}, profiledAt: ${_this.profiledAt})';
}


}

/// @nodoc
abstract mixin class $WearProfileCopyWith<$Res>  {
  factory $WearProfileCopyWith(WearProfile value, $Res Function(WearProfile) _then) = _$WearProfileCopyWithImpl;
@useResult
$Res call({
 String productId, List<WearFact> facts, String? name, String? articleType, String? garmentRole, DateTime? profiledAt
});




}
/// @nodoc
class _$WearProfileCopyWithImpl<$Res>
    implements $WearProfileCopyWith<$Res> {
  _$WearProfileCopyWithImpl(this._self, this._then);

  final WearProfile _self;
  final $Res Function(WearProfile) _then;

/// Create a copy of WearProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? productId = null,Object? facts = null,Object? name = freezed,Object? articleType = freezed,Object? garmentRole = freezed,Object? profiledAt = freezed,}) {
  return _then(WearProfile(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,facts: null == facts ? _self.facts : facts // ignore: cast_nullable_to_non_nullable
as List<WearFact>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,articleType: freezed == articleType ? _self.articleType : articleType // ignore: cast_nullable_to_non_nullable
as String?,garmentRole: freezed == garmentRole ? _self.garmentRole : garmentRole // ignore: cast_nullable_to_non_nullable
as String?,profiledAt: freezed == profiledAt ? _self.profiledAt : profiledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [WearProfile].
extension WearProfilePatterns on WearProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WearProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WearProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WearProfile value)  $default,){
final _that = this;
switch (_that) {
case _WearProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WearProfile value)?  $default,){
final _that = this;
switch (_that) {
case _WearProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String productId,  List<WearFact> facts,  String? name,  String? articleType,  String? garmentRole,  DateTime? profiledAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WearProfile() when $default != null:
return $default(_that.productId,_that.facts,_that.name,_that.articleType,_that.garmentRole,_that.profiledAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String productId,  List<WearFact> facts,  String? name,  String? articleType,  String? garmentRole,  DateTime? profiledAt)  $default,) {final _that = this;
switch (_that) {
case _WearProfile():
return $default(_that.productId,_that.facts,_that.name,_that.articleType,_that.garmentRole,_that.profiledAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String productId,  List<WearFact> facts,  String? name,  String? articleType,  String? garmentRole,  DateTime? profiledAt)?  $default,) {final _that = this;
switch (_that) {
case _WearProfile() when $default != null:
return $default(_that.productId,_that.facts,_that.name,_that.articleType,_that.garmentRole,_that.profiledAt);case _:
  return null;

}
}

}

/// @nodoc


class _WearProfile implements WearProfile {
  const _WearProfile({required this.productId, required  List<WearFact> facts, this.name, this.articleType, this.garmentRole, this.profiledAt}): _facts = facts;
  

@override final  String productId;
 final  List<WearFact> _facts;
@override List<WearFact> get facts {
  if (_facts is EqualUnmodifiableListView) return _facts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_facts);
}

@override final  String? name;
@override final  String? articleType;
/// The piece's garment role as the server names it, such as `TOP`.
@override final  String? garmentRole;
/// When the piece was profiled. Null while it isn't.
@override final  DateTime? profiledAt;

/// Create a copy of WearProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WearProfileCopyWith<_WearProfile> get copyWith => __$WearProfileCopyWithImpl<_WearProfile>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WearProfile&&(identical(other.productId, productId) || other.productId == productId)&&const DeepCollectionEquality().equals(other.facts, _facts)&&(identical(other.name, name) || other.name == name)&&(identical(other.articleType, articleType) || other.articleType == articleType)&&(identical(other.garmentRole, garmentRole) || other.garmentRole == garmentRole)&&(identical(other.profiledAt, profiledAt) || other.profiledAt == profiledAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,productId,const DeepCollectionEquality().hash(_facts),name,articleType,garmentRole,profiledAt);
}

@override
String toString() {
    return 'WearProfile(productId: $productId, facts: $facts, name: $name, articleType: $articleType, garmentRole: $garmentRole, profiledAt: $profiledAt)';
}


}

/// @nodoc
abstract mixin class _$WearProfileCopyWith<$Res> implements $WearProfileCopyWith<$Res> {
  factory _$WearProfileCopyWith(_WearProfile value, $Res Function(_WearProfile) _then) = __$WearProfileCopyWithImpl;
@override @useResult
$Res call({
 String productId, List<WearFact> facts, String? name, String? articleType, String? garmentRole, DateTime? profiledAt
});




}
/// @nodoc
class __$WearProfileCopyWithImpl<$Res>
    implements _$WearProfileCopyWith<$Res> {
  __$WearProfileCopyWithImpl(this._self, this._then);

  final _WearProfile _self;
  final $Res Function(_WearProfile) _then;

/// Create a copy of WearProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? productId = null,Object? facts = null,Object? name = freezed,Object? articleType = freezed,Object? garmentRole = freezed,Object? profiledAt = freezed,}) {
  return _then(_WearProfile(
productId: null == productId ? _self.productId : productId // ignore: cast_nullable_to_non_nullable
as String,facts: null == facts ? _self._facts : facts // ignore: cast_nullable_to_non_nullable
as List<WearFact>,name: freezed == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String?,articleType: freezed == articleType ? _self.articleType : articleType // ignore: cast_nullable_to_non_nullable
as String?,garmentRole: freezed == garmentRole ? _self.garmentRole : garmentRole // ignore: cast_nullable_to_non_nullable
as String?,profiledAt: freezed == profiledAt ? _self.profiledAt : profiledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
