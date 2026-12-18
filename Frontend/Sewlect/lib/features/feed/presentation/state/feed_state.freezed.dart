// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedState {

 List<FeedEntry> get entries;/// Null means the server had nothing at the last look, not that the feed
/// is over: the next page then starts from the front again.
 String? get nextCursor; bool get loadingMore; AppFailure? get loadMoreFailure;/// The server produced nothing new. Scrolling stops asking until the
/// person looks again, pulls to refresh or comes back after a while.
 bool get exhausted; DateTime? get exhaustedAt;/// The end came back after the person looked again.
 bool get exhaustedAfterLookingAgain;
/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedStateCopyWith<FeedState> get copyWith => _$FeedStateCopyWithImpl<FeedState>(this as FeedState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedState&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure)&&(identical(other.exhausted, _this.exhausted) || other.exhausted == _this.exhausted)&&(identical(other.exhaustedAt, _this.exhaustedAt) || other.exhaustedAt == _this.exhaustedAt)&&(identical(other.exhaustedAfterLookingAgain, _this.exhaustedAfterLookingAgain) || other.exhaustedAfterLookingAgain == _this.exhaustedAfterLookingAgain));
}


@override
int get hashCode {
  final _this = this as FeedState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.nextCursor,_this.loadingMore,_this.loadMoreFailure,_this.exhausted,_this.exhaustedAt,_this.exhaustedAfterLookingAgain);
}

@override
String toString() {
  final _this = this as FeedState;
  return 'FeedState(entries: ${_this.entries}, nextCursor: ${_this.nextCursor}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure}, exhausted: ${_this.exhausted}, exhaustedAt: ${_this.exhaustedAt}, exhaustedAfterLookingAgain: ${_this.exhaustedAfterLookingAgain})';
}


}

