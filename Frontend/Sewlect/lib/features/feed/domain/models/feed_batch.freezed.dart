// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'feed_batch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedBatch {

 List<FeedItem> get items; String? get nextCursor;
/// Create a copy of FeedBatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedBatchCopyWith<FeedBatch> get copyWith => _$FeedBatchCopyWithImpl<FeedBatch>(this as FeedBatch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedBatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedBatch&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.nextCursor, _this.nextCursor) || other.nextCursor == _this.nextCursor));
}


@override
int get hashCode {
  final _this = this as FeedBatch;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.nextCursor);
}

@override
String toString() {
  final _this = this as FeedBatch;
  return 'FeedBatch(items: ${_this.items}, nextCursor: ${_this.nextCursor})';
}


}

/// @nodoc
abstract mixin class $FeedBatchCopyWith<$Res>  {
  factory $FeedBatchCopyWith(FeedBatch value, $Res Function(FeedBatch) _then) = _$FeedBatchCopyWithImpl;
@useResult
$Res call({
 List<FeedItem> items, String? nextCursor
});




}
/// @nodoc
class _$FeedBatchCopyWithImpl<$Res>
    implements $FeedBatchCopyWith<$Res> {
  _$FeedBatchCopyWithImpl(this._self, this._then);

  final FeedBatch _self;
  final $Res Function(FeedBatch) _then;

/// Create a copy of FeedBatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(FeedBatch(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<FeedItem>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedBatch].
extension FeedBatchPatterns on FeedBatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedBatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedBatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedBatch value)  $default,){
final _that = this;
switch (_that) {
case _FeedBatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedBatch value)?  $default,){
final _that = this;
switch (_that) {
case _FeedBatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<FeedItem> items,  String? nextCursor)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedBatch() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<FeedItem> items,  String? nextCursor)  $default,) {final _that = this;
switch (_that) {
case _FeedBatch():
return $default(_that.items,_that.nextCursor);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<FeedItem> items,  String? nextCursor)?  $default,) {final _that = this;
switch (_that) {
case _FeedBatch() when $default != null:
return $default(_that.items,_that.nextCursor);case _:
  return null;

}
}

}

/// @nodoc


class _FeedBatch implements FeedBatch {
  const _FeedBatch({required  List<FeedItem> items, this.nextCursor}): _items = items;
  

 final  List<FeedItem> _items;
@override List<FeedItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  String? nextCursor;

/// Create a copy of FeedBatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedBatchCopyWith<_FeedBatch> get copyWith => __$FeedBatchCopyWithImpl<_FeedBatch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedBatch&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.nextCursor, nextCursor) || other.nextCursor == nextCursor));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),nextCursor);
}

@override
String toString() {
    return 'FeedBatch(items: $items, nextCursor: $nextCursor)';
}


}

/// @nodoc
abstract mixin class _$FeedBatchCopyWith<$Res> implements $FeedBatchCopyWith<$Res> {
  factory _$FeedBatchCopyWith(_FeedBatch value, $Res Function(_FeedBatch) _then) = __$FeedBatchCopyWithImpl;
@override @useResult
$Res call({
 List<FeedItem> items, String? nextCursor
});




}
/// @nodoc
class __$FeedBatchCopyWithImpl<$Res>
    implements _$FeedBatchCopyWith<$Res> {
  __$FeedBatchCopyWithImpl(this._self, this._then);

  final _FeedBatch _self;
  final $Res Function(_FeedBatch) _then;

/// Create a copy of FeedBatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? nextCursor = freezed,}) {
  return _then(_FeedBatch(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<FeedItem>,nextCursor: freezed == nextCursor ? _self.nextCursor : nextCursor // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
