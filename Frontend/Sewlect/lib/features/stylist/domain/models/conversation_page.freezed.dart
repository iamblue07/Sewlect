// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'conversation_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ConversationPage {

 List<ConversationSummary> get items; int get pageIndex; bool get hasMore;
/// Create a copy of ConversationPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ConversationPageCopyWith<ConversationPage> get copyWith => _$ConversationPageCopyWithImpl<ConversationPage>(this as ConversationPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ConversationPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ConversationPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.pageIndex, _this.pageIndex) || other.pageIndex == _this.pageIndex)&&(identical(other.hasMore, _this.hasMore) || other.hasMore == _this.hasMore));
}


@override
int get hashCode {
  final _this = this as ConversationPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.pageIndex,_this.hasMore);
}

@override
String toString() {
  final _this = this as ConversationPage;
  return 'ConversationPage(items: ${_this.items}, pageIndex: ${_this.pageIndex}, hasMore: ${_this.hasMore})';
}


}

/// @nodoc
abstract mixin class $ConversationPageCopyWith<$Res>  {
  factory $ConversationPageCopyWith(ConversationPage value, $Res Function(ConversationPage) _then) = _$ConversationPageCopyWithImpl;
@useResult
$Res call({
 List<ConversationSummary> items, int pageIndex, bool hasMore
});




}
/// @nodoc
class _$ConversationPageCopyWithImpl<$Res>
    implements $ConversationPageCopyWith<$Res> {
  _$ConversationPageCopyWithImpl(this._self, this._then);

  final ConversationPage _self;
  final $Res Function(ConversationPage) _then;

/// Create a copy of ConversationPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? pageIndex = null,Object? hasMore = null,}) {
  return _then(ConversationPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<ConversationSummary>,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ConversationPage].
extension ConversationPagePatterns on ConversationPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ConversationPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ConversationPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ConversationPage value)  $default,){
final _that = this;
switch (_that) {
case _ConversationPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ConversationPage value)?  $default,){
final _that = this;
switch (_that) {
case _ConversationPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ConversationSummary> items,  int pageIndex,  bool hasMore)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ConversationPage() when $default != null:
return $default(_that.items,_that.pageIndex,_that.hasMore);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ConversationSummary> items,  int pageIndex,  bool hasMore)  $default,) {final _that = this;
switch (_that) {
case _ConversationPage():
return $default(_that.items,_that.pageIndex,_that.hasMore);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ConversationSummary> items,  int pageIndex,  bool hasMore)?  $default,) {final _that = this;
switch (_that) {
case _ConversationPage() when $default != null:
return $default(_that.items,_that.pageIndex,_that.hasMore);case _:
  return null;

}
}

}

/// @nodoc


class _ConversationPage implements ConversationPage {
  const _ConversationPage({required  List<ConversationSummary> items, required this.pageIndex, required this.hasMore}): _items = items;
  

 final  List<ConversationSummary> _items;
@override List<ConversationSummary> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int pageIndex;
@override final  bool hasMore;

/// Create a copy of ConversationPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ConversationPageCopyWith<_ConversationPage> get copyWith => __$ConversationPageCopyWithImpl<_ConversationPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ConversationPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.pageIndex, pageIndex) || other.pageIndex == pageIndex)&&(identical(other.hasMore, hasMore) || other.hasMore == hasMore));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),pageIndex,hasMore);
}

@override
String toString() {
    return 'ConversationPage(items: $items, pageIndex: $pageIndex, hasMore: $hasMore)';
}


}

/// @nodoc
abstract mixin class _$ConversationPageCopyWith<$Res> implements $ConversationPageCopyWith<$Res> {
  factory _$ConversationPageCopyWith(_ConversationPage value, $Res Function(_ConversationPage) _then) = __$ConversationPageCopyWithImpl;
@override @useResult
$Res call({
 List<ConversationSummary> items, int pageIndex, bool hasMore
});




}
/// @nodoc
class __$ConversationPageCopyWithImpl<$Res>
    implements _$ConversationPageCopyWith<$Res> {
  __$ConversationPageCopyWithImpl(this._self, this._then);

  final _ConversationPage _self;
  final $Res Function(_ConversationPage) _then;

/// Create a copy of ConversationPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? pageIndex = null,Object? hasMore = null,}) {
  return _then(_ConversationPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<ConversationSummary>,pageIndex: null == pageIndex ? _self.pageIndex : pageIndex // ignore: cast_nullable_to_non_nullable
as int,hasMore: null == hasMore ? _self.hasMore : hasMore // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
