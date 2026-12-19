// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_search_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedSearchResult {

 List<Outfit> get outfits; bool get fallback;/// The rules the search bent, which the results say so. Empty for almost
/// every search.
 Set<RelaxedRule> get relaxedRules;
/// Create a copy of FeedSearchResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedSearchResultCopyWith<FeedSearchResult> get copyWith => _$FeedSearchResultCopyWithImpl<FeedSearchResult>(this as FeedSearchResult, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedSearchResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedSearchResult&&const DeepCollectionEquality().equals(other.outfits, _this.outfits)&&(identical(other.fallback, _this.fallback) || other.fallback == _this.fallback)&&const DeepCollectionEquality().equals(other.relaxedRules, _this.relaxedRules));
}


@override
int get hashCode {
  final _this = this as FeedSearchResult;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.outfits),_this.fallback,const DeepCollectionEquality().hash(_this.relaxedRules));
}

@override
String toString() {
  final _this = this as FeedSearchResult;
  return 'FeedSearchResult(outfits: ${_this.outfits}, fallback: ${_this.fallback}, relaxedRules: ${_this.relaxedRules})';
}


}

/// @nodoc
abstract mixin class $FeedSearchResultCopyWith<$Res>  {
  factory $FeedSearchResultCopyWith(FeedSearchResult value, $Res Function(FeedSearchResult) _then) = _$FeedSearchResultCopyWithImpl;
@useResult
$Res call({
 List<Outfit> outfits, bool fallback, Set<RelaxedRule> relaxedRules
});




}
/// @nodoc
class _$FeedSearchResultCopyWithImpl<$Res>
    implements $FeedSearchResultCopyWith<$Res> {
  _$FeedSearchResultCopyWithImpl(this._self, this._then);

  final FeedSearchResult _self;
  final $Res Function(FeedSearchResult) _then;

/// Create a copy of FeedSearchResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfits = null,Object? fallback = null,Object? relaxedRules = null,}) {
  return _then(FeedSearchResult(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as bool,relaxedRules: null == relaxedRules ? _self.relaxedRules : relaxedRules // ignore: cast_nullable_to_non_nullable
as Set<RelaxedRule>,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedSearchResult].
extension FeedSearchResultPatterns on FeedSearchResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedSearchResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedSearchResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedSearchResult value)  $default,){
final _that = this;
switch (_that) {
case _FeedSearchResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedSearchResult value)?  $default,){
final _that = this;
switch (_that) {
case _FeedSearchResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Outfit> outfits,  bool fallback,  Set<RelaxedRule> relaxedRules)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedSearchResult() when $default != null:
return $default(_that.outfits,_that.fallback,_that.relaxedRules);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Outfit> outfits,  bool fallback,  Set<RelaxedRule> relaxedRules)  $default,) {final _that = this;
switch (_that) {
case _FeedSearchResult():
return $default(_that.outfits,_that.fallback,_that.relaxedRules);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Outfit> outfits,  bool fallback,  Set<RelaxedRule> relaxedRules)?  $default,) {final _that = this;
switch (_that) {
case _FeedSearchResult() when $default != null:
return $default(_that.outfits,_that.fallback,_that.relaxedRules);case _:
  return null;

}
}

}

/// @nodoc


class _FeedSearchResult implements FeedSearchResult {
  const _FeedSearchResult({required  List<Outfit> outfits, required this.fallback,  Set<RelaxedRule> relaxedRules = const <RelaxedRule>{}}): _outfits = outfits,_relaxedRules = relaxedRules;
  

 final  List<Outfit> _outfits;
@override List<Outfit> get outfits {
  if (_outfits is EqualUnmodifiableListView) return _outfits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outfits);
}

@override final  bool fallback;
/// The rules the search bent, which the results say so. Empty for almost
/// every search.
 final  Set<RelaxedRule> _relaxedRules;
/// The rules the search bent, which the results say so. Empty for almost
/// every search.
@override@JsonKey() Set<RelaxedRule> get relaxedRules {
  if (_relaxedRules is EqualUnmodifiableSetView) return _relaxedRules;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_relaxedRules);
}


/// Create a copy of FeedSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedSearchResultCopyWith<_FeedSearchResult> get copyWith => __$FeedSearchResultCopyWithImpl<_FeedSearchResult>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedSearchResult&&const DeepCollectionEquality().equals(other.outfits, _outfits)&&(identical(other.fallback, fallback) || other.fallback == fallback)&&const DeepCollectionEquality().equals(other.relaxedRules, _relaxedRules));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_outfits),fallback,const DeepCollectionEquality().hash(_relaxedRules));
}

@override
String toString() {
    return 'FeedSearchResult(outfits: $outfits, fallback: $fallback, relaxedRules: $relaxedRules)';
}


}

/// @nodoc
abstract mixin class _$FeedSearchResultCopyWith<$Res> implements $FeedSearchResultCopyWith<$Res> {
  factory _$FeedSearchResultCopyWith(_FeedSearchResult value, $Res Function(_FeedSearchResult) _then) = __$FeedSearchResultCopyWithImpl;
@override @useResult
$Res call({
 List<Outfit> outfits, bool fallback, Set<RelaxedRule> relaxedRules
});




}
/// @nodoc
class __$FeedSearchResultCopyWithImpl<$Res>
    implements _$FeedSearchResultCopyWith<$Res> {
  __$FeedSearchResultCopyWithImpl(this._self, this._then);

  final _FeedSearchResult _self;
  final $Res Function(_FeedSearchResult) _then;

/// Create a copy of FeedSearchResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfits = null,Object? fallback = null,Object? relaxedRules = null,}) {
  return _then(_FeedSearchResult(
outfits: null == outfits ? _self._outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,fallback: null == fallback ? _self.fallback : fallback // ignore: cast_nullable_to_non_nullable
as bool,relaxedRules: null == relaxedRules ? _self._relaxedRules : relaxedRules // ignore: cast_nullable_to_non_nullable
as Set<RelaxedRule>,
  ));
}


}

// dart format on
