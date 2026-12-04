// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StylistHistoryState {

 List<ConversationSummary> get items; int? get nextPage; bool get loadingMore; AppFailure? get loadMoreFailure;
/// Create a copy of StylistHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistHistoryStateCopyWith<StylistHistoryState> get copyWith => _$StylistHistoryStateCopyWithImpl<StylistHistoryState>(this as StylistHistoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StylistHistoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistHistoryState&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure));
}


@override
int get hashCode {
  final _this = this as StylistHistoryState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextPage,_this.loadingMore,_this.loadMoreFailure);
}

@override
String toString() {
  final _this = this as StylistHistoryState;
  return 'StylistHistoryState(items: ${_this.items}, nextPage: ${_this.nextPage}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure})';
}


}

/// @nodoc
abstract mixin class $StylistHistoryStateCopyWith<$Res>  {
  factory $StylistHistoryStateCopyWith(StylistHistoryState value, $Res Function(StylistHistoryState) _then) = _$StylistHistoryStateCopyWithImpl;
@useResult
$Res call({
 List<ConversationSummary> items, int? nextPage, bool loadingMore, AppFailure? loadMoreFailure
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$StylistHistoryStateCopyWithImpl<$Res>
    implements $StylistHistoryStateCopyWith<$Res> {
  _$StylistHistoryStateCopyWithImpl(this._self, this._then);

  final StylistHistoryState _self;
  final $Res Function(StylistHistoryState) _then;

/// Create a copy of StylistHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextPage = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(StylistHistoryState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ConversationSummary>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of StylistHistoryState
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


/// Adds pattern-matching-related methods to [StylistHistoryState].
extension StylistHistoryStatePatterns on StylistHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistHistoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistHistoryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistHistoryState value)  $default,){
final _that = this;
switch (_that) {
case _StylistHistoryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistHistoryState value)?  $default,){
final _that = this;
switch (_that) {
case _StylistHistoryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ConversationSummary> items,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistHistoryState() when $default != null:
return $default(_that.items,_that.nextPage,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ConversationSummary> items,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure)  $default,) {final _that = this;
switch (_that) {
case _StylistHistoryState():
return $default(_that.items,_that.nextPage,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ConversationSummary> items,  int? nextPage,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,) {final _that = this;
switch (_that) {
case _StylistHistoryState() when $default != null:
return $default(_that.items,_that.nextPage,_that.loadingMore,_that.loadMoreFailure);case _:
  return null;

}
}

}

/// @nodoc


class _StylistHistoryState implements StylistHistoryState {
  const _StylistHistoryState({required  List<ConversationSummary> items, this.nextPage, this.loadingMore = false, this.loadMoreFailure}): _items = items;
  

 final  List<ConversationSummary> _items;
@override List<ConversationSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int? nextPage;
@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;

/// Create a copy of StylistHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistHistoryStateCopyWith<_StylistHistoryState> get copyWith => __$StylistHistoryStateCopyWithImpl<_StylistHistoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistHistoryState&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextPage,loadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'StylistHistoryState(items: $items, nextPage: $nextPage, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class _$StylistHistoryStateCopyWith<$Res> implements $StylistHistoryStateCopyWith<$Res> {
  factory _$StylistHistoryStateCopyWith(_StylistHistoryState value, $Res Function(_StylistHistoryState) _then) = __$StylistHistoryStateCopyWithImpl;
@override @useResult
$Res call({
 List<ConversationSummary> items, int? nextPage, bool loadingMore, AppFailure? loadMoreFailure
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$StylistHistoryStateCopyWithImpl<$Res>
    implements _$StylistHistoryStateCopyWith<$Res> {
  __$StylistHistoryStateCopyWithImpl(this._self, this._then);

  final _StylistHistoryState _self;
  final $Res Function(_StylistHistoryState) _then;

/// Create a copy of StylistHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextPage = freezed,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(_StylistHistoryState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ConversationSummary>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of StylistHistoryState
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
