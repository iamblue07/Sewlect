// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonSummary {

 String get id; Uri get imageUrl; DateTime get completedAt; String? get outfitId;
/// Create a copy of TryonSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonSummaryCopyWith<TryonSummary> get copyWith => _$TryonSummaryCopyWithImpl<TryonSummary>(this as TryonSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonSummary&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.imageUrl, _this.imageUrl) || other.imageUrl == _this.imageUrl)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.outfitId, _this.outfitId) || other.outfitId == _this.outfitId));
}


@override
int get hashCode {
  final _this = this as TryonSummary;
  return Object.hash(runtimeType,_this.id,_this.imageUrl,_this.completedAt,_this.outfitId);
}

@override
String toString() {
  final _this = this as TryonSummary;
  return 'TryonSummary(id: ${_this.id}, imageUrl: ${_this.imageUrl}, completedAt: ${_this.completedAt}, outfitId: ${_this.outfitId})';
}


}

/// @nodoc
abstract mixin class $TryonSummaryCopyWith<$Res>  {
  factory $TryonSummaryCopyWith(TryonSummary value, $Res Function(TryonSummary) _then) = _$TryonSummaryCopyWithImpl;
@useResult
$Res call({
 String id, Uri imageUrl, DateTime completedAt, String? outfitId
});




}
/// @nodoc
class _$TryonSummaryCopyWithImpl<$Res>
    implements $TryonSummaryCopyWith<$Res> {
  _$TryonSummaryCopyWithImpl(this._self, this._then);

  final TryonSummary _self;
  final $Res Function(TryonSummary) _then;

/// Create a copy of TryonSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? imageUrl = null,Object? completedAt = null,Object? outfitId = freezed,}) {
  return _then(TryonSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,outfitId: freezed == outfitId ? _self.outfitId : outfitId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TryonSummary].
extension TryonSummaryPatterns on TryonSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonSummary value)  $default,){
final _that = this;
switch (_that) {
case _TryonSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonSummary value)?  $default,){
final _that = this;
switch (_that) {
case _TryonSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  Uri imageUrl,  DateTime completedAt,  String? outfitId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonSummary() when $default != null:
return $default(_that.id,_that.imageUrl,_that.completedAt,_that.outfitId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  Uri imageUrl,  DateTime completedAt,  String? outfitId)  $default,) {final _that = this;
switch (_that) {
case _TryonSummary():
return $default(_that.id,_that.imageUrl,_that.completedAt,_that.outfitId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  Uri imageUrl,  DateTime completedAt,  String? outfitId)?  $default,) {final _that = this;
switch (_that) {
case _TryonSummary() when $default != null:
return $default(_that.id,_that.imageUrl,_that.completedAt,_that.outfitId);case _:
  return null;

}
}

}

/// @nodoc


class _TryonSummary implements TryonSummary {
  const _TryonSummary({required this.id, required this.imageUrl, required this.completedAt, this.outfitId});
  

@override final  String id;
@override final  Uri imageUrl;
@override final  DateTime completedAt;
@override final  String? outfitId;

/// Create a copy of TryonSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonSummaryCopyWith<_TryonSummary> get copyWith => __$TryonSummaryCopyWithImpl<_TryonSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonSummary&&(identical(other.id, id) || other.id == id)&&(identical(other.imageUrl, imageUrl) || other.imageUrl == imageUrl)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.outfitId, outfitId) || other.outfitId == outfitId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,imageUrl,completedAt,outfitId);
}

@override
String toString() {
    return 'TryonSummary(id: $id, imageUrl: $imageUrl, completedAt: $completedAt, outfitId: $outfitId)';
}


}

/// @nodoc
abstract mixin class _$TryonSummaryCopyWith<$Res> implements $TryonSummaryCopyWith<$Res> {
  factory _$TryonSummaryCopyWith(_TryonSummary value, $Res Function(_TryonSummary) _then) = __$TryonSummaryCopyWithImpl;
@override @useResult
$Res call({
 String id, Uri imageUrl, DateTime completedAt, String? outfitId
});




}
/// @nodoc
class __$TryonSummaryCopyWithImpl<$Res>
    implements _$TryonSummaryCopyWith<$Res> {
  __$TryonSummaryCopyWithImpl(this._self, this._then);

  final _TryonSummary _self;
  final $Res Function(_TryonSummary) _then;

/// Create a copy of TryonSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? imageUrl = null,Object? completedAt = null,Object? outfitId = freezed,}) {
  return _then(_TryonSummary(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,imageUrl: null == imageUrl ? _self.imageUrl : imageUrl // ignore: cast_nullable_to_non_nullable
as Uri,completedAt: null == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime,outfitId: freezed == outfitId ? _self.outfitId : outfitId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
