// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_list_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SavedListState {

 List<Outfit> get outfits; int get totalCount; int? get nextPage; bool get loadingMore; AppFailure? get loadMoreFailure; bool get stale;
/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedListStateCopyWith<SavedListState> get copyWith => _$SavedListStateCopyWithImpl<SavedListState>(this as SavedListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedListState&&const DeepCollectionEquality().equals(other.outfits, _this.outfits)&&(identical(other.totalCount, _this.totalCount) || other.totalCount == _this.totalCount)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure)&&(identical(other.stale, _this.stale) || other.stale == _this.stale));
}


@override
int get hashCode {
  final _this = this as SavedListState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.outfits),_this.totalCount,_this.nextPage,_this.loadingMore,_this.loadMoreFailure,_this.stale);
}

@override
String toString() {
  final _this = this as SavedListState;
  return 'SavedListState(outfits: ${_this.outfits}, totalCount: ${_this.totalCount}, nextPage: ${_this.nextPage}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure}, stale: ${_this.stale})';
}


}

/// @nodoc
abstract mixin class $SavedListStateCopyWith<$Res>  {
  factory $SavedListStateCopyWith(SavedListState value, $Res Function(SavedListState) _then) = _$SavedListStateCopyWithImpl;
@useResult
$Res call({
 List<Outfit> outfits, int totalCount, int? nextPage, bool loadingMore, AppFailure? loadMoreFailure, bool stale
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$SavedListStateCopyWithImpl<$Res>
    implements $SavedListStateCopyWith<$Res> {
  _$SavedListStateCopyWithImpl(this._self, this._then);

  final SavedListState _self;
  final $Res Function(SavedListState) _then;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfits = null,Object? totalCount = null,Object? nextPage = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,Object? stale = null,}) {
  return _then(SavedListState(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SavedListState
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


/// Adds pattern-matching-related methods to [SavedListState].
extension SavedListStatePatterns on SavedListState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedListState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedListState value)  $default,){
final _that = this;
switch (_that) {
case _SavedListState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedListState value)?  $default,){
final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<Outfit> outfits,  int totalCount,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure,  bool stale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
return $default(_that.outfits,_that.totalCount,_that.nextPage,_that.loadingMore,_that.loadMoreFailure,_that.stale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<Outfit> outfits,  int totalCount,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure,  bool stale)  $default,) {final _that = this;
switch (_that) {
case _SavedListState():
return $default(_that.outfits,_that.totalCount,_that.nextPage,_that.loadingMore,_that.loadMoreFailure,_that.stale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<Outfit> outfits,  int totalCount,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure,  bool stale)?  $default,) {final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
return $default(_that.outfits,_that.totalCount,_that.nextPage,_that.loadingMore,_that.loadMoreFailure,_that.stale);case _:
  return null;

}
}

}

/// @nodoc


class _SavedListState extends SavedListState {
  const _SavedListState({required  List<Outfit> outfits, required this.totalCount, this.nextPage, this.loadingMore = false, this.loadMoreFailure, this.stale = false}): _outfits = outfits,super._();
  

 final  List<Outfit> _outfits;
@override List<Outfit> get outfits {
  if (_outfits is EqualUnmodifiableListView) return _outfits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outfits);
}

@override final  int totalCount;
@override final  int? nextPage;
@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;
@override@JsonKey() final  bool stale;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedListStateCopyWith<_SavedListState> get copyWith => __$SavedListStateCopyWithImpl<_SavedListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedListState&&const DeepCollectionEquality().equals(other.outfits, _outfits)&&(identical(other.totalCount, totalCount) || other.totalCount == totalCount)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure)&&(identical(other.stale, stale) || other.stale == stale));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_outfits),totalCount,nextPage,loadingMore,loadMoreFailure,stale);
}

@override
String toString() {
    return 'SavedListState(outfits: $outfits, totalCount: $totalCount, nextPage: $nextPage, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure, stale: $stale)';
}


}

/// @nodoc
abstract mixin class _$SavedListStateCopyWith<$Res> implements $SavedListStateCopyWith<$Res> {
  factory _$SavedListStateCopyWith(_SavedListState value, $Res Function(_SavedListState) _then) = __$SavedListStateCopyWithImpl;
@override @useResult
$Res call({
 List<Outfit> outfits, int totalCount, int? nextPage, bool loadingMore, AppFailure? loadMoreFailure, bool stale
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$SavedListStateCopyWithImpl<$Res>
    implements _$SavedListStateCopyWith<$Res> {
  __$SavedListStateCopyWithImpl(this._self, this._then);

  final _SavedListState _self;
  final $Res Function(_SavedListState) _then;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfits = null,Object? totalCount = null,Object? nextPage = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,Object? stale = null,}) {
  return _then(_SavedListState(
outfits: null == outfits ? _self._outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,totalCount: null == totalCount ? _self.totalCount : totalCount // ignore: cast_nullable_to_non_nullable
as int,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SavedListState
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
