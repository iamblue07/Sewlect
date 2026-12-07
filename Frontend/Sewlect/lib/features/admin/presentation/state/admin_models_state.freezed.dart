// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_models_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminModelsState {

 AdminModels get models; bool get busy;/// A job is writing embeddings, so the server refuses to swap them.
 bool get embeddingJobRunning;
/// Create a copy of AdminModelsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminModelsStateCopyWith<AdminModelsState> get copyWith => _$AdminModelsStateCopyWithImpl<AdminModelsState>(this as AdminModelsState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminModelsState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminModelsState&&(identical(other.models, _this.models) || other.models == _this.models)&&(identical(other.busy, _this.busy) || other.busy == _this.busy)&&(identical(other.embeddingJobRunning, _this.embeddingJobRunning) || other.embeddingJobRunning == _this.embeddingJobRunning));
}


@override
int get hashCode {
  final _this = this as AdminModelsState;
  return Object.hash(runtimeType,_this.models,_this.busy,_this.embeddingJobRunning);
}

@override
String toString() {
  final _this = this as AdminModelsState;
  return 'AdminModelsState(models: ${_this.models}, busy: ${_this.busy}, embeddingJobRunning: ${_this.embeddingJobRunning})';
}


}

/// @nodoc
abstract mixin class $AdminModelsStateCopyWith<$Res>  {
  factory $AdminModelsStateCopyWith(AdminModelsState value, $Res Function(AdminModelsState) _then) = _$AdminModelsStateCopyWithImpl;
@useResult
$Res call({
 AdminModels models, bool busy, bool embeddingJobRunning
});


$AdminModelsCopyWith<$Res> get models;

}
/// @nodoc
class _$AdminModelsStateCopyWithImpl<$Res>
    implements $AdminModelsStateCopyWith<$Res> {
  _$AdminModelsStateCopyWithImpl(this._self, this._then);

  final AdminModelsState _self;
  final $Res Function(AdminModelsState) _then;

/// Create a copy of AdminModelsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? models = null,Object? busy = null,Object? embeddingJobRunning = null,}) {
  return _then(AdminModelsState(
models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as AdminModels,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,embeddingJobRunning: null == embeddingJobRunning ? _self.embeddingJobRunning : embeddingJobRunning // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of AdminModelsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminModelsCopyWith<$Res> get models {
  
  return $AdminModelsCopyWith<$Res>(_self.models, (value) {
    return _then(_self.copyWith(models: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminModelsState].
extension AdminModelsStatePatterns on AdminModelsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminModelsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminModelsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminModelsState value)  $default,){
final _that = this;
switch (_that) {
case _AdminModelsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminModelsState value)?  $default,){
final _that = this;
switch (_that) {
case _AdminModelsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( AdminModels models,  bool busy,  bool embeddingJobRunning)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminModelsState() when $default != null:
return $default(_that.models,_that.busy,_that.embeddingJobRunning);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( AdminModels models,  bool busy,  bool embeddingJobRunning)  $default,) {final _that = this;
switch (_that) {
case _AdminModelsState():
return $default(_that.models,_that.busy,_that.embeddingJobRunning);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( AdminModels models,  bool busy,  bool embeddingJobRunning)?  $default,) {final _that = this;
switch (_that) {
case _AdminModelsState() when $default != null:
return $default(_that.models,_that.busy,_that.embeddingJobRunning);case _:
  return null;

}
}

}

/// @nodoc


class _AdminModelsState implements AdminModelsState {
  const _AdminModelsState({required this.models, this.busy = false, this.embeddingJobRunning = false});
  

@override final  AdminModels models;
@override@JsonKey() final  bool busy;
/// A job is writing embeddings, so the server refuses to swap them.
@override@JsonKey() final  bool embeddingJobRunning;

/// Create a copy of AdminModelsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminModelsStateCopyWith<_AdminModelsState> get copyWith => __$AdminModelsStateCopyWithImpl<_AdminModelsState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminModelsState&&(identical(other.models, models) || other.models == models)&&(identical(other.busy, busy) || other.busy == busy)&&(identical(other.embeddingJobRunning, embeddingJobRunning) || other.embeddingJobRunning == embeddingJobRunning));
}


@override
int get hashCode {
    return Object.hash(runtimeType,models,busy,embeddingJobRunning);
}

@override
String toString() {
    return 'AdminModelsState(models: $models, busy: $busy, embeddingJobRunning: $embeddingJobRunning)';
}


}

/// @nodoc
abstract mixin class _$AdminModelsStateCopyWith<$Res> implements $AdminModelsStateCopyWith<$Res> {
  factory _$AdminModelsStateCopyWith(_AdminModelsState value, $Res Function(_AdminModelsState) _then) = __$AdminModelsStateCopyWithImpl;
@override @useResult
$Res call({
 AdminModels models, bool busy, bool embeddingJobRunning
});


@override $AdminModelsCopyWith<$Res> get models;

}
/// @nodoc
class __$AdminModelsStateCopyWithImpl<$Res>
    implements _$AdminModelsStateCopyWith<$Res> {
  __$AdminModelsStateCopyWithImpl(this._self, this._then);

  final _AdminModelsState _self;
  final $Res Function(_AdminModelsState) _then;

/// Create a copy of AdminModelsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? models = null,Object? busy = null,Object? embeddingJobRunning = null,}) {
  return _then(_AdminModelsState(
models: null == models ? _self.models : models // ignore: cast_nullable_to_non_nullable
as AdminModels,busy: null == busy ? _self.busy : busy // ignore: cast_nullable_to_non_nullable
as bool,embeddingJobRunning: null == embeddingJobRunning ? _self.embeddingJobRunning : embeddingJobRunning // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of AdminModelsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AdminModelsCopyWith<$Res> get models {
  
  return $AdminModelsCopyWith<$Res>(_self.models, (value) {
    return _then(_self.copyWith(models: value));
  });
}
}

// dart format on
