// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_rails.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutfitRails {

 String get outfitId; List<Rail> get rails;
/// Create a copy of OutfitRails
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitRailsCopyWith<OutfitRails> get copyWith => _$OutfitRailsCopyWithImpl<OutfitRails>(this as OutfitRails, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutfitRails;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitRails&&(identical(other.outfitId, _this.outfitId) || other.outfitId == _this.outfitId)&&const DeepCollectionEquality().equals(other.rails, _this.rails));
}


@override
int get hashCode {
  final _this = this as OutfitRails;
  return Object.hash(runtimeType,_this.outfitId,const DeepCollectionEquality().hash(_this.rails));
}

@override
String toString() {
  final _this = this as OutfitRails;
  return 'OutfitRails(outfitId: ${_this.outfitId}, rails: ${_this.rails})';
}


}

/// @nodoc
abstract mixin class $OutfitRailsCopyWith<$Res>  {
  factory $OutfitRailsCopyWith(OutfitRails value, $Res Function(OutfitRails) _then) = _$OutfitRailsCopyWithImpl;
@useResult
$Res call({
 String outfitId, List<Rail> rails
});




}
/// @nodoc
class _$OutfitRailsCopyWithImpl<$Res>
    implements $OutfitRailsCopyWith<$Res> {
  _$OutfitRailsCopyWithImpl(this._self, this._then);

  final OutfitRails _self;
  final $Res Function(OutfitRails) _then;

/// Create a copy of OutfitRails
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfitId = null,Object? rails = null,}) {
  return _then(OutfitRails(
outfitId: null == outfitId ? _self.outfitId : outfitId // ignore: cast_nullable_to_non_nullable
as String,rails: null == rails ? _self.rails : rails // ignore: cast_nullable_to_non_nullable
as List<Rail>,
  ));
}

}


/// Adds pattern-matching-related methods to [OutfitRails].
extension OutfitRailsPatterns on OutfitRails {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitRails value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitRails() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitRails value)  $default,){
final _that = this;
switch (_that) {
case _OutfitRails():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitRails value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitRails() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String outfitId,  List<Rail> rails)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitRails() when $default != null:
return $default(_that.outfitId,_that.rails);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String outfitId,  List<Rail> rails)  $default,) {final _that = this;
switch (_that) {
case _OutfitRails():
return $default(_that.outfitId,_that.rails);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String outfitId,  List<Rail> rails)?  $default,) {final _that = this;
switch (_that) {
case _OutfitRails() when $default != null:
return $default(_that.outfitId,_that.rails);case _:
  return null;

}
}

}

/// @nodoc


class _OutfitRails implements OutfitRails {
  const _OutfitRails({required this.outfitId, required  List<Rail> rails}): _rails = rails;
  

@override final  String outfitId;
 final  List<Rail> _rails;
@override List<Rail> get rails {
  if (_rails is EqualUnmodifiableListView) return _rails;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_rails);
}


/// Create a copy of OutfitRails
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitRailsCopyWith<_OutfitRails> get copyWith => __$OutfitRailsCopyWithImpl<_OutfitRails>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitRails&&(identical(other.outfitId, outfitId) || other.outfitId == outfitId)&&const DeepCollectionEquality().equals(other.rails, _rails));
}


@override
int get hashCode {
    return Object.hash(runtimeType,outfitId,const DeepCollectionEquality().hash(_rails));
}

@override
String toString() {
    return 'OutfitRails(outfitId: $outfitId, rails: $rails)';
}


}

/// @nodoc
abstract mixin class _$OutfitRailsCopyWith<$Res> implements $OutfitRailsCopyWith<$Res> {
  factory _$OutfitRailsCopyWith(_OutfitRails value, $Res Function(_OutfitRails) _then) = __$OutfitRailsCopyWithImpl;
@override @useResult
$Res call({
 String outfitId, List<Rail> rails
});




}
/// @nodoc
class __$OutfitRailsCopyWithImpl<$Res>
    implements _$OutfitRailsCopyWith<$Res> {
  __$OutfitRailsCopyWithImpl(this._self, this._then);

  final _OutfitRails _self;
  final $Res Function(_OutfitRails) _then;

/// Create a copy of OutfitRails
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfitId = null,Object? rails = null,}) {
  return _then(_OutfitRails(
outfitId: null == outfitId ? _self.outfitId : outfitId // ignore: cast_nullable_to_non_nullable
as String,rails: null == rails ? _self._rails : rails // ignore: cast_nullable_to_non_nullable
as List<Rail>,
  ));
}


}

// dart format on
