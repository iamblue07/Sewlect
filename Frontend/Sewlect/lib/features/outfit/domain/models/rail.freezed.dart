// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rail.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Rail {

 GarmentRole get role; bool get removable; List<Alternative> get alternatives; String? get itemId; OutfitItem? get current;
/// Create a copy of Rail
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RailCopyWith<Rail> get copyWith => _$RailCopyWithImpl<Rail>(this as Rail, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Rail;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Rail&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.removable, _this.removable) || other.removable == _this.removable)&&const DeepCollectionEquality().equals(other.alternatives, _this.alternatives)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.current, _this.current) || other.current == _this.current));
}


@override
int get hashCode {
  final _this = this as Rail;
  return Object.hash(runtimeType,_this.role,_this.removable,const DeepCollectionEquality().hash(_this.alternatives),_this.itemId,_this.current);
}

@override
String toString() {
  final _this = this as Rail;
  return 'Rail(role: ${_this.role}, removable: ${_this.removable}, alternatives: ${_this.alternatives}, itemId: ${_this.itemId}, current: ${_this.current})';
}


}

/// @nodoc
abstract mixin class $RailCopyWith<$Res>  {
  factory $RailCopyWith(Rail value, $Res Function(Rail) _then) = _$RailCopyWithImpl;
@useResult
$Res call({
 GarmentRole role, bool removable, List<Alternative> alternatives, String? itemId, OutfitItem? current
});


$OutfitItemCopyWith<$Res>? get current;

}
/// @nodoc
class _$RailCopyWithImpl<$Res>
    implements $RailCopyWith<$Res> {
  _$RailCopyWithImpl(this._self, this._then);

  final Rail _self;
  final $Res Function(Rail) _then;

/// Create a copy of Rail
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? role = null,Object? removable = null,Object? alternatives = null,Object? itemId = freezed,Object? current = freezed,}) {
  return _then(Rail(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GarmentRole,removable: null == removable ? _self.removable : removable // ignore: cast_nullable_to_non_nullable
as bool,alternatives: null == alternatives ? _self.alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<Alternative>,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as OutfitItem?,
  ));
}
/// Create a copy of Rail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitItemCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $OutfitItemCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}
}


/// Adds pattern-matching-related methods to [Rail].
extension RailPatterns on Rail {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Rail value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Rail() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Rail value)  $default,){
final _that = this;
switch (_that) {
case _Rail():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Rail value)?  $default,){
final _that = this;
switch (_that) {
case _Rail() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GarmentRole role,  bool removable,  List<Alternative> alternatives,  String? itemId,  OutfitItem? current)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Rail() when $default != null:
return $default(_that.role,_that.removable,_that.alternatives,_that.itemId,_that.current);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GarmentRole role,  bool removable,  List<Alternative> alternatives,  String? itemId,  OutfitItem? current)  $default,) {final _that = this;
switch (_that) {
case _Rail():
return $default(_that.role,_that.removable,_that.alternatives,_that.itemId,_that.current);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GarmentRole role,  bool removable,  List<Alternative> alternatives,  String? itemId,  OutfitItem? current)?  $default,) {final _that = this;
switch (_that) {
case _Rail() when $default != null:
return $default(_that.role,_that.removable,_that.alternatives,_that.itemId,_that.current);case _:
  return null;

}
}

}

/// @nodoc


class _Rail extends Rail {
  const _Rail({required this.role, required this.removable, required  List<Alternative> alternatives, this.itemId, this.current}): _alternatives = alternatives,super._();
  

@override final  GarmentRole role;
@override final  bool removable;
 final  List<Alternative> _alternatives;
@override List<Alternative> get alternatives {
  if (_alternatives is EqualUnmodifiableListView) return _alternatives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_alternatives);
}

@override final  String? itemId;
@override final  OutfitItem? current;

/// Create a copy of Rail
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RailCopyWith<_Rail> get copyWith => __$RailCopyWithImpl<_Rail>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Rail&&(identical(other.role, role) || other.role == role)&&(identical(other.removable, removable) || other.removable == removable)&&const DeepCollectionEquality().equals(other.alternatives, _alternatives)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.current, current) || other.current == current));
}


@override
int get hashCode {
    return Object.hash(runtimeType,role,removable,const DeepCollectionEquality().hash(_alternatives),itemId,current);
}

@override
String toString() {
    return 'Rail(role: $role, removable: $removable, alternatives: $alternatives, itemId: $itemId, current: $current)';
}


}

/// @nodoc
abstract mixin class _$RailCopyWith<$Res> implements $RailCopyWith<$Res> {
  factory _$RailCopyWith(_Rail value, $Res Function(_Rail) _then) = __$RailCopyWithImpl;
@override @useResult
$Res call({
 GarmentRole role, bool removable, List<Alternative> alternatives, String? itemId, OutfitItem? current
});


@override $OutfitItemCopyWith<$Res>? get current;

}
/// @nodoc
class __$RailCopyWithImpl<$Res>
    implements _$RailCopyWith<$Res> {
  __$RailCopyWithImpl(this._self, this._then);

  final _Rail _self;
  final $Res Function(_Rail) _then;

/// Create a copy of Rail
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? role = null,Object? removable = null,Object? alternatives = null,Object? itemId = freezed,Object? current = freezed,}) {
  return _then(_Rail(
role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as GarmentRole,removable: null == removable ? _self.removable : removable // ignore: cast_nullable_to_non_nullable
as bool,alternatives: null == alternatives ? _self._alternatives : alternatives // ignore: cast_nullable_to_non_nullable
as List<Alternative>,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,current: freezed == current ? _self.current : current // ignore: cast_nullable_to_non_nullable
as OutfitItem?,
  ));
}

/// Create a copy of Rail
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitItemCopyWith<$Res>? get current {
    if (_self.current == null) {
    return null;
  }

  return $OutfitItemCopyWith<$Res>(_self.current!, (value) {
    return _then(_self.copyWith(current: value));
  });
}
}

// dart format on
