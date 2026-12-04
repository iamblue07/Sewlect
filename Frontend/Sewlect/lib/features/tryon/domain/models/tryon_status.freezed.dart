// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'tryon_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TryonStatus {

 String get requestId; TryonRequestStatus get status; int get totalSteps; int get completedSteps; Uri? get resultImageUrl; String? get currentProductId;
/// Create a copy of TryonStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TryonStatusCopyWith<TryonStatus> get copyWith => _$TryonStatusCopyWithImpl<TryonStatus>(this as TryonStatus, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TryonStatus;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TryonStatus&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.totalSteps, _this.totalSteps) || other.totalSteps == _this.totalSteps)&&(identical(other.completedSteps, _this.completedSteps) || other.completedSteps == _this.completedSteps)&&(identical(other.resultImageUrl, _this.resultImageUrl) || other.resultImageUrl == _this.resultImageUrl)&&(identical(other.currentProductId, _this.currentProductId) || other.currentProductId == _this.currentProductId));
}


@override
int get hashCode {
  final _this = this as TryonStatus;
  return Object.hash(runtimeType,_this.requestId,_this.status,_this.totalSteps,_this.completedSteps,_this.resultImageUrl,_this.currentProductId);
}

@override
String toString() {
  final _this = this as TryonStatus;
  return 'TryonStatus(requestId: ${_this.requestId}, status: ${_this.status}, totalSteps: ${_this.totalSteps}, completedSteps: ${_this.completedSteps}, resultImageUrl: ${_this.resultImageUrl}, currentProductId: ${_this.currentProductId})';
}


}

/// @nodoc
abstract mixin class $TryonStatusCopyWith<$Res>  {
  factory $TryonStatusCopyWith(TryonStatus value, $Res Function(TryonStatus) _then) = _$TryonStatusCopyWithImpl;
@useResult
$Res call({
 String requestId, TryonRequestStatus status, int totalSteps, int completedSteps, Uri? resultImageUrl, String? currentProductId
});




}
/// @nodoc
class _$TryonStatusCopyWithImpl<$Res>
    implements $TryonStatusCopyWith<$Res> {
  _$TryonStatusCopyWithImpl(this._self, this._then);

  final TryonStatus _self;
  final $Res Function(TryonStatus) _then;

/// Create a copy of TryonStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? requestId = null,Object? status = null,Object? totalSteps = null,Object? completedSteps = null,Object? resultImageUrl = freezed,Object? currentProductId = freezed,}) {
  return _then(TryonStatus(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TryonRequestStatus,totalSteps: null == totalSteps ? _self.totalSteps : totalSteps // ignore: cast_nullable_to_non_nullable
as int,completedSteps: null == completedSteps ? _self.completedSteps : completedSteps // ignore: cast_nullable_to_non_nullable
as int,resultImageUrl: freezed == resultImageUrl ? _self.resultImageUrl : resultImageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,currentProductId: freezed == currentProductId ? _self.currentProductId : currentProductId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [TryonStatus].
extension TryonStatusPatterns on TryonStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TryonStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TryonStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TryonStatus value)  $default,){
final _that = this;
switch (_that) {
case _TryonStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TryonStatus value)?  $default,){
final _that = this;
switch (_that) {
case _TryonStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String requestId,  TryonRequestStatus status,  int totalSteps,  int completedSteps,  Uri? resultImageUrl,  String? currentProductId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TryonStatus() when $default != null:
return $default(_that.requestId,_that.status,_that.totalSteps,_that.completedSteps,_that.resultImageUrl,_that.currentProductId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String requestId,  TryonRequestStatus status,  int totalSteps,  int completedSteps,  Uri? resultImageUrl,  String? currentProductId)  $default,) {final _that = this;
switch (_that) {
case _TryonStatus():
return $default(_that.requestId,_that.status,_that.totalSteps,_that.completedSteps,_that.resultImageUrl,_that.currentProductId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String requestId,  TryonRequestStatus status,  int totalSteps,  int completedSteps,  Uri? resultImageUrl,  String? currentProductId)?  $default,) {final _that = this;
switch (_that) {
case _TryonStatus() when $default != null:
return $default(_that.requestId,_that.status,_that.totalSteps,_that.completedSteps,_that.resultImageUrl,_that.currentProductId);case _:
  return null;

}
}

}

/// @nodoc


class _TryonStatus extends TryonStatus {
  const _TryonStatus({required this.requestId, required this.status, required this.totalSteps, required this.completedSteps, this.resultImageUrl, this.currentProductId}): super._();
  

@override final  String requestId;
@override final  TryonRequestStatus status;
@override final  int totalSteps;
@override final  int completedSteps;
@override final  Uri? resultImageUrl;
@override final  String? currentProductId;

/// Create a copy of TryonStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TryonStatusCopyWith<_TryonStatus> get copyWith => __$TryonStatusCopyWithImpl<_TryonStatus>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TryonStatus&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.status, status) || other.status == status)&&(identical(other.totalSteps, totalSteps) || other.totalSteps == totalSteps)&&(identical(other.completedSteps, completedSteps) || other.completedSteps == completedSteps)&&(identical(other.resultImageUrl, resultImageUrl) || other.resultImageUrl == resultImageUrl)&&(identical(other.currentProductId, currentProductId) || other.currentProductId == currentProductId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,requestId,status,totalSteps,completedSteps,resultImageUrl,currentProductId);
}

@override
String toString() {
    return 'TryonStatus(requestId: $requestId, status: $status, totalSteps: $totalSteps, completedSteps: $completedSteps, resultImageUrl: $resultImageUrl, currentProductId: $currentProductId)';
}


}

/// @nodoc
abstract mixin class _$TryonStatusCopyWith<$Res> implements $TryonStatusCopyWith<$Res> {
  factory _$TryonStatusCopyWith(_TryonStatus value, $Res Function(_TryonStatus) _then) = __$TryonStatusCopyWithImpl;
@override @useResult
$Res call({
 String requestId, TryonRequestStatus status, int totalSteps, int completedSteps, Uri? resultImageUrl, String? currentProductId
});




}
/// @nodoc
class __$TryonStatusCopyWithImpl<$Res>
    implements _$TryonStatusCopyWith<$Res> {
  __$TryonStatusCopyWithImpl(this._self, this._then);

  final _TryonStatus _self;
  final $Res Function(_TryonStatus) _then;

/// Create a copy of TryonStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? requestId = null,Object? status = null,Object? totalSteps = null,Object? completedSteps = null,Object? resultImageUrl = freezed,Object? currentProductId = freezed,}) {
  return _then(_TryonStatus(
requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TryonRequestStatus,totalSteps: null == totalSteps ? _self.totalSteps : totalSteps // ignore: cast_nullable_to_non_nullable
as int,completedSteps: null == completedSteps ? _self.completedSteps : completedSteps // ignore: cast_nullable_to_non_nullable
as int,resultImageUrl: freezed == resultImageUrl ? _self.resultImageUrl : resultImageUrl // ignore: cast_nullable_to_non_nullable
as Uri?,currentProductId: freezed == currentProductId ? _self.currentProductId : currentProductId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