/// @nodoc
abstract mixin class $FeedStateCopyWith<$Res>  {
  factory $FeedStateCopyWith(FeedState value, $Res Function(FeedState) _then) = _$FeedStateCopyWithImpl;
@useResult
$Res call({
 List<FeedEntry> entries, String? nextCursor, bool loadingMore, AppFailure? loadMoreFailure, bool exhausted, DateTime? exhaustedAt, bool exhaustedAfterLookingAgain
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$FeedStateCopyWithImpl<$Res>
    implements $FeedStateCopyWith<$Res> {
  _$FeedStateCopyWithImpl(this._self, this._then);

  final FeedState _self;
  final $Res Function(FeedState) _then;

/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,Object? exhausted = null,Object? exhaustedAt = freezed,Object? exhaustedAfterLookingAgain = null,}) {
  return _then(FeedState(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<FeedEntry>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,exhausted: null == exhausted ? _self.exhausted : exhausted // ignore: cast_nullable_to_non_nullable
as bool,exhaustedAt: freezed == exhaustedAt ? _self.exhaustedAt : exhaustedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exhaustedAfterLookingAgain: null == exhaustedAfterLookingAgain ? _self.exhaustedAfterLookingAgain : exhaustedAfterLookingAgain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of FeedState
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


/// Adds pattern-matching-related methods to [FeedState].
extension FeedStatePatterns on FeedState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedState value)  $default,){
final _that = this;
switch (_that) {
case _FeedState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedState value)?  $default,){
final _that = this;
switch (_that) {
case _FeedState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FeedEntry> entries,  String? nextCursor,  bool loadingMore,  AppFailure? loadMoreFailure,  bool exhausted,  DateTime? exhaustedAt,  bool exhaustedAfterLookingAgain)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedState() when $default != null:
return $default(_that.entries,_that.nextCursor,_that.loadingMore,_that.loadMoreFailure,_that.exhausted,_that.exhaustedAt,_that.exhaustedAfterLookingAgain);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FeedEntry> entries,  String? nextCursor,  bool loadingMore,  AppFailure? loadMoreFailure,  bool exhausted,  DateTime? exhaustedAt,  bool exhaustedAfterLookingAgain)  $default,) {final _that = this;
switch (_that) {
case _FeedState():
return $default(_that.entries,_that.nextCursor,_that.loadingMore,_that.loadMoreFailure,_that.exhausted,_that.exhaustedAt,_that.exhaustedAfterLookingAgain);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FeedEntry> entries,  String? nextCursor,  bool loadingMore,  AppFailure? loadMoreFailure,  bool exhausted,  DateTime? exhaustedAt,  bool exhaustedAfterLookingAgain)?  $default,) {final _that = this;
switch (_that) {
case _FeedState() when $default != null:
return $default(_that.entries,_that.nextCursor,_that.loadingMore,_that.loadMoreFailure,_that.exhausted,_that.exhaustedAt,_that.exhaustedAfterLookingAgain);case _:
  return null;

}
}

}

/// @nodoc


class _FeedState implements FeedState {
  const _FeedState({required  List<FeedEntry> entries, this.nextCursor, this.loadingMore = false, this.loadMoreFailure, this.exhausted = false, this.exhaustedAt, this.exhaustedAfterLookingAgain = false}): _entries = entries;
  

 final  List<FeedEntry> _entries;
@override List<FeedEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

/// Null means the server had nothing at the last look, not that the feed
/// is over: the next page then starts from the front again.
@override final  String? nextCursor;
@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;
/// The server produced nothing new. Scrolling stops asking until the
/// person looks again, pulls to refresh or comes back after a while.
@override@JsonKey() final  bool exhausted;
@override final  DateTime? exhaustedAt;
/// The end came back after the person looked again.
@override@JsonKey() final  bool exhaustedAfterLookingAgain;

/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedStateCopyWith<_FeedState> get copyWith => __$FeedStateCopyWithImpl<_FeedState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedState&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure)&&(identical(other.exhausted, exhausted) || other.exhausted == exhausted)&&(identical(other.exhaustedAt, exhaustedAt) || other.exhaustedAt == exhaustedAt)&&(identical(other.exhaustedAfterLookingAgain, exhaustedAfterLookingAgain) || other.exhaustedAfterLookingAgain == exhaustedAfterLookingAgain));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),nextCursor,loadingMore,loadMoreFailure,exhausted,exhaustedAt,exhaustedAfterLookingAgain);
}

@override
String toString() {
    return 'FeedState(entries: $entries, nextCursor: $nextCursor, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure, exhausted: $exhausted, exhaustedAt: $exhaustedAt, exhaustedAfterLookingAgain: $exhaustedAfterLookingAgain)';
}


}

/// @nodoc
abstract mixin class _$FeedStateCopyWith<$Res> implements $FeedStateCopyWith<$Res> {
  factory _$FeedStateCopyWith(_FeedState value, $Res Function(_FeedState) _then) = __$FeedStateCopyWithImpl;
@override @useResult
$Res call({
 List<FeedEntry> entries, String? nextCursor, bool loadingMore, AppFailure? loadMoreFailure, bool exhausted, DateTime? exhaustedAt, bool exhaustedAfterLookingAgain
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$FeedStateCopyWithImpl<$Res>
    implements _$FeedStateCopyWith<$Res> {
  __$FeedStateCopyWithImpl(this._self, this._then);

  final _FeedState _self;
  final $Res Function(_FeedState) _then;

/// Create a copy of FeedState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? nextCursor = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,Object? exhausted = null,Object? exhaustedAt = freezed,Object? exhaustedAfterLookingAgain = null,}) {
  return _then(_FeedState(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<FeedEntry>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,exhausted: null == exhausted ? _self.exhausted : exhausted // ignore: cast_nullable_to_non_nullable
as bool,exhaustedAt: freezed == exhaustedAt ? _self.exhaustedAt : exhaustedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,exhaustedAfterLookingAgain: null == exhaustedAfterLookingAgain ? _self.exhaustedAfterLookingAgain : exhaustedAfterLookingAgain // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of FeedState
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
