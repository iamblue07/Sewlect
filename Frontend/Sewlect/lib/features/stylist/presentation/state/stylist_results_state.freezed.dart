// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_results_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StylistResultsState {

 List<FeedEntry> get entries; String? get title; bool get forSomeoneElse;
/// Create a copy of StylistResultsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistResultsStateCopyWith<StylistResultsState> get copyWith => _$StylistResultsStateCopyWithImpl<StylistResultsState>(this as StylistResultsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StylistResultsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistResultsState&&const DeepCollectionEquality().equals(other.entries, _this.entries)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.forSomeoneElse, _this.forSomeoneElse) || other.forSomeoneElse == _this.forSomeoneElse));
}


@override
int get hashCode {
  final _this = this as StylistResultsState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.entries),_this.title,_this.forSomeoneElse);
}

@override
String toString() {
  final _this = this as StylistResultsState;
  return 'StylistResultsState(entries: ${_this.entries}, title: ${_this.title}, forSomeoneElse: ${_this.forSomeoneElse})';
}


}

/// @nodoc
abstract mixin class $StylistResultsStateCopyWith<$Res>  {
  factory $StylistResultsStateCopyWith(StylistResultsState value, $Res Function(StylistResultsState) _then) = _$StylistResultsStateCopyWithImpl;
@useResult
$Res call({
 List<FeedEntry> entries, String? title, bool forSomeoneElse
});




}
/// @nodoc
class _$StylistResultsStateCopyWithImpl<$Res>
    implements $StylistResultsStateCopyWith<$Res> {
  _$StylistResultsStateCopyWithImpl(this._self, this._then);

  final StylistResultsState _self;
  final $Res Function(StylistResultsState) _then;

/// Create a copy of StylistResultsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? entries = null,Object? title = freezed,Object? forSomeoneElse = null,}) {
  return _then(StylistResultsState(
entries: null == entries ? _self.entries : entries // ignore: cast_nullable_to_non_nullable
as List<FeedEntry>,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [StylistResultsState].
extension StylistResultsStatePatterns on StylistResultsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistResultsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistResultsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistResultsState value)  $default,){
final _that = this;
switch (_that) {
case _StylistResultsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistResultsState value)?  $default,){
final _that = this;
switch (_that) {
case _StylistResultsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FeedEntry> entries,  String? title,  bool forSomeoneElse)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistResultsState() when $default != null:
return $default(_that.entries,_that.title,_that.forSomeoneElse);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FeedEntry> entries,  String? title,  bool forSomeoneElse)  $default,) {final _that = this;
switch (_that) {
case _StylistResultsState():
return $default(_that.entries,_that.title,_that.forSomeoneElse);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FeedEntry> entries,  String? title,  bool forSomeoneElse)?  $default,) {final _that = this;
switch (_that) {
case _StylistResultsState() when $default != null:
return $default(_that.entries,_that.title,_that.forSomeoneElse);case _:
  return null;

}
}

}

/// @nodoc


class _StylistResultsState implements StylistResultsState {
  const _StylistResultsState({required  List<FeedEntry> entries, this.title, this.forSomeoneElse = false}): _entries = entries;
  

 final  List<FeedEntry> _entries;
@override List<FeedEntry> get entries {
  if (_entries is EqualUnmodifiableListView) return _entries;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_entries);
}

@override final  String? title;
@override@JsonKey() final  bool forSomeoneElse;

/// Create a copy of StylistResultsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistResultsStateCopyWith<_StylistResultsState> get copyWith => __$StylistResultsStateCopyWithImpl<_StylistResultsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistResultsState&&const DeepCollectionEquality().equals(other.entries, _entries)&&(identical(other.title, title) || other.title == title)&&(identical(other.forSomeoneElse, forSomeoneElse) || other.forSomeoneElse == forSomeoneElse));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_entries),title,forSomeoneElse);
}

@override
String toString() {
    return 'StylistResultsState(entries: $entries, title: $title, forSomeoneElse: $forSomeoneElse)';
}


}

/// @nodoc
abstract mixin class _$StylistResultsStateCopyWith<$Res> implements $StylistResultsStateCopyWith<$Res> {
  factory _$StylistResultsStateCopyWith(_StylistResultsState value, $Res Function(_StylistResultsState) _then) = __$StylistResultsStateCopyWithImpl;
@override @useResult
$Res call({
 List<FeedEntry> entries, String? title, bool forSomeoneElse
});




}
/// @nodoc
class __$StylistResultsStateCopyWithImpl<$Res>
    implements _$StylistResultsStateCopyWith<$Res> {
  __$StylistResultsStateCopyWithImpl(this._self, this._then);

  final _StylistResultsState _self;
  final $Res Function(_StylistResultsState) _then;

/// Create a copy of StylistResultsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? entries = null,Object? title = freezed,Object? forSomeoneElse = null,}) {
  return _then(_StylistResultsState(
entries: null == entries ? _self._entries : entries // ignore: cast_nullable_to_non_nullable
as List<FeedEntry>,title: freezed == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String?,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
