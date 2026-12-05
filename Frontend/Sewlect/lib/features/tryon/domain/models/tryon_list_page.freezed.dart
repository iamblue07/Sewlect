// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_list_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonListPage {

 List<TryonSummary> get items; int get totalCount; int get pageIndex; bool get hasMore;
/// Create a copy of TryonListPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonListPageCopyWith<TryonListPage> get copyWith => _$TryonListPageCopyWithImpl<TryonListPage>(this as TryonListPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonListPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonListPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as TryonListPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.totalCount,_this.pageIndex,_this.hasMore);
}

@override
String toString() {
  final _this = this as TryonListPage;
  return 'TryonListPage(items: ${_this.items}, totalCount: ${_this.totalCount}, pageIndex: ${_this.pageIndex}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $TryonListPageCopyWith<$Res>  {
  factory $TryonListPageCopyWith(TryonListPage value, $Res Function(TryonListPage) _then) = _$TryonListPageCopyWithImpl;
@useResult
$Res call({
 List<TryonSummary> items, int totalCount, int pageIndex, bool hasMore
});




}
/// @nodoc
class _$TryonListPageCopyWithImpl<$Res>
    implements $TryonListPageCopyWith<$Res> {
  _$TryonListPageCopyWithImpl(this._self, this._then);

  final TryonListPage _self;
  final $Res Function(TryonListPage) _then;

/// Create a copy of TryonListPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalCount = null,Object? pageIndex = null,Object? hasMore = null,}) {
  return _then(TryonListPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<TryonSummary>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TryonListPage].
extension TryonListPagePatterns on TryonListPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonListPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonListPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonListPage value)  $default,){
final _that = this;
switch (_that) {
case _TryonListPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonListPage value)?  $default,){
final _that = this;
switch (_that) {
case _TryonListPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TryonSummary> items,  int totalCount,  int pageIndex,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonListPage() when $default != null:
return $default(_that.items,_that.totalCount,_that.pageIndex,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TryonSummary> items,  int totalCount,  int pageIndex,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _TryonListPage():
return $default(_that.items,_that.totalCount,_that.pageIndex,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TryonSummary> items,  int totalCount,  int pageIndex,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _TryonListPage() when $default != null:
return $default(_that.items,_that.totalCount,_that.pageIndex,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _TryonListPage implements TryonListPage {
  const _TryonListPage({required  List<TryonSummary> items, required this.totalCount, required this.pageIndex, required this.hasMore}): _items = items;
  

 final  List<TryonSummary> _items;
@override List<TryonSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int totalCount;
@override final  int pageIndex;
@override final  bool hasMore;

/// Create a copy of TryonListPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonListPageCopyWith<_TryonListPage> get copyWith => __$TryonListPageCopyWithImpl<_TryonListPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonListPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,pageIndex,hasMore);
}

@override
String toString() {
    return 'TryonListPage(items: $items, totalCount: $totalCount, pageIndex: $pageIndex, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$TryonListPageCopyWith<$Res> implements $TryonListPageCopyWith<$Res> {
  factory _$TryonListPageCopyWith(_TryonListPage value, $Res Function(_TryonListPage) _then) = __$TryonListPageCopyWithImpl;
@override @useResult
$Res call({
 List<TryonSummary> items, int totalCount, int pageIndex, bool hasMore
});




}
/// @nodoc
class __$TryonListPageCopyWithImpl<$Res>
    implements _$TryonListPageCopyWith<$Res> {
  __$TryonListPageCopyWithImpl(this._self, this._then);

  final _TryonListPage _self;
  final $Res Function(_TryonListPage) _then;

/// Create a copy of TryonListPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? pageIndex = null,Object? hasMore = null,}) {
  return _then(_TryonListPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<TryonSummary>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
