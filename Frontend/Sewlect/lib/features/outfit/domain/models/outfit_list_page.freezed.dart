// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_list_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutfitListPage {

 List<Outfit> get outfits; int get pageIndex; int get totalCount; bool get hasMore;
/// Create a copy of OutfitListPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitListPageCopyWith<OutfitListPage> get copyWith => _$OutfitListPageCopyWithImpl<OutfitListPage>(this as OutfitListPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutfitListPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitListPage&&const DeepCollectionEquality().equals(other.outfits, _this.outfits)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as OutfitListPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.outfits),_this.pageIndex,_this.totalCount,_this.hasMore);
}

@override
String toString() {
  final _this = this as OutfitListPage;
  return 'OutfitListPage(outfits: ${_this.outfits}, pageIndex: ${_this.pageIndex}, totalCount: ${_this.totalCount}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $OutfitListPageCopyWith<$Res>  {
  factory $OutfitListPageCopyWith(OutfitListPage value, $Res Function(OutfitListPage) _then) = _$OutfitListPageCopyWithImpl;
@useResult
$Res call({
 List<Outfit> outfits, int pageIndex, int totalCount, bool hasMore
});




}
/// @nodoc
class _$OutfitListPageCopyWithImpl<$Res>
    implements $OutfitListPageCopyWith<$Res> {
  _$OutfitListPageCopyWithImpl(this._self, this._then);

  final OutfitListPage _self;
  final $Res Function(OutfitListPage) _then;

/// Create a copy of OutfitListPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfits = null,Object? pageIndex = null,Object? totalCount = null,Object? hasMore = null,}) {
  return _then(OutfitListPage(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [OutfitListPage].
extension OutfitListPagePatterns on OutfitListPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitListPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitListPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitListPage value)  $default,){
final _that = this;
switch (_that) {
case _OutfitListPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitListPage value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitListPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Outfit> outfits,  int pageIndex,  int totalCount,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitListPage() when $default != null:
return $default(_that.outfits,_that.pageIndex,_that.totalCount,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Outfit> outfits,  int pageIndex,  int totalCount,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _OutfitListPage():
return $default(_that.outfits,_that.pageIndex,_that.totalCount,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Outfit> outfits,  int pageIndex,  int totalCount,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _OutfitListPage() when $default != null:
return $default(_that.outfits,_that.pageIndex,_that.totalCount,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _OutfitListPage implements OutfitListPage {
  const _OutfitListPage({required  List<Outfit> outfits, required this.pageIndex, required this.totalCount, required this.hasMore}): _outfits = outfits;
  

 final  List<Outfit> _outfits;
@override List<Outfit> get outfits {
  if (_outfits is EqualUnmodifiableListView) return _outfits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outfits);
}

@override final  int pageIndex;
@override final  int totalCount;
@override final  bool hasMore;

/// Create a copy of OutfitListPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitListPageCopyWith<_OutfitListPage> get copyWith => __$OutfitListPageCopyWithImpl<_OutfitListPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitListPage&&const DeepCollectionEquality().equals(other.outfits, _outfits)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_outfits),pageIndex,totalCount,hasMore);
}

@override
String toString() {
    return 'OutfitListPage(outfits: $outfits, pageIndex: $pageIndex, totalCount: $totalCount, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$OutfitListPageCopyWith<$Res> implements $OutfitListPageCopyWith<$Res> {
  factory _$OutfitListPageCopyWith(_OutfitListPage value, $Res Function(_OutfitListPage) _then) = __$OutfitListPageCopyWithImpl;
@override @useResult
$Res call({
 List<Outfit> outfits, int pageIndex, int totalCount, bool hasMore
});




}
/// @nodoc
class __$OutfitListPageCopyWithImpl<$Res>
    implements _$OutfitListPageCopyWith<$Res> {
  __$OutfitListPageCopyWithImpl(this._self, this._then);

  final _OutfitListPage _self;
  final $Res Function(_OutfitListPage) _then;

/// Create a copy of OutfitListPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfits = null,Object? pageIndex = null,Object? totalCount = null,Object? hasMore = null,}) {
  return _then(_OutfitListPage(
outfits: null == outfits ? _self._outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
