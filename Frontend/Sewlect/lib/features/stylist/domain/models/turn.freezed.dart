// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'turn.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Turn {

 String get conversationId; ConversationStatus get status; int get turnsLeft; StylistMessage get reply; StylistMessage? get userMessage;
/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TurnCopyWith<Turn> get copyWith => _$TurnCopyWithImpl<Turn>(this as Turn, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Turn;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Turn&&(identical(other.conversationId, _this.conversationId) || other.conversationId == _this.conversationId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.turnsLeft, _this.turnsLeft) || other.turnsLeft == _this.turnsLeft)&&(identical(other.reply, _this.reply) || other.reply == _this.reply)&&(identical(other.userMessage, _this.userMessage) || other.userMessage == _this.userMessage));
}


@override
int get hashCode {
  final _this = this as Turn;
  return Object.hash(runtimeType,_this.conversationId,_this.status,_this.turnsLeft,_this.reply,_this.userMessage);
}

@override
String toString() {
  final _this = this as Turn;
  return 'Turn(conversationId: ${_this.conversationId}, status: ${_this.status}, turnsLeft: ${_this.turnsLeft}, reply: ${_this.reply}, userMessage: ${_this.userMessage})';
}


}

/// @nodoc
abstract mixin class $TurnCopyWith<$Res>  {
  factory $TurnCopyWith(Turn value, $Res Function(Turn) _then) = _$TurnCopyWithImpl;
@useResult
$Res call({
 String conversationId, ConversationStatus status, int turnsLeft, StylistMessage reply, StylistMessage? userMessage
});


$StylistMessageCopyWith<$Res> get reply;$StylistMessageCopyWith<$Res>? get userMessage;

}
/// @nodoc
class _$TurnCopyWithImpl<$Res>
    implements $TurnCopyWith<$Res> {
  _$TurnCopyWithImpl(this._self, this._then);

  final Turn _self;
  final $Res Function(Turn) _then;

/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversationId = null,Object? status = null,Object? turnsLeft = null,Object? reply = null,Object? userMessage = freezed,}) {
  return _then(Turn(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ConversationStatus,turnsLeft: null == turnsLeft ? _self.turnsLeft : turnsLeft // ignore: cast_nullable_to_non_nullable
as int,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as StylistMessage,userMessage: freezed == userMessage ? _self.userMessage : userMessage // ignore: cast_nullable_to_non_nullable
as StylistMessage?,
  ));
}
/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StylistMessageCopyWith<$Res> get reply {
  
  return $StylistMessageCopyWith<$Res>(_self.reply, (value) {
    return _then(_self.copyWith(reply: value));
  });
}/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StylistMessageCopyWith<$Res>? get userMessage {
    if (_self.userMessage == null) {
    return null;
  }

  return $StylistMessageCopyWith<$Res>(_self.userMessage!, (value) {
    return _then(_self.copyWith(userMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [Turn].
extension TurnPatterns on Turn {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Turn value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Turn() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Turn value)  $default,){
final _that = this;
switch (_that) {
case _Turn():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Turn value)?  $default,){
final _that = this;
switch (_that) {
case _Turn() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String conversationId,  ConversationStatus status,  int turnsLeft,  StylistMessage reply,  StylistMessage? userMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Turn() when $default != null:
return $default(_that.conversationId,_that.status,_that.turnsLeft,_that.reply,_that.userMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String conversationId,  ConversationStatus status,  int turnsLeft,  StylistMessage reply,  StylistMessage? userMessage)  $default,) {final _that = this;
switch (_that) {
case _Turn():
return $default(_that.conversationId,_that.status,_that.turnsLeft,_that.reply,_that.userMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String conversationId,  ConversationStatus status,  int turnsLeft,  StylistMessage reply,  StylistMessage? userMessage)?  $default,) {final _that = this;
switch (_that) {
case _Turn() when $default != null:
return $default(_that.conversationId,_that.status,_that.turnsLeft,_that.reply,_that.userMessage);case _:
  return null;

}
}

}

/// @nodoc


class _Turn implements Turn {
  const _Turn({required this.conversationId, required this.status, required this.turnsLeft, required this.reply, this.userMessage});
  

@override final  String conversationId;
@override final  ConversationStatus status;
@override final  int turnsLeft;
@override final  StylistMessage reply;
@override final  StylistMessage? userMessage;

/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TurnCopyWith<_Turn> get copyWith => __$TurnCopyWithImpl<_Turn>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Turn&&(identical(other.conversationId, conversationId) || other.conversationId == conversationId)&&(identical(other.status, status) || other.status == status)&&(identical(other.turnsLeft, turnsLeft) || other.turnsLeft == turnsLeft)&&(identical(other.reply, reply) || other.reply == reply)&&(identical(other.userMessage, userMessage) || other.userMessage == userMessage));
}


@override
int get hashCode {
    return Object.hash(runtimeType,conversationId,status,turnsLeft,reply,userMessage);
}

@override
String toString() {
    return 'Turn(conversationId: $conversationId, status: $status, turnsLeft: $turnsLeft, reply: $reply, userMessage: $userMessage)';
}


}

/// @nodoc
abstract mixin class _$TurnCopyWith<$Res> implements $TurnCopyWith<$Res> {
  factory _$TurnCopyWith(_Turn value, $Res Function(_Turn) _then) = __$TurnCopyWithImpl;
@override @useResult
$Res call({
 String conversationId, ConversationStatus status, int turnsLeft, StylistMessage reply, StylistMessage? userMessage
});


@override $StylistMessageCopyWith<$Res> get reply;@override $StylistMessageCopyWith<$Res>? get userMessage;

}
/// @nodoc
class __$TurnCopyWithImpl<$Res>
    implements _$TurnCopyWith<$Res> {
  __$TurnCopyWithImpl(this._self, this._then);

  final _Turn _self;
  final $Res Function(_Turn) _then;

/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversationId = null,Object? status = null,Object? turnsLeft = null,Object? reply = null,Object? userMessage = freezed,}) {
  return _then(_Turn(
conversationId: null == conversationId ? _self.conversationId : conversationId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ConversationStatus,turnsLeft: null == turnsLeft ? _self.turnsLeft : turnsLeft // ignore: cast_nullable_to_non_nullable
as int,reply: null == reply ? _self.reply : reply // ignore: cast_nullable_to_non_nullable
as StylistMessage,userMessage: freezed == userMessage ? _self.userMessage : userMessage // ignore: cast_nullable_to_non_nullable
as StylistMessage?,
  ));
}

/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StylistMessageCopyWith<$Res> get reply {
  
  return $StylistMessageCopyWith<$Res>(_self.reply, (value) {
    return _then(_self.copyWith(reply: value));
  });
}/// Create a copy of Turn
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$StylistMessageCopyWith<$Res>? get userMessage {
    if (_self.userMessage == null) {
    return null;
  }

  return $StylistMessageCopyWith<$Res>(_self.userMessage!, (value) {
    return _then(_self.copyWith(userMessage: value));
  });
}
}

// dart format on
