// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_section_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminSectionState {

 List<AdminJob> get history;/// Active jobs, plus any that stopped short while being watched.
 List<AdminJob> get running; Set<String> get acting;
/// Create a copy of AdminSectionState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminSectionStateCopyWith<AdminSectionState> get copyWith => _$AdminSectionStateCopyWithImpl<AdminSectionState>(this as AdminSectionState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminSectionState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminSectionState&&const DeepCollectionEquality().equals(other.history, _this.history)&&const DeepCollectionEquality().equals(other.running, _this.running)&&const DeepCollectionEquality().equals(other.acting, _this.acting));
}


@override
int get hashCode {
  final _this = this as AdminSectionState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.history),const DeepCollectionEquality().hash(_this.running),const DeepCollectionEquality().hash(_this.acting));
}

@override
String toString() {
  final _this = this as AdminSectionState;
  return 'AdminSectionState(history: ${_this.history}, running: ${_this.running}, acting: ${_this.acting})';
}


}

/// @nodoc
abstract mixin class $AdminSectionStateCopyWith<$Res>  {
  factory $AdminSectionStateCopyWith(AdminSectionState value, $Res Function(AdminSectionState) _then) = _$AdminSectionStateCopyWithImpl;
@useResult
$Res call({
 List<AdminJob> history, List<AdminJob> running, Set<String> acting
});




}
/// @nodoc
class _$AdminSectionStateCopyWithImpl<$Res>
    implements $AdminSectionStateCopyWith<$Res> {
  _$AdminSectionStateCopyWithImpl(this._self, this._then);

  final AdminSectionState _self;
  final $Res Function(AdminSectionState) _then;

/// Create a copy of AdminSectionState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? history = null,Object? running = null,Object? acting = null,}) {
  return _then(AdminSectionState(
history: null == history ? _self.history : history // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,running: null == running ? _self.running : running // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,acting: null == acting ? _self.acting : acting // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminSectionState].
extension AdminSectionStatePatterns on AdminSectionState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminSectionState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminSectionState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminSectionState value)  $default,){
final _that = this;
switch (_that) {
case _AdminSectionState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminSectionState value)?  $default,){
final _that = this;
switch (_that) {
case _AdminSectionState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AdminJob> history,  List<AdminJob> running,  Set<String> acting)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminSectionState() when $default != null:
return $default(_that.history,_that.running,_that.acting);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AdminJob> history,  List<AdminJob> running,  Set<String> acting)  $default,) {final _that = this;
switch (_that) {
case _AdminSectionState():
return $default(_that.history,_that.running,_that.acting);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AdminJob> history,  List<AdminJob> running,  Set<String> acting)?  $default,) {final _that = this;
switch (_that) {
case _AdminSectionState() when $default != null:
return $default(_that.history,_that.running,_that.acting);case _:
  return null;

}
}

}

/// @nodoc


class _AdminSectionState extends AdminSectionState {
  const _AdminSectionState({ List<AdminJob> history = const <AdminJob>[],  List<AdminJob> running = const <AdminJob>[],  Set<String> acting = const <String>{}}): _history = history,_running = running,_acting = acting,super._();
  

 final  List<AdminJob> _history;
@override@JsonKey() List<AdminJob> get history {
  if (_history is EqualUnmodifiableListView) return _history;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_history);
}

/// Active jobs, plus any that stopped short while being watched.
 final  List<AdminJob> _running;
/// Active jobs, plus any that stopped short while being watched.
@override@JsonKey() List<AdminJob> get running {
  if (_running is EqualUnmodifiableListView) return _running;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_running);
}

 final  Set<String> _acting;
@override@JsonKey() Set<String> get acting {
  if (_acting is EqualUnmodifiableSetView) return _acting;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_acting);
}


/// Create a copy of AdminSectionState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminSectionStateCopyWith<_AdminSectionState> get copyWith => __$AdminSectionStateCopyWithImpl<_AdminSectionState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminSectionState&&const DeepCollectionEquality().equals(other.history, _history)&&const DeepCollectionEquality().equals(other.running, _running)&&const DeepCollectionEquality().equals(other.acting, _acting));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_history),const DeepCollectionEquality().hash(_running),const DeepCollectionEquality().hash(_acting));
}

@override
String toString() {
    return 'AdminSectionState(history: $history, running: $running, acting: $acting)';
}


}

/// @nodoc
abstract mixin class _$AdminSectionStateCopyWith<$Res> implements $AdminSectionStateCopyWith<$Res> {
  factory _$AdminSectionStateCopyWith(_AdminSectionState value, $Res Function(_AdminSectionState) _then) = __$AdminSectionStateCopyWithImpl;
@override @useResult
$Res call({
 List<AdminJob> history, List<AdminJob> running, Set<String> acting
});




}
/// @nodoc
class __$AdminSectionStateCopyWithImpl<$Res>
    implements _$AdminSectionStateCopyWith<$Res> {
  __$AdminSectionStateCopyWithImpl(this._self, this._then);

  final _AdminSectionState _self;
  final $Res Function(_AdminSectionState) _then;

/// Create a copy of AdminSectionState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? history = null,Object? running = null,Object? acting = null,}) {
  return _then(_AdminSectionState(
history: null == history ? _self._history : history // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,running: null == running ? _self._running : running // ignore: cast_nullable_to_non_nullable
as List<AdminJob>,acting: null == acting ? _self._acting : acting // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}


}

// dart format on
