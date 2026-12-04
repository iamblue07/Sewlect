// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'outfit_replacement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OutfitReplacement {

 String get previousId; Outfit get next;
/// Create a copy of OutfitReplacement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OutfitReplacementCopyWith<OutfitReplacement> get copyWith => _$OutfitReplacementCopyWithImpl<OutfitReplacement>(this as OutfitReplacement, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OutfitReplacement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OutfitReplacement&&(identical(other.previousId, _this.previousId) || other.previousId == _this.previousId)&&(identical(other.next, _this.next) || other.next == _this.next));
}


@override
int get hashCode {
  final _this = this as OutfitReplacement;
  return Object.hash(runtimeType,_this.previousId,_this.next);
}

@override
String toString() {
  final _this = this as OutfitReplacement;
  return 'OutfitReplacement(previousId: ${_this.previousId}, next: ${_this.next})';
}


}

/// @nodoc
abstract mixin class $OutfitReplacementCopyWith<$Res>  {
  factory $OutfitReplacementCopyWith(OutfitReplacement value, $Res Function(OutfitReplacement) _then) = _$OutfitReplacementCopyWithImpl;
@useResult
$Res call({
 String previousId, Outfit next
});


$OutfitCopyWith<$Res> get next;

}
/// @nodoc
class _$OutfitReplacementCopyWithImpl<$Res>
    implements $OutfitReplacementCopyWith<$Res> {
  _$OutfitReplacementCopyWithImpl(this._self, this._then);

  final OutfitReplacement _self;
  final $Res Function(OutfitReplacement) _then;

/// Create a copy of OutfitReplacement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? previousId = null,Object? next = null,}) {
  return _then(OutfitReplacement(
previousId: null == previousId ? _self.previousId : previousId // ignore: cast_nullable_to_non_nullable
as String,next: null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as Outfit,
  ));
}
/// Create a copy of OutfitReplacement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitCopyWith<$Res> get next {
  
  return $OutfitCopyWith<$Res>(_self.next, (value) {
    return _then(_self.copyWith(next: value));
  });
}
}


/// Adds pattern-matching-related methods to [OutfitReplacement].
extension OutfitReplacementPatterns on OutfitReplacement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OutfitReplacement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OutfitReplacement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OutfitReplacement value)  $default,){
final _that = this;
switch (_that) {
case _OutfitReplacement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OutfitReplacement value)?  $default,){
final _that = this;
switch (_that) {
case _OutfitReplacement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String previousId,  Outfit next)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OutfitReplacement() when $default != null:
return $default(_that.previousId,_that.next);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String previousId,  Outfit next)  $default,) {final _that = this;
switch (_that) {
case _OutfitReplacement():
return $default(_that.previousId,_that.next);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String previousId,  Outfit next)?  $default,) {final _that = this;
switch (_that) {
case _OutfitReplacement() when $default != null:
return $default(_that.previousId,_that.next);case _:
  return null;

}
}

}

/// @nodoc


class _OutfitReplacement implements OutfitReplacement {
  const _OutfitReplacement({required this.previousId, required this.next});
  

@override final  String previousId;
@override final  Outfit next;

/// Create a copy of OutfitReplacement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OutfitReplacementCopyWith<_OutfitReplacement> get copyWith => __$OutfitReplacementCopyWithImpl<_OutfitReplacement>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OutfitReplacement&&(identical(other.previousId, previousId) || other.previousId == previousId)&&(identical(other.next, next) || other.next == next));
}


@override
int get hashCode {
    return Object.hash(runtimeType,previousId,next);
}

@override
String toString() {
    return 'OutfitReplacement(previousId: $previousId, next: $next)';
}


}

/// @nodoc
abstract mixin class _$OutfitReplacementCopyWith<$Res> implements $OutfitReplacementCopyWith<$Res> {
  factory _$OutfitReplacementCopyWith(_OutfitReplacement value, $Res Function(_OutfitReplacement) _then) = __$OutfitReplacementCopyWithImpl;
@override @useResult
$Res call({
 String previousId, Outfit next
});


@override $OutfitCopyWith<$Res> get next;

}
/// @nodoc
class __$OutfitReplacementCopyWithImpl<$Res>
    implements _$OutfitReplacementCopyWith<$Res> {
  __$OutfitReplacementCopyWithImpl(this._self, this._then);

  final _OutfitReplacement _self;
  final $Res Function(_OutfitReplacement) _then;

/// Create a copy of OutfitReplacement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? previousId = null,Object? next = null,}) {
  return _then(_OutfitReplacement(
previousId: null == previousId ? _self.previousId : previousId // ignore: cast_nullable_to_non_nullable
as String,next: null == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as Outfit,
  ));
}

/// Create a copy of OutfitReplacement
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OutfitCopyWith<$Res> get next {
  
  return $OutfitCopyWith<$Res>(_self.next, (value) {
    return _then(_self.copyWith(next: value));
  });
}
}

// dart format on
