// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_phase.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonPhase {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonPhase);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TryonPhase()';
}


}

/// @nodoc
class $TryonPhaseCopyWith<$Res>  {
$TryonPhaseCopyWith(TryonPhase _, $Res Function(TryonPhase) __);
}


/// Adds pattern-matching-related methods to [TryonPhase].
extension TryonPhasePatterns on TryonPhase {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( TryonChecking value)?  checking,TResult Function( TryonNone value)?  none,TResult Function( TryonRendering value)?  rendering,TResult Function( TryonComplete value)?  complete,TResult Function( TryonFailed value)?  failed,required TResult orElse(),}){
final _that = this;
switch (_that) {
case TryonChecking() when checking != null:
return checking(_that);case TryonNone() when none != null:
return none(_that);case TryonRendering() when rendering != null:
return rendering(_that);case TryonComplete() when complete != null:
return complete(_that);case TryonFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( TryonChecking value)  checking,required TResult Function( TryonNone value)  none,required TResult Function( TryonRendering value)  rendering,required TResult Function( TryonComplete value)  complete,required TResult Function( TryonFailed value)  failed,}){
final _that = this;
switch (_that) {
case TryonChecking():
return checking(_that);case TryonNone():
return none(_that);case TryonRendering():
return rendering(_that);case TryonComplete():
return complete(_that);case TryonFailed():
return failed(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( TryonChecking value)?  checking,TResult? Function( TryonNone value)?  none,TResult? Function( TryonRendering value)?  rendering,TResult? Function( TryonComplete value)?  complete,TResult? Function( TryonFailed value)?  failed,}){
final _that = this;
switch (_that) {
case TryonChecking() when checking != null:
return checking(_that);case TryonNone() when none != null:
return none(_that);case TryonRendering() when rendering != null:
return rendering(_that);case TryonComplete() when complete != null:
return complete(_that);case TryonFailed() when failed != null:
return failed(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  checking,TResult Function()?  none,TResult Function( TryonStatus status)?  rendering,TResult Function( TryonStatus status)?  complete,TResult Function()?  failed,required TResult orElse(),}) {final _that = this;
switch (_that) {
case TryonChecking() when checking != null:
return checking();case TryonNone() when none != null:
return none();case TryonRendering() when rendering != null:
return rendering(_that.status);case TryonComplete() when complete != null:
return complete(_that.status);case TryonFailed() when failed != null:
return failed();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  checking,required TResult Function()  none,required TResult Function( TryonStatus status)  rendering,required TResult Function( TryonStatus status)  complete,required TResult Function()  failed,}) {final _that = this;
switch (_that) {
case TryonChecking():
return checking();case TryonNone():
return none();case TryonRendering():
return rendering(_that.status);case TryonComplete():
return complete(_that.status);case TryonFailed():
return failed();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  checking,TResult? Function()?  none,TResult? Function( TryonStatus status)?  rendering,TResult? Function( TryonStatus status)?  complete,TResult? Function()?  failed,}) {final _that = this;
switch (_that) {
case TryonChecking() when checking != null:
return checking();case TryonNone() when none != null:
return none();case TryonRendering() when rendering != null:
return rendering(_that.status);case TryonComplete() when complete != null:
return complete(_that.status);case TryonFailed() when failed != null:
return failed();case _:
  return null;

}
}

}

/// @nodoc


class TryonChecking implements TryonPhase {
  const TryonChecking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonChecking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TryonPhase.checking()';
}


}




/// @nodoc


class TryonNone implements TryonPhase {
  const TryonNone();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonNone);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TryonPhase.none()';
}


}




/// @nodoc


class TryonRendering implements TryonPhase {
  const TryonRendering(this.status);
  

 final  TryonStatus status;

/// Create a copy of TryonPhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonRenderingCopyWith<TryonRendering> get copyWith => _$TryonRenderingCopyWithImpl<TryonRendering>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonRendering&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status);
}

@override
String toString() {
    return 'TryonPhase.rendering(status: $status)';
}


}

/// @nodoc
abstract mixin class $TryonRenderingCopyWith<$Res> implements $TryonPhaseCopyWith<$Res> {
  factory $TryonRenderingCopyWith(TryonRendering value, $Res Function(TryonRendering) _then) = _$TryonRenderingCopyWithImpl;
@useResult
$Res call({
 TryonStatus status
});


$TryonStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$TryonRenderingCopyWithImpl<$Res>
    implements $TryonRenderingCopyWith<$Res> {
  _$TryonRenderingCopyWithImpl(this._self, this._then);

  final TryonRendering _self;
  final $Res Function(TryonRendering) _then;

/// Create a copy of TryonPhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,}) {
  return _then(TryonRendering(
null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TryonStatus,
  ));
}

/// Create a copy of TryonPhase
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryonStatusCopyWith<$Res> get status {
  
  return $TryonStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

/// @nodoc


class TryonComplete implements TryonPhase {
  const TryonComplete(this.status);
  

 final  TryonStatus status;

/// Create a copy of TryonPhase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonCompleteCopyWith<TryonComplete> get copyWith => _$TryonCompleteCopyWithImpl<TryonComplete>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonComplete&&(identical(other.status, status) || other.status == status));
}


@override
int get hashCode {
    return Object.hash(runtimeType,status);
}

@override
String toString() {
    return 'TryonPhase.complete(status: $status)';
}


}

/// @nodoc
abstract mixin class $TryonCompleteCopyWith<$Res> implements $TryonPhaseCopyWith<$Res> {
  factory $TryonCompleteCopyWith(TryonComplete value, $Res Function(TryonComplete) _then) = _$TryonCompleteCopyWithImpl;
@useResult
$Res call({
 TryonStatus status
});


$TryonStatusCopyWith<$Res> get status;

}
/// @nodoc
class _$TryonCompleteCopyWithImpl<$Res>
    implements $TryonCompleteCopyWith<$Res> {
  _$TryonCompleteCopyWithImpl(this._self, this._then);

  final TryonComplete _self;
  final $Res Function(TryonComplete) _then;

/// Create a copy of TryonPhase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? status = null,}) {
  return _then(TryonComplete(
null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TryonStatus,
  ));
}

/// Create a copy of TryonPhase
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$TryonStatusCopyWith<$Res> get status {
  
  return $TryonStatusCopyWith<$Res>(_self.status, (value) {
    return _then(_self.copyWith(status: value));
  });
}
}

/// @nodoc


class TryonFailed implements TryonPhase {
  const TryonFailed();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonFailed);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'TryonPhase.failed()';
}


}




// dart format on
