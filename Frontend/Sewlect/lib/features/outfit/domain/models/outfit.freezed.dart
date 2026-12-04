// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Outfit {

 String get outfitId; ScoreBreakdown get score; double get totalPrice; List<OutfitItem> get items; Engagement get engagement;
/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitCopyWith<Outfit> get copyWith => _$OutfitCopyWithImpl<Outfit>(this as Outfit, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Outfit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Outfit&&(identical(other.outfitId, _this.outfitId) || other.outfitId == _this.outfitId)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.totalPrice, _this.totalPrice) || other.totalPrice == _this.totalPrice)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.engagement, _this.engagement) || other.engagement == _this.engagement));
}


@override
int get hashCode {
  final _this = this as Outfit;
  return Object.hash(runtimeType,_this.outfitId,_this.score,_this.totalPrice,const DeepCollectionEquality().hash(_this.items),_this.engagement);
}

@override
String toString() {
  final _this = this as Outfit;
  return 'Outfit(outfitId: ${_this.outfitId}, score: ${_this.score}, totalPrice: ${_this.totalPrice}, items: ${_this.items}, engagement: ${_this.engagement})';
}


}

/// @nodoc
abstract mixin class $OutfitCopyWith<$Res>  {
  factory $OutfitCopyWith(Outfit value, $Res Function(Outfit) _then) = _$OutfitCopyWithImpl;
@useResult
$Res call({
 String outfitId, ScoreBreakdown score, double totalPrice, List<OutfitItem> items, Engagement engagement
});


$ScoreBreakdownCopyWith<$Res> get score;$EngagementCopyWith<$Res> get engagement;

}
/// @nodoc
class _$OutfitCopyWithImpl<$Res>
    implements $OutfitCopyWith<$Res> {
  _$OutfitCopyWithImpl(this._self, this._then);

  final Outfit _self;
  final $Res Function(Outfit) _then;

/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfitId = null,Object? score = null,Object? totalPrice = null,Object? items = null,Object? engagement = null,}) {
  return _then(Outfit(
outfitId: null == outfitId ? _self.outfitId : outfitId // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as ScoreBreakdown,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<OutfitItem>,engagement: null == engagement ? _self.engagement : engagement // ignore: cast_nullable_to_non_nullable
as Engagement,
  ));
}
/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScoreBreakdownCopyWith<$Res> get score {
  
  return $ScoreBreakdownCopyWith<$Res>(_self.score, (value) {
    return _then(_self.copyWith(score: value));
  });
}/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EngagementCopyWith<$Res> get engagement {
  
  return $EngagementCopyWith<$Res>(_self.engagement, (value) {
    return _then(_self.copyWith(engagement: value));
  });
}
}


/// Adds pattern-matching-related methods to [Outfit].
extension OutfitPatterns on Outfit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Outfit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Outfit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Outfit value)  $default,){
final _that = this;
switch (_that) {
case _Outfit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Outfit value)?  $default,){
final _that = this;
switch (_that) {
case _Outfit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String outfitId,  ScoreBreakdown score,  double totalPrice,  List<OutfitItem> items,  Engagement engagement)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Outfit() when $default != null:
return $default(_that.outfitId,_that.score,_that.totalPrice,_that.items,_that.engagement);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String outfitId,  ScoreBreakdown score,  double totalPrice,  List<OutfitItem> items,  Engagement engagement)  $default,) {final _that = this;
switch (_that) {
case _Outfit():
return $default(_that.outfitId,_that.score,_that.totalPrice,_that.items,_that.engagement);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String outfitId,  ScoreBreakdown score,  double totalPrice,  List<OutfitItem> items,  Engagement engagement)?  $default,) {final _that = this;
switch (_that) {
case _Outfit() when $default != null:
return $default(_that.outfitId,_that.score,_that.totalPrice,_that.items,_that.engagement);case _:
  return null;

}
}

}

/// @nodoc


class _Outfit extends Outfit {
  const _Outfit({required this.outfitId, required this.score, required this.totalPrice, required  List<OutfitItem> items, required this.engagement}): _items = items,super._();
  

@override final  String outfitId;
@override final  ScoreBreakdown score;
@override final  double totalPrice;
 final  List<OutfitItem> _items;
@override List<OutfitItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  Engagement engagement;

/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitCopyWith<_Outfit> get copyWith => __$OutfitCopyWithImpl<_Outfit>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Outfit&&(identical(other.outfitId, outfitId) || other.outfitId == outfitId)&&(identical(other.score, score) || other.score == score)&&(identical(other.totalPrice, totalPrice) || other.totalPrice == totalPrice)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.engagement, engagement) || other.engagement == engagement));
}


@override
int get hashCode {
    return Object.hash(runtimeType,outfitId,score,totalPrice,const DeepCollectionEquality().hash(_items),engagement);
}

@override
String toString() {
    return 'Outfit(outfitId: $outfitId, score: $score, totalPrice: $totalPrice, items: $items, engagement: $engagement)';
}


}

/// @nodoc
abstract mixin class _$OutfitCopyWith<$Res> implements $OutfitCopyWith<$Res> {
  factory _$OutfitCopyWith(_Outfit value, $Res Function(_Outfit) _then) = __$OutfitCopyWithImpl;
@override @useResult
$Res call({
 String outfitId, ScoreBreakdown score, double totalPrice, List<OutfitItem> items, Engagement engagement
});


@override $ScoreBreakdownCopyWith<$Res> get score;@override $EngagementCopyWith<$Res> get engagement;

}
/// @nodoc
class __$OutfitCopyWithImpl<$Res>
    implements _$OutfitCopyWith<$Res> {
  __$OutfitCopyWithImpl(this._self, this._then);

  final _Outfit _self;
  final $Res Function(_Outfit) _then;

/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfitId = null,Object? score = null,Object? totalPrice = null,Object? items = null,Object? engagement = null,}) {
  return _then(_Outfit(
outfitId: null == outfitId ? _self.outfitId : outfitId // ignore: cast_nullable_to_non_nullable
as String,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as ScoreBreakdown,totalPrice: null == totalPrice ? _self.totalPrice : totalPrice // ignore: cast_nullable_to_non_nullable
as double,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<OutfitItem>,engagement: null == engagement ? _self.engagement : engagement // ignore: cast_nullable_to_non_nullable
as Engagement,
  ));
}

/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ScoreBreakdownCopyWith<$Res> get score {
  
  return $ScoreBreakdownCopyWith<$Res>(_self.score, (value) {
    return _then(_self.copyWith(score: value));
  });
}/// Create a copy of Outfit
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$EngagementCopyWith<$Res> get engagement {
  
  return $EngagementCopyWith<$Res>(_self.engagement, (value) {
    return _then(_self.copyWith(engagement: value));
  });
}
}

// dart format on
