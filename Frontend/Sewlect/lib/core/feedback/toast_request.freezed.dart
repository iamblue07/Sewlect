// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'toast_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ToastRequest {

 int get id; LocalizedText get message; ToastTone get tone; String? get correlationId; ToastAction? get action;/// Shown at the top of the screen, clear of the buttons at the bottom.
 bool get atTop;
/// Create a copy of ToastRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ToastRequestCopyWith<ToastRequest> get copyWith => _$ToastRequestCopyWithImpl<ToastRequest>(this as ToastRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ToastRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ToastRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.tone, _this.tone) || other.tone == _this.tone)&&(identical(other.correlationId, _this.correlationId) || other.correlationId == _this.correlationId)&&(identical(other.action, _this.action) || other.action == _this.action)&&(identical(other.atTop, _this.atTop) || other.atTop == _this.atTop));
}


@override
int get hashCode {
  final _this = this as ToastRequest;
  return Object.hash(runtimeType,_this.id,_this.message,_this.tone,_this.correlationId,_this.action,_this.atTop);
}

@override
String toString() {
  final _this = this as ToastRequest;
  return 'ToastRequest(id: ${_this.id}, message: ${_this.message}, tone: ${_this.tone}, correlationId: ${_this.correlationId}, action: ${_this.action}, atTop: ${_this.atTop})';
}


}

/// @nodoc
abstract mixin class $ToastRequestCopyWith<$Res>  {
  factory $ToastRequestCopyWith(ToastRequest value, $Res Function(ToastRequest) _then) = _$ToastRequestCopyWithImpl;
@useResult
$Res call({
 int id, LocalizedText message, ToastTone tone, String? correlationId, ToastAction? action, bool atTop
});




}
/// @nodoc
class _$ToastRequestCopyWithImpl<$Res>
    implements $ToastRequestCopyWith<$Res> {
  _$ToastRequestCopyWithImpl(this._self, this._then);

  final ToastRequest _self;
  final $Res Function(ToastRequest) _then;

/// Create a copy of ToastRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? message = null,Object? tone = null,Object? correlationId = freezed,Object? action = freezed,Object? atTop = null,}) {
  return _then(ToastRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as LocalizedText,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as ToastTone,correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ToastAction?,atTop: null == atTop ? _self.atTop : atTop // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ToastRequest].
extension ToastRequestPatterns on ToastRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ToastRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ToastRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ToastRequest value)  $default,){
final _that = this;
switch (_that) {
case _ToastRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ToastRequest value)?  $default,){
final _that = this;
switch (_that) {
case _ToastRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int id,  LocalizedText message,  ToastTone tone,  String? correlationId,  ToastAction? action,  bool atTop)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ToastRequest() when $default != null:
return $default(_that.id,_that.message,_that.tone,_that.correlationId,_that.action,_that.atTop);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int id,  LocalizedText message,  ToastTone tone,  String? correlationId,  ToastAction? action,  bool atTop)  $default,) {final _that = this;
switch (_that) {
case _ToastRequest():
return $default(_that.id,_that.message,_that.tone,_that.correlationId,_that.action,_that.atTop);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int id,  LocalizedText message,  ToastTone tone,  String? correlationId,  ToastAction? action,  bool atTop)?  $default,) {final _that = this;
switch (_that) {
case _ToastRequest() when $default != null:
return $default(_that.id,_that.message,_that.tone,_that.correlationId,_that.action,_that.atTop);case _:
  return null;

}
}

}

/// @nodoc


class _ToastRequest implements ToastRequest {
  const _ToastRequest({required this.id, required this.message, required this.tone, this.correlationId, this.action, this.atTop = false});
  

@override final  int id;
@override final  LocalizedText message;
@override final  ToastTone tone;
@override final  String? correlationId;
@override final  ToastAction? action;
/// Shown at the top of the screen, clear of the buttons at the bottom.
@override@JsonKey() final  bool atTop;

/// Create a copy of ToastRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ToastRequestCopyWith<_ToastRequest> get copyWith => __$ToastRequestCopyWithImpl<_ToastRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ToastRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.message, message) || other.message == message)&&(identical(other.tone, tone) || other.tone == tone)&&(identical(other.correlationId, correlationId) || other.correlationId == correlationId)&&(identical(other.action, action) || other.action == action)&&(identical(other.atTop, atTop) || other.atTop == atTop));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,message,tone,correlationId,action,atTop);
}

@override
String toString() {
    return 'ToastRequest(id: $id, message: $message, tone: $tone, correlationId: $correlationId, action: $action, atTop: $atTop)';
}


}

/// @nodoc
abstract mixin class _$ToastRequestCopyWith<$Res> implements $ToastRequestCopyWith<$Res> {
  factory _$ToastRequestCopyWith(_ToastRequest value, $Res Function(_ToastRequest) _then) = __$ToastRequestCopyWithImpl;
@override @useResult
$Res call({
 int id, LocalizedText message, ToastTone tone, String? correlationId, ToastAction? action, bool atTop
});




}
/// @nodoc
class __$ToastRequestCopyWithImpl<$Res>
    implements _$ToastRequestCopyWith<$Res> {
  __$ToastRequestCopyWithImpl(this._self, this._then);

  final _ToastRequest _self;
  final $Res Function(_ToastRequest) _then;

/// Create a copy of ToastRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? message = null,Object? tone = null,Object? correlationId = freezed,Object? action = freezed,Object? atTop = null,}) {
  return _then(_ToastRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as int,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as LocalizedText,tone: null == tone ? _self.tone : tone // ignore: cast_nullable_to_non_nullable
as ToastTone,correlationId: freezed == correlationId ? _self.correlationId : correlationId // ignore: cast_nullable_to_non_nullable
as String?,action: freezed == action ? _self.action : action // ignore: cast_nullable_to_non_nullable
as ToastAction?,atTop: null == atTop ? _self.atTop : atTop // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
