// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_chat_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StylistChatState {

 Conversation? get conversation; PendingMessage? get pending; StylistActivity get activity; StylistNotice? get notice; DateTime? get pausedUntil; AppFailure? get searchFailure; String? get startedId;
/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistChatStateCopyWith<StylistChatState> get copyWith => _$StylistChatStateCopyWithImpl<StylistChatState>(this as StylistChatState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StylistChatState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistChatState&&(identical(other.conversation, _this.conversation) || other.conversation == _this.conversation)&&(identical(other.pending, _this.pending) || other.pending == _this.pending)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.notice, _this.notice) || other.notice == _this.notice)&&(identical(other.pausedUntil, _this.pausedUntil) || other.pausedUntil == _this.pausedUntil)&&(identical(other.searchFailure, _this.searchFailure) || other.searchFailure == _this.searchFailure)&&(identical(other.startedId, _this.startedId) || other.startedId == _this.startedId));
}


@override
int get hashCode {
  final _this = this as StylistChatState;
  return Object.hash(runtimeType,_this.conversation,_this.pending,_this.activity,_this.notice,_this.pausedUntil,_this.searchFailure,_this.startedId);
}

@override
String toString() {
  final _this = this as StylistChatState;
  return 'StylistChatState(conversation: ${_this.conversation}, pending: ${_this.pending}, activity: ${_this.activity}, notice: ${_this.notice}, pausedUntil: ${_this.pausedUntil}, searchFailure: ${_this.searchFailure}, startedId: ${_this.startedId})';
}


}

/// @nodoc
abstract mixin class $StylistChatStateCopyWith<$Res>  {
  factory $StylistChatStateCopyWith(StylistChatState value, $Res Function(StylistChatState) _then) = _$StylistChatStateCopyWithImpl;
@useResult
$Res call({
 Conversation? conversation, PendingMessage? pending, StylistActivity activity, StylistNotice? notice, DateTime? pausedUntil, AppFailure? searchFailure, String? startedId
});


$ConversationCopyWith<$Res>? get conversation;$PendingMessageCopyWith<$Res>? get pending;$AppFailureCopyWith<$Res>? get searchFailure;

}
/// @nodoc
class _$StylistChatStateCopyWithImpl<$Res>
    implements $StylistChatStateCopyWith<$Res> {
  _$StylistChatStateCopyWithImpl(this._self, this._then);

  final StylistChatState _self;
  final $Res Function(StylistChatState) _then;

/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? conversation = freezed,Object? pending = freezed,Object? activity = null,Object? notice = freezed,Object? pausedUntil = freezed,Object? searchFailure = freezed,Object? startedId = freezed,}) {
  return _then(StylistChatState(
conversation: freezed == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as Conversation?,pending: freezed == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as PendingMessage?,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as StylistActivity,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as StylistNotice?,pausedUntil: freezed == pausedUntil ? _self.pausedUntil : pausedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,searchFailure: freezed == searchFailure ? _self.searchFailure : searchFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,startedId: freezed == startedId ? _self.startedId : startedId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationCopyWith<$Res>? get conversation {
    if (_self.conversation == null) {
    return null;
  }

  return $ConversationCopyWith<$Res>(_self.conversation!, (value) {
    return _then(_self.copyWith(conversation: value));
  });
}/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingMessageCopyWith<$Res>? get pending {
    if (_self.pending == null) {
    return null;
  }

  return $PendingMessageCopyWith<$Res>(_self.pending!, (value) {
    return _then(_self.copyWith(pending: value));
  });
}/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get searchFailure {
    if (_self.searchFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.searchFailure!, (value) {
    return _then(_self.copyWith(searchFailure: value));
  });
}
}


/// Adds pattern-matching-related methods to [StylistChatState].
extension StylistChatStatePatterns on StylistChatState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistChatState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistChatState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistChatState value)  $default,){
final _that = this;
switch (_that) {
case _StylistChatState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistChatState value)?  $default,){
final _that = this;
switch (_that) {
case _StylistChatState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Conversation? conversation,  PendingMessage? pending,  StylistActivity activity,  StylistNotice? notice,  DateTime? pausedUntil,  AppFailure? searchFailure,  String? startedId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistChatState() when $default != null:
return $default(_that.conversation,_that.pending,_that.activity,_that.notice,_that.pausedUntil,_that.searchFailure,_that.startedId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Conversation? conversation,  PendingMessage? pending,  StylistActivity activity,  StylistNotice? notice,  DateTime? pausedUntil,  AppFailure? searchFailure,  String? startedId)  $default,) {final _that = this;
switch (_that) {
case _StylistChatState():
return $default(_that.conversation,_that.pending,_that.activity,_that.notice,_that.pausedUntil,_that.searchFailure,_that.startedId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Conversation? conversation,  PendingMessage? pending,  StylistActivity activity,  StylistNotice? notice,  DateTime? pausedUntil,  AppFailure? searchFailure,  String? startedId)?  $default,) {final _that = this;
switch (_that) {
case _StylistChatState() when $default != null:
return $default(_that.conversation,_that.pending,_that.activity,_that.notice,_that.pausedUntil,_that.searchFailure,_that.startedId);case _:
  return null;

}
}

}

/// @nodoc


class _StylistChatState extends StylistChatState {
  const _StylistChatState({this.conversation, this.pending, this.activity = StylistActivity.idle, this.notice, this.pausedUntil, this.searchFailure, this.startedId}): super._();
  

@override final  Conversation? conversation;
@override final  PendingMessage? pending;
@override@JsonKey() final  StylistActivity activity;
@override final  StylistNotice? notice;
@override final  DateTime? pausedUntil;
@override final  AppFailure? searchFailure;
@override final  String? startedId;

/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistChatStateCopyWith<_StylistChatState> get copyWith => __$StylistChatStateCopyWithImpl<_StylistChatState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistChatState&&(identical(other.conversation, conversation) || other.conversation == conversation)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.notice, notice) || other.notice == notice)&&(identical(other.pausedUntil, pausedUntil) || other.pausedUntil == pausedUntil)&&(identical(other.searchFailure, searchFailure) || other.searchFailure == searchFailure)&&(identical(other.startedId, startedId) || other.startedId == startedId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,conversation,pending,activity,notice,pausedUntil,searchFailure,startedId);
}

