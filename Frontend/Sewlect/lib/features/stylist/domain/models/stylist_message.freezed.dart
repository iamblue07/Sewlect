// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StylistMessage {

 String get id; int get sequence; MessageRole get role; String get content; DateTime get createdAt; Proposal? get proposal;
/// Create a copy of StylistMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistMessageCopyWith<StylistMessage> get copyWith => _$StylistMessageCopyWithImpl<StylistMessage>(this as StylistMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StylistMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sequence, _this.sequence) || other.sequence == _this.sequence)&&(identical(other.role, _this.role) || other.role == _this.role)&&(identical(other.content, _this.content) || other.content == _this.content)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.proposal, _this.proposal) || other.proposal == _this.proposal));
}


@override
int get hashCode {
  final _this = this as StylistMessage;
  return Object.hash(runtimeType,_this.id,_this.sequence,_this.role,_this.content,_this.createdAt,_this.proposal);
}

@override
String toString() {
  final _this = this as StylistMessage;
  return 'StylistMessage(id: ${_this.id}, sequence: ${_this.sequence}, role: ${_this.role}, content: ${_this.content}, createdAt: ${_this.createdAt}, proposal: ${_this.proposal})';
}


}

/// @nodoc
abstract mixin class $StylistMessageCopyWith<$Res>  {
  factory $StylistMessageCopyWith(StylistMessage value, $Res Function(StylistMessage) _then) = _$StylistMessageCopyWithImpl;
@useResult
$Res call({
 String id, int sequence, MessageRole role, String content, DateTime createdAt, Proposal? proposal
});


$ProposalCopyWith<$Res>? get proposal;

}
/// @nodoc
class _$StylistMessageCopyWithImpl<$Res>
    implements $StylistMessageCopyWith<$Res> {
  _$StylistMessageCopyWithImpl(this._self, this._then);

  final StylistMessage _self;
  final $Res Function(StylistMessage) _then;

/// Create a copy of StylistMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sequence = null,Object? role = null,Object? content = null,Object? createdAt = null,Object? proposal = freezed,}) {
  return _then(StylistMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MessageRole,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,proposal: freezed == proposal ? _self.proposal : proposal // ignore: cast_nullable_to_non_nullable
as Proposal?,
  ));
}
/// Create a copy of StylistMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalCopyWith<$Res>? get proposal {
    if (_self.proposal == null) {
    return null;
  }

  return $ProposalCopyWith<$Res>(_self.proposal!, (value) {
    return _then(_self.copyWith(proposal: value));
  });
}
}


/// Adds pattern-matching-related methods to [StylistMessage].
extension StylistMessagePatterns on StylistMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistMessage value)  $default,){
final _that = this;
switch (_that) {
case _StylistMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistMessage value)?  $default,){
final _that = this;
switch (_that) {
case _StylistMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int sequence,  MessageRole role,  String content,  DateTime createdAt,  Proposal? proposal)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistMessage() when $default != null:
return $default(_that.id,_that.sequence,_that.role,_that.content,_that.createdAt,_that.proposal);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int sequence,  MessageRole role,  String content,  DateTime createdAt,  Proposal? proposal)  $default,) {final _that = this;
switch (_that) {
case _StylistMessage():
return $default(_that.id,_that.sequence,_that.role,_that.content,_that.createdAt,_that.proposal);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int sequence,  MessageRole role,  String content,  DateTime createdAt,  Proposal? proposal)?  $default,) {final _that = this;
switch (_that) {
case _StylistMessage() when $default != null:
return $default(_that.id,_that.sequence,_that.role,_that.content,_that.createdAt,_that.proposal);case _:
  return null;

}
}

}

/// @nodoc


class _StylistMessage implements StylistMessage {
  const _StylistMessage({required this.id, required this.sequence, required this.role, required this.content, required this.createdAt, this.proposal});
  

@override final  String id;
@override final  int sequence;
@override final  MessageRole role;
@override final  String content;
@override final  DateTime createdAt;
@override final  Proposal? proposal;

/// Create a copy of StylistMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistMessageCopyWith<_StylistMessage> get copyWith => __$StylistMessageCopyWithImpl<_StylistMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.sequence, sequence) || other.sequence == sequence)&&(identical(other.role, role) || other.role == role)&&(identical(other.content, content) || other.content == content)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.proposal, proposal) || other.proposal == proposal));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sequence,role,content,createdAt,proposal);
}

@override
String toString() {
    return 'StylistMessage(id: $id, sequence: $sequence, role: $role, content: $content, createdAt: $createdAt, proposal: $proposal)';
}


}

/// @nodoc
abstract mixin class _$StylistMessageCopyWith<$Res> implements $StylistMessageCopyWith<$Res> {
  factory _$StylistMessageCopyWith(_StylistMessage value, $Res Function(_StylistMessage) _then) = __$StylistMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, int sequence, MessageRole role, String content, DateTime createdAt, Proposal? proposal
});


@override $ProposalCopyWith<$Res>? get proposal;

}
/// @nodoc
class __$StylistMessageCopyWithImpl<$Res>
    implements _$StylistMessageCopyWith<$Res> {
  __$StylistMessageCopyWithImpl(this._self, this._then);

  final _StylistMessage _self;
  final $Res Function(_StylistMessage) _then;

/// Create a copy of StylistMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sequence = null,Object? role = null,Object? content = null,Object? createdAt = null,Object? proposal = freezed,}) {
  return _then(_StylistMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sequence: null == sequence ? _self.sequence : sequence // ignore: cast_nullable_to_non_nullable
as int,role: null == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as MessageRole,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,proposal: freezed == proposal ? _self.proposal : proposal // ignore: cast_nullable_to_non_nullable
as Proposal?,
  ));
}

/// Create a copy of StylistMessage
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProposalCopyWith<$Res>? get proposal {
    if (_self.proposal == null) {
    return null;
  }

  return $ProposalCopyWith<$Res>(_self.proposal!, (value) {
    return _then(_self.copyWith(proposal: value));
  });
}
}

// dart format on
