// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_viewer_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonViewerState {

 Uri get imageUrl; bool get imageFailed; bool get saving; bool get sharing;
/// Create a copy of TryonViewerState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonViewerStateCopyWith<TryonViewerState> get copyWith => _$TryonViewerStateCopyWithImpl<TryonViewerState>(this as TryonViewerState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonViewerState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonViewerState&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.imageFailed, _this.imageFailed) || other.imageFailed == _this.imageFailed)&&(identical(other.saving, _this.saving) || other.saving == _this.saving)&&(identical(other.sharing, _this.sharing) || other.sharing == _this.sharing));
}


@override
int get hashCode {
  final _this = this as TryonViewerState;
  return Object.hash(runtimeType,_this.imageUrl,_this.imageFailed,_this.saving,_this.sharing);
}

@override
String toString() {
  final _this = this as TryonViewerState;
  return 'TryonViewerState(imageUrl: ${_this.imageUrl}, imageFailed: ${_this.imageFailed}, saving: ${_this.saving}, sharing: ${_this.sharing})';
}


}

/// @nodoc
abstract mixin class $TryonViewerStateCopyWith<$Res>  {
  factory $TryonViewerStateCopyWith(TryonViewerState value, $Res Function(TryonViewerState) _then) = _$TryonViewerStateCopyWithImpl;
@useResult
$Res call({
 Uri imageUrl, bool imageFailed, bool saving, bool sharing
});




}
/// @nodoc
class _$TryonViewerStateCopyWithImpl<$Res>
    implements $TryonViewerStateCopyWith<$Res> {
  _$TryonViewerStateCopyWithImpl(this._self, this._then);

  final TryonViewerState _self;
  final $Res Function(TryonViewerState) _then;

/// Create a copy of TryonViewerState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? imageUrl = null,Object? imageFailed = null,Object? saving = null,Object? sharing = null,}) {
  return _then(TryonViewerState(
imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri,imageFailed: null == imageFailed ? _self.imageFailed : imageFailed // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,sharing: null == sharing ? _self.sharing : sharing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TryonViewerState].
extension TryonViewerStatePatterns on TryonViewerState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonViewerState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonViewerState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonViewerState value)  $default,){
final _that = this;
switch (_that) {
case _TryonViewerState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonViewerState value)?  $default,){
final _that = this;
switch (_that) {
case _TryonViewerState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri imageUrl,  bool imageFailed,  bool saving,  bool sharing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonViewerState() when $default != null:
return $default(_that.imageUrl,_that.imageFailed,_that.saving,_that.sharing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri imageUrl,  bool imageFailed,  bool saving,  bool sharing)  $default,) {final _that = this;
switch (_that) {
case _TryonViewerState():
return $default(_that.imageUrl,_that.imageFailed,_that.saving,_that.sharing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri imageUrl,  bool imageFailed,  bool saving,  bool sharing)?  $default,) {final _that = this;
switch (_that) {
case _TryonViewerState() when $default != null:
return $default(_that.imageUrl,_that.imageFailed,_that.saving,_that.sharing);case _:
  return null;

}
}

}

/// @nodoc


class _TryonViewerState implements TryonViewerState {
  const _TryonViewerState({required this.imageUrl, this.imageFailed = false, this.saving = false, this.sharing = false});
  

@override final  Uri imageUrl;
@override@JsonKey() final  bool imageFailed;
@override@JsonKey() final  bool saving;
@override@JsonKey() final  bool sharing;

/// Create a copy of TryonViewerState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonViewerStateCopyWith<_TryonViewerState> get copyWith => __$TryonViewerStateCopyWithImpl<_TryonViewerState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonViewerState&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.imageFailed, imageFailed) || other.imageFailed == imageFailed)&&(identical(other.saving, saving) || other.saving == saving)&&(identical(other.sharing, sharing) || other.sharing == sharing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,imageUrl,imageFailed,saving,sharing);
}

@override
String toString() {
    return 'TryonViewerState(imageUrl: $imageUrl, imageFailed: $imageFailed, saving: $saving, sharing: $sharing)';
}


}

/// @nodoc
abstract mixin class _$TryonViewerStateCopyWith<$Res> implements $TryonViewerStateCopyWith<$Res> {
  factory _$TryonViewerStateCopyWith(_TryonViewerState value, $Res Function(_TryonViewerState) _then) = __$TryonViewerStateCopyWithImpl;
@override @useResult
$Res call({
 Uri imageUrl, bool imageFailed, bool saving, bool sharing
});




}
/// @nodoc
class __$TryonViewerStateCopyWithImpl<$Res>
    implements _$TryonViewerStateCopyWith<$Res> {
  __$TryonViewerStateCopyWithImpl(this._self, this._then);

  final _TryonViewerState _self;
  final $Res Function(_TryonViewerState) _then;

/// Create a copy of TryonViewerState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? imageUrl = null,Object? imageFailed = null,Object? saving = null,Object? sharing = null,}) {
  return _then(_TryonViewerState(
imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri,imageFailed: null == imageFailed ? _self.imageFailed : imageFailed // ignore: cast_nullable_to_non_nullable
as bool,saving: null == saving ? _self.saving : saving // ignore: cast_nullable_to_non_nullable
as bool,sharing: null == sharing ? _self.sharing : sharing // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
