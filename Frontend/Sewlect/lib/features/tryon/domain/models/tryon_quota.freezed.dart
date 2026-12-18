// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_quota.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonQuota {

 int get limit; int get remaining; DateTime? get resetsAt; bool get freeTryonAvailable;
/// Create a copy of TryonQuota
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonQuotaCopyWith<TryonQuota> get copyWith => _$TryonQuotaCopyWithImpl<TryonQuota>(this as TryonQuota, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonQuota;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonQuota&&(identical(other.limit, _this.limit) || other.limit == _this.limit)&&(identical(other.remaining, _this.remaining) || other.remaining == _this.remaining)&&(identical(other.resetsAt, _this.resetsAt) || other.resetsAt == _this.resetsAt)&&(identical(other.freeTryonAvailable, _this.freeTryonAvailable) || other.freeTryonAvailable == _this.freeTryonAvailable));
}


@override
int get hashCode {
  final _this = this as TryonQuota;
  return Object.hash(runtimeType,_this.limit,_this.remaining,_this.resetsAt,_this.freeTryonAvailable);
}

@override
String toString() {
  final _this = this as TryonQuota;
  return 'TryonQuota(limit: ${_this.limit}, remaining: ${_this.remaining}, resetsAt: ${_this.resetsAt}, freeTryonAvailable: ${_this.freeTryonAvailable})';
}


}

/// @nodoc
abstract mixin class $TryonQuotaCopyWith<$Res>  {
  factory $TryonQuotaCopyWith(TryonQuota value, $Res Function(TryonQuota) _then) = _$TryonQuotaCopyWithImpl;
@useResult
$Res call({
 int limit, int remaining, DateTime? resetsAt, bool freeTryonAvailable
});




}
/// @nodoc
class _$TryonQuotaCopyWithImpl<$Res>
    implements $TryonQuotaCopyWith<$Res> {
  _$TryonQuotaCopyWithImpl(this._self, this._then);

  final TryonQuota _self;
  final $Res Function(TryonQuota) _then;

/// Create a copy of TryonQuota
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? limit = null,Object? remaining = null,Object? resetsAt = freezed,Object? freeTryonAvailable = null,}) {
  return _then(TryonQuota(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,resetsAt: freezed == resetsAt ? _self.resetsAt : resetsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeTryonAvailable: null == freeTryonAvailable ? _self.freeTryonAvailable : freeTryonAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TryonQuota].
extension TryonQuotaPatterns on TryonQuota {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonQuota value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonQuota() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonQuota value)  $default,){
final _that = this;
switch (_that) {
case _TryonQuota():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonQuota value)?  $default,){
final _that = this;
switch (_that) {
case _TryonQuota() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int limit,  int remaining,  DateTime? resetsAt,  bool freeTryonAvailable)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonQuota() when $default != null:
return $default(_that.limit,_that.remaining,_that.resetsAt,_that.freeTryonAvailable);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int limit,  int remaining,  DateTime? resetsAt,  bool freeTryonAvailable)  $default,) {final _that = this;
switch (_that) {
case _TryonQuota():
return $default(_that.limit,_that.remaining,_that.resetsAt,_that.freeTryonAvailable);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int limit,  int remaining,  DateTime? resetsAt,  bool freeTryonAvailable)?  $default,) {final _that = this;
switch (_that) {
case _TryonQuota() when $default != null:
return $default(_that.limit,_that.remaining,_that.resetsAt,_that.freeTryonAvailable);case _:
  return null;

}
}

}

/// @nodoc


class _TryonQuota extends TryonQuota {
  const _TryonQuota({required this.limit, required this.remaining, this.resetsAt, this.freeTryonAvailable = false}): super._();
  

@override final  int limit;
@override final  int remaining;
@override final  DateTime? resetsAt;
@override@JsonKey() final  bool freeTryonAvailable;

/// Create a copy of TryonQuota
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonQuotaCopyWith<_TryonQuota> get copyWith => __$TryonQuotaCopyWithImpl<_TryonQuota>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonQuota&&(identical(other.limit, limit) || other.limit == limit)&&(identical(other.remaining, remaining) || other.remaining == remaining)&&(identical(other.resetsAt, resetsAt) || other.resetsAt == resetsAt)&&(identical(other.freeTryonAvailable, freeTryonAvailable) || other.freeTryonAvailable == freeTryonAvailable));
}


@override
int get hashCode {
    return Object.hash(runtimeType,limit,remaining,resetsAt,freeTryonAvailable);
}

@override
String toString() {
    return 'TryonQuota(limit: $limit, remaining: $remaining, resetsAt: $resetsAt, freeTryonAvailable: $freeTryonAvailable)';
}


}

/// @nodoc
abstract mixin class _$TryonQuotaCopyWith<$Res> implements $TryonQuotaCopyWith<$Res> {
  factory _$TryonQuotaCopyWith(_TryonQuota value, $Res Function(_TryonQuota) _then) = __$TryonQuotaCopyWithImpl;
@override @useResult
$Res call({
 int limit, int remaining, DateTime? resetsAt, bool freeTryonAvailable
});




}
/// @nodoc
class __$TryonQuotaCopyWithImpl<$Res>
    implements _$TryonQuotaCopyWith<$Res> {
  __$TryonQuotaCopyWithImpl(this._self, this._then);

  final _TryonQuota _self;
  final $Res Function(_TryonQuota) _then;

/// Create a copy of TryonQuota
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? limit = null,Object? remaining = null,Object? resetsAt = freezed,Object? freeTryonAvailable = null,}) {
  return _then(_TryonQuota(
limit: null == limit ? _self.limit : limit // ignore: cast_nullable_to_non_nullable
as int,remaining: null == remaining ? _self.remaining : remaining // ignore: cast_nullable_to_non_nullable
as int,resetsAt: freezed == resetsAt ? _self.resetsAt : resetsAt // ignore: cast_nullable_to_non_nullable
as DateTime?,freeTryonAvailable: null == freeTryonAvailable ? _self.freeTryonAvailable : freeTryonAvailable // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