@override
String toString() {
    return 'StylistChatState(conversation: $conversation, pending: $pending, activity: $activity, notice: $notice, pausedUntil: $pausedUntil, searchFailure: $searchFailure, startedId: $startedId)';
}


}

/// @nodoc
abstract mixin class _$StylistChatStateCopyWith<$Res> implements $StylistChatStateCopyWith<$Res> {
  factory _$StylistChatStateCopyWith(_StylistChatState value, $Res Function(_StylistChatState) _then) = __$StylistChatStateCopyWithImpl;
@override @useResult
$Res call({
 Conversation? conversation, PendingMessage? pending, StylistActivity activity, StylistNotice? notice, DateTime? pausedUntil, AppFailure? searchFailure, String? startedId
});


@override $ConversationCopyWith<$Res>? get conversation;@override $PendingMessageCopyWith<$Res>? get pending;@override $AppFailureCopyWith<$Res>? get searchFailure;

}
/// @nodoc
class __$StylistChatStateCopyWithImpl<$Res>
    implements _$StylistChatStateCopyWith<$Res> {
  __$StylistChatStateCopyWithImpl(this._self, this._then);

  final _StylistChatState _self;
  final $Res Function(_StylistChatState) _then;

/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? conversation = freezed,Object? pending = freezed,Object? activity = null,Object? notice = freezed,Object? pausedUntil = freezed,Object? searchFailure = freezed,Object? startedId = freezed,}) {
  return _then(_StylistChatState(
conversation: freezed == conversation ? _self.conversation : conversation // ignore: cast_nullable_to_non_nullable
as Conversation?,pending: freezed == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as PendingMessage?,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as StylistActivity,notice: freezed == notice ? _self.notice : notice // ignore: cast_nullable_to_non_nullable
as StylistNotice?,pausedUntil: freezed == pausedUntil ? _self.pausedUntil : pausedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,searchFailure: freezed == searchFailure ? _self.searchFailure : searchFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,startedId: freezed == startedId ? _self.startedId : startedId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ConversationCopyWith<$Res>? get conversation {
    if (_self.conversation == null) {
    return null;
  }

  return $ConversationCopyWith<$Res>(_self.conversation!, (value) {
    return _then(_self.copyWith(conversation: value));
  });
}/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PendingMessageCopyWith<$Res>? get pending {
    if (_self.pending == null) {
    return null;
  }

  return $PendingMessageCopyWith<$Res>(_self.pending!, (value) {
    return _then(_self.copyWith(pending: value));
  });
}/// Create a copy of StylistChatState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AppFailureCopyWith<$Res>? get searchFailure {
    if (_self.searchFailure == null) {
    return null;
  }

  return $AppFailureCopyWith<$Res>(_self.searchFailure!, (value) {
    return _then(_self.copyWith(searchFailure: value));
  });
}
}

// dart format on
