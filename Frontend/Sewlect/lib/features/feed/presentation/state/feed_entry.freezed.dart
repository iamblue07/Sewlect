// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_entry.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedEntry {

 Outfit get outfit; GridVariant get variant;/// Where the outfit came from. Null in search results and lists.
 FeedSource? get source;
/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedEntryCopyWith<FeedEntry> get copyWith => _$FeedEntryCopyWithImpl<FeedEntry>(this as FeedEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedEntry&&(identical(other.outfit, _this.outfit) || other.outfit == _this.outfit)&&(identical(other.variant, _this.variant) || other.variant == _this.variant)&&(identical(other.source, _this.source) || other.source == _this.source));
}


@override
int get hashCode {
  final _this = this as FeedEntry;
  return Object.hash(runtimeType,_this.outfit,_this.variant,_this.source);
}

@override
String toString() {
  final _this = this as FeedEntry;
  return 'FeedEntry(outfit: ${_this.outfit}, variant: ${_this.variant}, source: ${_this.source})';
}


}

/// @nodoc
abstract mixin class $FeedEntryCopyWith<$Res>  {
  factory $FeedEntryCopyWith(FeedEntry value, $Res Function(FeedEntry) _then) = _$FeedEntryCopyWithImpl;
@useResult
$Res call({
 Outfit outfit, GridVariant variant, FeedSource? source
});


$OutfitCopyWith<$Res> get outfit;

}
/// @nodoc
class _$FeedEntryCopyWithImpl<$Res>
    implements $FeedEntryCopyWith<$Res> {
  _$FeedEntryCopyWithImpl(this._self, this._then);

  final FeedEntry _self;
  final $Res Function(FeedEntry) _then;

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfit = null,Object? variant = null,Object? source = freezed,}) {
  return _then(FeedEntry(
outfit: null == outfit ? _self.outfit : outfit // ignore: cast_nullable_to_non_nullable
as Outfit,variant: null == variant ? _self.variant : variant // ignore: cast_nullable_to_non_nullable
as GridVariant,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FeedSource?,
  ));
}
/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitCopyWith<$Res> get outfit {
  
  return $OutfitCopyWith<$Res>(_self.outfit, (value) {
    return _then(_self.copyWith(outfit: value));
  });
}
}


/// Adds pattern-matching-related methods to [FeedEntry].
extension FeedEntryPatterns on FeedEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedEntry value)  $default,){
final _that = this;
switch (_that) {
case _FeedEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedEntry value)?  $default,){
final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Outfit outfit,  GridVariant variant,  FeedSource? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
return $default(_that.outfit,_that.variant,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Outfit outfit,  GridVariant variant,  FeedSource? source)  $default,) {final _that = this;
switch (_that) {
case _FeedEntry():
return $default(_that.outfit,_that.variant,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Outfit outfit,  GridVariant variant,  FeedSource? source)?  $default,) {final _that = this;
switch (_that) {
case _FeedEntry() when $default != null:
return $default(_that.outfit,_that.variant,_that.source);case _:
  return null;

}
}

}

/// @nodoc


class _FeedEntry extends FeedEntry {
  const _FeedEntry({required this.outfit, required this.variant, this.source}): super._();
  

@override final  Outfit outfit;
@override final  GridVariant variant;
/// Where the outfit came from. Null in search results and lists.
@override final  FeedSource? source;

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedEntryCopyWith<_FeedEntry> get copyWith => __$FeedEntryCopyWithImpl<_FeedEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedEntry&&(identical(other.outfit, outfit) || other.outfit == outfit)&&(identical(other.variant, variant) || other.variant == variant)&&(identical(other.source, source) || other.source == source));
}


@override
int get hashCode {
    return Object.hash(runtimeType,outfit,variant,source);
}

@override
String toString() {
    return 'FeedEntry(outfit: $outfit, variant: $variant, source: $source)';
}


}

/// @nodoc
abstract mixin class _$FeedEntryCopyWith<$Res> implements $FeedEntryCopyWith<$Res> {
  factory _$FeedEntryCopyWith(_FeedEntry value, $Res Function(_FeedEntry) _then) = __$FeedEntryCopyWithImpl;
@override @useResult
$Res call({
 Outfit outfit, GridVariant variant, FeedSource? source
});


@override $OutfitCopyWith<$Res> get outfit;

}
/// @nodoc
class __$FeedEntryCopyWithImpl<$Res>
    implements _$FeedEntryCopyWith<$Res> {
  __$FeedEntryCopyWithImpl(this._self, this._then);

  final _FeedEntry _self;
  final $Res Function(_FeedEntry) _then;

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfit = null,Object? variant = null,Object? source = freezed,}) {
  return _then(_FeedEntry(
outfit: null == outfit ? _self.outfit : outfit // ignore: cast_nullable_to_non_nullable
as Outfit,variant: null == variant ? _self.variant : variant // ignore: cast_nullable_to_non_nullable
as GridVariant,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as FeedSource?,
  ));
}

/// Create a copy of FeedEntry
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitCopyWith<$Res> get outfit {
  
  return $OutfitCopyWith<$Res>(_self.outfit, (value) {
    return _then(_self.copyWith(outfit: value));
  });
}
}

// dart format on
