// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stylist_search.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StylistSearch {

 String get id; int get position; String get title; bool get forSomeoneElse; SearchStatus get status; List<Outfit> get outfits;
/// Create a copy of StylistSearch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StylistSearchCopyWith<StylistSearch> get copyWith => _$StylistSearchCopyWithImpl<StylistSearch>(this as StylistSearch, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StylistSearch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StylistSearch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.forSomeoneElse, _this.forSomeoneElse) || other.forSomeoneElse == _this.forSomeoneElse)&&(identical(other.status, _this.status) || other.status == _this.status)&&const DeepCollectionEquality().equals(other.outfits, _this.outfits));
}


@override
int get hashCode {
  final _this = this as StylistSearch;
  return Object.hash(runtimeType,_this.id,_this.position,_this.title,_this.forSomeoneElse,_this.status,const DeepCollectionEquality().hash(_this.outfits));
}

@override
String toString() {
  final _this = this as StylistSearch;
  return 'StylistSearch(id: ${_this.id}, position: ${_this.position}, title: ${_this.title}, forSomeoneElse: ${_this.forSomeoneElse}, status: ${_this.status}, outfits: ${_this.outfits})';
}


}

/// @nodoc
abstract mixin class $StylistSearchCopyWith<$Res>  {
  factory $StylistSearchCopyWith(StylistSearch value, $Res Function(StylistSearch) _then) = _$StylistSearchCopyWithImpl;
@useResult
$Res call({
 String id, int position, String title, bool forSomeoneElse, SearchStatus status, List<Outfit> outfits
});




}
/// @nodoc
class _$StylistSearchCopyWithImpl<$Res>
    implements $StylistSearchCopyWith<$Res> {
  _$StylistSearchCopyWithImpl(this._self, this._then);

  final StylistSearch _self;
  final $Res Function(StylistSearch) _then;

/// Create a copy of StylistSearch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? position = null,Object? title = null,Object? forSomeoneElse = null,Object? status = null,Object? outfits = null,}) {
  return _then(StylistSearch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SearchStatus,outfits: null == outfits ? _self.outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,
  ));
}

}


/// Adds pattern-matching-related methods to [StylistSearch].
extension StylistSearchPatterns on StylistSearch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StylistSearch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StylistSearch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StylistSearch value)  $default,){
final _that = this;
switch (_that) {
case _StylistSearch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StylistSearch value)?  $default,){
final _that = this;
switch (_that) {
case _StylistSearch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int position,  String title,  bool forSomeoneElse,  SearchStatus status,  List<Outfit> outfits)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StylistSearch() when $default != null:
return $default(_that.id,_that.position,_that.title,_that.forSomeoneElse,_that.status,_that.outfits);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int position,  String title,  bool forSomeoneElse,  SearchStatus status,  List<Outfit> outfits)  $default,) {final _that = this;
switch (_that) {
case _StylistSearch():
return $default(_that.id,_that.position,_that.title,_that.forSomeoneElse,_that.status,_that.outfits);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int position,  String title,  bool forSomeoneElse,  SearchStatus status,  List<Outfit> outfits)?  $default,) {final _that = this;
switch (_that) {
case _StylistSearch() when $default != null:
return $default(_that.id,_that.position,_that.title,_that.forSomeoneElse,_that.status,_that.outfits);case _:
  return null;

}
}

}

/// @nodoc


class _StylistSearch implements StylistSearch {
  const _StylistSearch({required this.id, required this.position, required this.title, required this.forSomeoneElse, required this.status, required  List<Outfit> outfits}): _outfits = outfits;
  

@override final  String id;
@override final  int position;
@override final  String title;
@override final  bool forSomeoneElse;
@override final  SearchStatus status;
 final  List<Outfit> _outfits;
@override List<Outfit> get outfits {
  if (_outfits is EqualUnmodifiableListView) return _outfits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_outfits);
}


/// Create a copy of StylistSearch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StylistSearchCopyWith<_StylistSearch> get copyWith => __$StylistSearchCopyWithImpl<_StylistSearch>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StylistSearch&&(identical(other.id, id) || other.id == id)&&(identical(other.position, position) || other.position == position)&&(identical(other.title, title) || other.title == title)&&(identical(other.forSomeoneElse, forSomeoneElse) || other.forSomeoneElse == forSomeoneElse)&&(identical(other.status, status) || other.status == status)&&const DeepCollectionEquality().equals(other.outfits, _outfits));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,position,title,forSomeoneElse,status,const DeepCollectionEquality().hash(_outfits));
}

@override
String toString() {
    return 'StylistSearch(id: $id, position: $position, title: $title, forSomeoneElse: $forSomeoneElse, status: $status, outfits: $outfits)';
}


}

/// @nodoc
abstract mixin class _$StylistSearchCopyWith<$Res> implements $StylistSearchCopyWith<$Res> {
  factory _$StylistSearchCopyWith(_StylistSearch value, $Res Function(_StylistSearch) _then) = __$StylistSearchCopyWithImpl;
@override @useResult
$Res call({
 String id, int position, String title, bool forSomeoneElse, SearchStatus status, List<Outfit> outfits
});




}
/// @nodoc
class __$StylistSearchCopyWithImpl<$Res>
    implements _$StylistSearchCopyWith<$Res> {
  __$StylistSearchCopyWithImpl(this._self, this._then);

  final _StylistSearch _self;
  final $Res Function(_StylistSearch) _then;

/// Create a copy of StylistSearch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? position = null,Object? title = null,Object? forSomeoneElse = null,Object? status = null,Object? outfits = null,}) {
  return _then(_StylistSearch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,forSomeoneElse: null == forSomeoneElse ? _self.forSomeoneElse : forSomeoneElse // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as SearchStatus,outfits: null == outfits ? _self._outfits : outfits // ignore: cast_nullable_to_non_nullable
as List<Outfit>,
  ));
}


}

// dart format on
