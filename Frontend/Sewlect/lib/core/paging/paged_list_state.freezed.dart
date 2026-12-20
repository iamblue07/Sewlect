// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'paged_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PagedListState<T> {

 List<T> get items; int get totalCount;/// The page to load next, or null at the end of the list.
 int? get nextPage; bool get loadingMore; AppFailure? get loadMoreFailure;
/// Create a copy of PagedListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<T, PagedListState<T>> get copyWith => _$PagedListStateCopyWithImpl<T, PagedListState<T>>(this as PagedListState<T>, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PagedListState<T>;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PagedListState<T>&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure));
}


@override
int get hashCode {
  final _this = this as PagedListState<T>;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.totalCount,_this.nextPage,_this.loadingMore,_this.loadMoreFailure);
}

@override
String toString() {
  final _this = this as PagedListState<T>;
  return 'PagedListState<$T>(items: ${_this.items}, totalCount: ${_this.totalCount}, nextPage: ${_this.nextPage}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure})';
}


}

/// @nodoc
abstract mixin class $PagedListStateCopyWith<T,$Res>  {
  factory $PagedListStateCopyWith(PagedListState<T> value, $Res Function(PagedListState<T>) _then) = _$PagedListStateCopyWithImpl;
@useResult
$Res call({
 List<T> items, int totalCount, int? nextPage, bool loadingMore, AppFailure? loadMoreFailure
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$PagedListStateCopyWithImpl<T,$Res>
    implements $PagedListStateCopyWith<T, $Res> {
  _$PagedListStateCopyWithImpl(this._self, this._then);

  final PagedListState<T> _self;
  final $Res Function(PagedListState<T>) _then;

/// Create a copy of PagedListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? totalCount = null,Object? nextPage = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(PagedListState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<T>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of PagedListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get loadMoreFailure {
    if (_self.loadMoreFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.loadMoreFailure!, (value) {
    return _then(_self.copyWith(loadMoreFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [PagedListState].
extension PagedListStatePatterns<T> on PagedListState<T> {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PagedListState<T> value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PagedListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PagedListState<T> value)  $default,){
final _that = this;
switch (_that) {
case _PagedListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PagedListState<T> value)?  $default,){
final _that = this;
switch (_that) {
case _PagedListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<T> items,  int totalCount,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PagedListState() when $default != null:
return $default(_that.items,_that.totalCount,_that.nextPage,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<T> items,  int totalCount,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure)  $default,) {final _that = this;
switch (_that) {
case _PagedListState():
return $default(_that.items,_that.totalCount,_that.nextPage,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<T> items,  int totalCount,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,) {final _that = this;
switch (_that) {
case _PagedListState() when $default != null:
return $default(_that.items,_that.totalCount,_that.nextPage,_that.loadingMore,_that.loadMoreFailure);case _:
  return null;

}
}

}

/// @nodoc


class _PagedListState<T> extends PagedListState<T> {
  const _PagedListState({required  List<T> items, required this.totalCount, this.nextPage, this.loadingMore = false, this.loadMoreFailure}): _items = items,super._();
  

 final  List<T> _items;
@override List<T> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int totalCount;
/// The page to load next, or null at the end of the list.
@override final  int? nextPage;
@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;

/// Create a copy of PagedListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PagedListStateCopyWith<T, _PagedListState<T>> get copyWith => __$PagedListStateCopyWithImpl<T, _PagedListState<T>>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PagedListState<T>&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),totalCount,nextPage,loadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'PagedListState<$T>(items: $items, totalCount: $totalCount, nextPage: $nextPage, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class _$PagedListStateCopyWith<T,$Res> implements $PagedListStateCopyWith<T, $Res> {
  factory _$PagedListStateCopyWith(_PagedListState<T> value, $Res Function(_PagedListState<T>) _then) = __$PagedListStateCopyWithImpl;
@override @useResult
$Res call({
 List<T> items, int totalCount, int? nextPage, bool loadingMore, AppFailure? loadMoreFailure
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$PagedListStateCopyWithImpl<T,$Res>
    implements _$PagedListStateCopyWith<T, $Res> {
  __$PagedListStateCopyWithImpl(this._self, this._then);

  final _PagedListState<T> _self;
  final $Res Function(_PagedListState<T>) _then;

/// Create a copy of PagedListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? totalCount = null,Object? nextPage = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(_PagedListState<T>(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<T>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of PagedListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get loadMoreFailure {
    if (_self.loadMoreFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.loadMoreFailure!, (value) {
    return _then(_self.copyWith(loadMoreFailure: value));
  });
}
}

// dart format on
