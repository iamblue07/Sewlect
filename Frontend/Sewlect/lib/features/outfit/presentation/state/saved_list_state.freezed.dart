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

 PagedListState<Outfit> get outfits;/// An outfit changed elsewhere, so the list is read again when shown.
 bool get stale;
/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedListStateCopyWith<SavedListState> get copyWith => _$SavedListStateCopyWithImpl<SavedListState>(this as SavedListState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SavedListState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedListState&&(identical(other.outfits, _this.outfits) || other.outfits == _this.outfits)&&(identical(other.stale, _this.stale) || other.stale == _this.stale));
}


@override
int get hashCode {
  final _this = this as SavedListState;
  return Object.hash(runtimeType,_this.outfits,_this.stale);
}

@override
String toString() {
  final _this = this as SavedListState;
  return 'SavedListState(outfits: ${_this.outfits}, stale: ${_this.stale})';
}


}

/// @nodoc
abstract mixin class $SavedListStateCopyWith<$Res>  {
  factory $SavedListStateCopyWith(SavedListState value, $Res Function(SavedListState) _then) = _$SavedListStateCopyWithImpl;
@useResult
$Res call({
 PagedListState<Outfit> outfits, bool stale
});


$PagedListStateCopyWith<Outfit, $Res> get outfits;

}
/// @nodoc
class _$SavedListStateCopyWithImpl<$Res>
    implements $SavedListStateCopyWith<$Res> {
  _$SavedListStateCopyWithImpl(this._self, this._then);

  final SavedListState _self;
  final $Res Function(SavedListState) _then;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? outfits = null,Object? stale = null,}) {
  return _then(SavedListState(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as PagedListState<Outfit>,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<Outfit, $Res> get outfits {
  
  return $PagedListStateCopyWith<Outfit, $Res>(_self.outfits, (value) {
    return _then(_self.copyWith(outfits: value));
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( PagedListState<Outfit> outfits,  bool stale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
return $default(_that.outfits,_that.stale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( PagedListState<Outfit> outfits,  bool stale)  $default,) {final _that = this;
switch (_that) {
case _SavedListState():
return $default(_that.outfits,_that.stale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( PagedListState<Outfit> outfits,  bool stale)?  $default,) {final _that = this;
switch (_that) {
case _SavedListState() when $default != null:
return $default(_that.outfits,_that.stale);case _:
  return null;

}
}

}

/// @nodoc


class _SavedListState implements SavedListState {
  const _SavedListState({required this.outfits, this.stale = false});
  

@override final  PagedListState<Outfit> outfits;
/// An outfit changed elsewhere, so the list is read again when shown.
@override@JsonKey() final  bool stale;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedListStateCopyWith<_SavedListState> get copyWith => __$SavedListStateCopyWithImpl<_SavedListState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedListState&&(identical(other.outfits, outfits) || other.outfits == outfits)&&(identical(other.stale, stale) || other.stale == stale));
}


@override
int get hashCode {
    return Object.hash(runtimeType,outfits,stale);
}

@override
String toString() {
    return 'SavedListState(outfits: $outfits, stale: $stale)';
}


}

/// @nodoc
abstract mixin class _$SavedListStateCopyWith<$Res> implements $SavedListStateCopyWith<$Res> {
  factory _$SavedListStateCopyWith(_SavedListState value, $Res Function(_SavedListState) _then) = __$SavedListStateCopyWithImpl;
@override @useResult
$Res call({
 PagedListState<Outfit> outfits, bool stale
});


@override $PagedListStateCopyWith<Outfit, $Res> get outfits;

}
/// @nodoc
class __$SavedListStateCopyWithImpl<$Res>
    implements _$SavedListStateCopyWith<$Res> {
  __$SavedListStateCopyWithImpl(this._self, this._then);

  final _SavedListState _self;
  final $Res Function(_SavedListState) _then;

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? outfits = null,Object? stale = null,}) {
  return _then(_SavedListState(
outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as PagedListState<Outfit>,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of SavedListState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<Outfit, $Res> get outfits {
  
  return $PagedListStateCopyWith<Outfit, $Res>(_self.outfits, (value) {
    return _then(_self.copyWith(outfits: value));
  });
}
}

// dart format on
