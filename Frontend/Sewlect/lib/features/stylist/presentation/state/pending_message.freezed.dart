// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingMessage {

 String get text; bool get failed;
/// Create a copy of PendingMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingMessageCopyWith<PendingMessage> get copyWith => _$PendingMessageCopyWithImpl<PendingMessage>(this as PendingMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PendingMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingMessage&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.failed, _this.failed) || other.failed == _this.failed));
}


@override
int get hashCode {
  final _this = this as PendingMessage;
  return Object.hash(runtimeType,_this.text,_this.failed);
}

@override
String toString() {
  final _this = this as PendingMessage;
  return 'PendingMessage(text: ${_this.text}, failed: ${_this.failed})';
}


}

/// @nodoc
abstract mixin class $PendingMessageCopyWith<$Res>  {
  factory $PendingMessageCopyWith(PendingMessage value, $Res Function(PendingMessage) _then) = _$PendingMessageCopyWithImpl;
@useResult
$Res call({
 String text, bool failed
});




}
/// @nodoc
class _$PendingMessageCopyWithImpl<$Res>
    implements $PendingMessageCopyWith<$Res> {
  _$PendingMessageCopyWithImpl(this._self, this._then);

  final PendingMessage _self;
  final $Res Function(PendingMessage) _then;

/// Create a copy of PendingMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? failed = null,}) {
  return _then(PendingMessage(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingMessage].
extension PendingMessagePatterns on PendingMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingMessage value)  $default,){
final _that = this;
switch (_that) {
case _PendingMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingMessage value)?  $default,){
final _that = this;
switch (_that) {
case _PendingMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  bool failed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingMessage() when $default != null:
return $default(_that.text,_that.failed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  bool failed)  $default,) {final _that = this;
switch (_that) {
case _PendingMessage():
return $default(_that.text,_that.failed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  bool failed)?  $default,) {final _that = this;
switch (_that) {
case _PendingMessage() when $default != null:
return $default(_that.text,_that.failed);case _:
  return null;

}
}

}

/// @nodoc


class _PendingMessage implements PendingMessage {
  const _PendingMessage({required this.text, this.failed = false});
  

@override final  String text;
@override@JsonKey() final  bool failed;

/// Create a copy of PendingMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingMessageCopyWith<_PendingMessage> get copyWith => __$PendingMessageCopyWithImpl<_PendingMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingMessage&&(identical(other.text, text) || other.text == text)&&(identical(other.failed, failed) || other.failed == failed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,failed);
}

@override
String toString() {
    return 'PendingMessage(text: $text, failed: $failed)';
}


}

/// @nodoc
abstract mixin class _$PendingMessageCopyWith<$Res> implements $PendingMessageCopyWith<$Res> {
  factory _$PendingMessageCopyWith(_PendingMessage value, $Res Function(_PendingMessage) _then) = __$PendingMessageCopyWithImpl;
@override @useResult
$Res call({
 String text, bool failed
});




}
/// @nodoc
class __$PendingMessageCopyWithImpl<$Res>
    implements _$PendingMessageCopyWith<$Res> {
  __$PendingMessageCopyWithImpl(this._self, this._then);

  final _PendingMessage _self;
  final $Res Function(_PendingMessage) _then;

/// Create a copy of PendingMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? failed = null,}) {
  return _then(_PendingMessage(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,failed: null == failed ? _self.failed : failed // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
