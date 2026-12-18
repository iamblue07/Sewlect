// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_user_page.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminUserPage {

 List<AdminUser> get items; int get page; int get totalPages; int get totalElements;
/// Create a copy of AdminUserPage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminUserPageCopyWith<AdminUserPage> get copyWith => _$AdminUserPageCopyWithImpl<AdminUserPage>(this as AdminUserPage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminUserPage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminUserPage&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.page, _this.page) || other.page == _this.page)&&(identical(other.totalPages, _this.totalPages) || other.totalPages == _this.totalPages)&&(identical(other.totalElements, _this.totalElements) || other.totalElements == _this.totalElements));
}


@override
int get hashCode {
  final _this = this as AdminUserPage;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),_this.page,_this.totalPages,_this.totalElements);
}

@override
String toString() {
  final _this = this as AdminUserPage;
  return 'AdminUserPage(items: ${_this.items}, page: ${_this.page}, totalPages: ${_this.totalPages}, totalElements: ${_this.totalElements})';
}


}

/// @nodoc
abstract mixin class $AdminUserPageCopyWith<$Res>  {
  factory $AdminUserPageCopyWith(AdminUserPage value, $Res Function(AdminUserPage) _then) = _$AdminUserPageCopyWithImpl;
@useResult
$Res call({
 List<AdminUser> items, int page, int totalPages, int totalElements
});




}
/// @nodoc
class _$AdminUserPageCopyWithImpl<$Res>
    implements $AdminUserPageCopyWith<$Res> {
  _$AdminUserPageCopyWithImpl(this._self, this._then);

  final AdminUserPage _self;
  final $Res Function(AdminUserPage) _then;

/// Create a copy of AdminUserPage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? page = null,Object? totalPages = null,Object? totalElements = null,}) {
  return _then(AdminUserPage(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<AdminUser>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,totalElements: null == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AdminUserPage].
extension AdminUserPagePatterns on AdminUserPage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminUserPage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminUserPage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminUserPage value)  $default,){
final _that = this;
switch (_that) {
case _AdminUserPage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminUserPage value)?  $default,){
final _that = this;
switch (_that) {
case _AdminUserPage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<AdminUser> items,  int page,  int totalPages,  int totalElements)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminUserPage() when $default != null:
return $default(_that.items,_that.page,_that.totalPages,_that.totalElements);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<AdminUser> items,  int page,  int totalPages,  int totalElements)  $default,) {final _that = this;
switch (_that) {
case _AdminUserPage():
return $default(_that.items,_that.page,_that.totalPages,_that.totalElements);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<AdminUser> items,  int page,  int totalPages,  int totalElements)?  $default,) {final _that = this;
switch (_that) {
case _AdminUserPage() when $default != null:
return $default(_that.items,_that.page,_that.totalPages,_that.totalElements);case _:
  return null;

}
}

}

/// @nodoc


class _AdminUserPage extends AdminUserPage {
  const _AdminUserPage({required  List<AdminUser> items, required this.page, required this.totalPages, required this.totalElements}): _items = items,super._();
  

 final  List<AdminUser> _items;
@override List<AdminUser> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

@override final  int page;
@override final  int totalPages;
@override final  int totalElements;

/// Create a copy of AdminUserPage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminUserPageCopyWith<_AdminUserPage> get copyWith => __$AdminUserPageCopyWithImpl<_AdminUserPage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminUserPage&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.page, page) || other.page == page)&&(identical(other.totalPages, totalPages) || other.totalPages == totalPages)&&(identical(other.totalElements, totalElements) || other.totalElements == totalElements));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),page,totalPages,totalElements);
}

@override
String toString() {
    return 'AdminUserPage(items: $items, page: $page, totalPages: $totalPages, totalElements: $totalElements)';
}


}

/// @nodoc
abstract mixin class _$AdminUserPageCopyWith<$Res> implements $AdminUserPageCopyWith<$Res> {
  factory _$AdminUserPageCopyWith(_AdminUserPage value, $Res Function(_AdminUserPage) _then) = __$AdminUserPageCopyWithImpl;
@override @useResult
$Res call({
 List<AdminUser> items, int page, int totalPages, int totalElements
});




}
/// @nodoc
class __$AdminUserPageCopyWithImpl<$Res>
    implements _$AdminUserPageCopyWith<$Res> {
  __$AdminUserPageCopyWithImpl(this._self, this._then);

  final _AdminUserPage _self;
  final $Res Function(_AdminUserPage) _then;

/// Create a copy of AdminUserPage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? page = null,Object? totalPages = null,Object? totalElements = null,}) {
  return _then(_AdminUserPage(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<AdminUser>,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,totalPages: null == totalPages ? _self.totalPages : totalPages // ignore: cast_nullable_to_non_nullable
as int,totalElements: null == totalElements ? _self.totalElements : totalElements // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
