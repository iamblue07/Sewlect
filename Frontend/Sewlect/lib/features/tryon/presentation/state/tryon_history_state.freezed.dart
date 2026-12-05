// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_history_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonHistoryState {

 List<TryonListPage> get pages; bool get loadingMore; AppFailure? get loadMoreFailure;
/// Create a copy of TryonHistoryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonHistoryStateCopyWith<TryonHistoryState> get copyWith => _$TryonHistoryStateCopyWithImpl<TryonHistoryState>(this as TryonHistoryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonHistoryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonHistoryState&&const DeepCollectionEquality().equals(other.pages, _this.pages)&&(identical(other.loadingMore, _this.loadingMore) || other.loadingMore == _this.loadingMore)&&(identical(other.loadMoreFailure, _this.loadMoreFailure) || other.loadMoreFailure == _this.loadMoreFailure));
}


@override
int get hashCode {
  final _this = this as TryonHistoryState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.pages),_this.loadingMore,_this.loadMoreFailure);
}

@override
String toString() {
  final _this = this as TryonHistoryState;
  return 'TryonHistoryState(pages: ${_this.pages}, loadingMore: ${_this.loadingMore}, loadMoreFailure: ${_this.loadMoreFailure})';
}


}

/// @nodoc
abstract mixin class $TryonHistoryStateCopyWith<$Res>  {
  factory $TryonHistoryStateCopyWith(TryonHistoryState value, $Res Function(TryonHistoryState) _then) = _$TryonHistoryStateCopyWithImpl;
@useResult
$Res call({
 List<TryonListPage> pages, bool loadingMore, AppFailure? loadMoreFailure
});


$AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class _$TryonHistoryStateCopyWithImpl<$Res>
    implements $TryonHistoryStateCopyWith<$Res> {
  _$TryonHistoryStateCopyWithImpl(this._self, this._then);

  final TryonHistoryState _self;
  final $Res Function(TryonHistoryState) _then;

/// Create a copy of TryonHistoryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pages = null,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(TryonHistoryState(
pages: null == pages ? _self.pages : pages // ignore: cast_nullable_to_non_nullable
as List<TryonListPage>,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of TryonHistoryState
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


/// Adds pattern-matching-related methods to [TryonHistoryState].
extension TryonHistoryStatePatterns on TryonHistoryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonHistoryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonHistoryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonHistoryState value)  $default,){
final _that = this;
switch (_that) {
case _TryonHistoryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonHistoryState value)?  $default,){
final _that = this;
switch (_that) {
case _TryonHistoryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<TryonListPage> pages,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonHistoryState() when $default != null:
return $default(_that.pages,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<TryonListPage> pages,  bool loadingMore,  AppFailure? loadMoreFailure)  $default,) {final _that = this;
switch (_that) {
case _TryonHistoryState():
return $default(_that.pages,_that.loadingMore,_that.loadMoreFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<TryonListPage> pages,  bool loadingMore,  AppFailure? loadMoreFailure)?  $default,) {final _that = this;
switch (_that) {
case _TryonHistoryState() when $default != null:
return $default(_that.pages,_that.loadingMore,_that.loadMoreFailure);case _:
  return null;

}
}

}

/// @nodoc


class _TryonHistoryState extends TryonHistoryState {
  const _TryonHistoryState({ List<TryonListPage> pages = const <TryonListPage>[], this.loadingMore = false, this.loadMoreFailure}): _pages = pages,super._();
  

 final  List<TryonListPage> _pages;
@override@JsonKey() List<TryonListPage> get pages {
  if (_pages is EqualUnmodifiableListView) return _pages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_pages);
}

@override@JsonKey() final  bool loadingMore;
@override final  AppFailure? loadMoreFailure;

/// Create a copy of TryonHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonHistoryStateCopyWith<_TryonHistoryState> get copyWith => __$TryonHistoryStateCopyWithImpl<_TryonHistoryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonHistoryState&&const DeepCollectionEquality().equals(other.pages, _pages)&&(identical(other.loadingMore, loadingMore) || other.loadingMore == loadingMore)&&(identical(other.loadMoreFailure, loadMoreFailure) || other.loadMoreFailure == loadMoreFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_pages),loadingMore,loadMoreFailure);
}

@override
String toString() {
    return 'TryonHistoryState(pages: $pages, loadingMore: $loadingMore, loadMoreFailure: $loadMoreFailure)';
}


}

/// @nodoc
abstract mixin class _$TryonHistoryStateCopyWith<$Res> implements $TryonHistoryStateCopyWith<$Res> {
  factory _$TryonHistoryStateCopyWith(_TryonHistoryState value, $Res Function(_TryonHistoryState) _then) = __$TryonHistoryStateCopyWithImpl;
@override @useResult
$Res call({
 List<TryonListPage> pages, bool loadingMore, AppFailure? loadMoreFailure
});


@override $AppFailureCopyWith<$Res>? get loadMoreFailure;

}
/// @nodoc
class __$TryonHistoryStateCopyWithImpl<$Res>
    implements _$TryonHistoryStateCopyWith<$Res> {
  __$TryonHistoryStateCopyWithImpl(this._self, this._then);

  final _TryonHistoryState _self;
  final $Res Function(_TryonHistoryState) _then;

/// Create a copy of TryonHistoryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pages = null,Object? loadingMore = null,Object? loadMoreFailure = freezed,}) {
  return _then(_TryonHistoryState(
pages: null == pages ? _self._pages : pages // ignore: cast_nullable_to_non_nullable
as List<TryonListPage>,loadingMore: null == loadingMore ? _self.loadingMore : loadingMore // ignore: cast_nullable_to_non_nullable
as bool,loadMoreFailure: freezed == loadMoreFailure ? _self.loadMoreFailure : loadMoreFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of TryonHistoryState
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
