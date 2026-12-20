// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'admin_users_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AdminUsersState {

 String get query; PagedListState<AdminUser> get users;/// A new search is out and these are still the earlier answers.
 bool get searching;/// The ids of the accounts whose role is being changed.
 Set<String> get changing;
/// Create a copy of AdminUsersState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AdminUsersStateCopyWith<AdminUsersState> get copyWith => _$AdminUsersStateCopyWithImpl<AdminUsersState>(this as AdminUsersState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AdminUsersState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AdminUsersState&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.users, _this.users) || other.users == _this.users)&&(identical(other.searching, _this.searching) || other.searching == _this.searching)&&const DeepCollectionEquality().equals(other.changing, _this.changing));
}


@override
int get hashCode {
  final _this = this as AdminUsersState;
  return Object.hash(runtimeType,_this.query,_this.users,_this.searching,const DeepCollectionEquality().hash(_this.changing));
}

@override
String toString() {
  final _this = this as AdminUsersState;
  return 'AdminUsersState(query: ${_this.query}, users: ${_this.users}, searching: ${_this.searching}, changing: ${_this.changing})';
}


}

/// @nodoc
abstract mixin class $AdminUsersStateCopyWith<$Res>  {
  factory $AdminUsersStateCopyWith(AdminUsersState value, $Res Function(AdminUsersState) _then) = _$AdminUsersStateCopyWithImpl;
@useResult
$Res call({
 String query, PagedListState<AdminUser> users, bool searching, Set<String> changing
});


$PagedListStateCopyWith<AdminUser, $Res> get users;

}
/// @nodoc
class _$AdminUsersStateCopyWithImpl<$Res>
    implements $AdminUsersStateCopyWith<$Res> {
  _$AdminUsersStateCopyWithImpl(this._self, this._then);

  final AdminUsersState _self;
  final $Res Function(AdminUsersState) _then;

/// Create a copy of AdminUsersState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? users = null,Object? searching = null,Object? changing = null,}) {
  return _then(AdminUsersState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as PagedListState<AdminUser>,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,changing: null == changing ? _self.changing : changing // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}
/// Create a copy of AdminUsersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<AdminUser, $Res> get users {
  
  return $PagedListStateCopyWith<AdminUser, $Res>(_self.users, (value) {
    return _then(_self.copyWith(users: value));
  });
}
}


/// Adds pattern-matching-related methods to [AdminUsersState].
extension AdminUsersStatePatterns on AdminUsersState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AdminUsersState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AdminUsersState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AdminUsersState value)  $default,){
final _that = this;
switch (_that) {
case _AdminUsersState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AdminUsersState value)?  $default,){
final _that = this;
switch (_that) {
case _AdminUsersState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  PagedListState<AdminUser> users,  bool searching,  Set<String> changing)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AdminUsersState() when $default != null:
return $default(_that.query,_that.users,_that.searching,_that.changing);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  PagedListState<AdminUser> users,  bool searching,  Set<String> changing)  $default,) {final _that = this;
switch (_that) {
case _AdminUsersState():
return $default(_that.query,_that.users,_that.searching,_that.changing);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  PagedListState<AdminUser> users,  bool searching,  Set<String> changing)?  $default,) {final _that = this;
switch (_that) {
case _AdminUsersState() when $default != null:
return $default(_that.query,_that.users,_that.searching,_that.changing);case _:
  return null;

}
}

}

/// @nodoc


class _AdminUsersState implements AdminUsersState {
  const _AdminUsersState({required this.query, required this.users, this.searching = false,  Set<String> changing = const <String>{}}): _changing = changing;
  

@override final  String query;
@override final  PagedListState<AdminUser> users;
/// A new search is out and these are still the earlier answers.
@override@JsonKey() final  bool searching;
/// The ids of the accounts whose role is being changed.
 final  Set<String> _changing;
/// The ids of the accounts whose role is being changed.
@override@JsonKey() Set<String> get changing {
  if (_changing is EqualUnmodifiableSetView) return _changing;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_changing);
}


/// Create a copy of AdminUsersState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AdminUsersStateCopyWith<_AdminUsersState> get copyWith => __$AdminUsersStateCopyWithImpl<_AdminUsersState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AdminUsersState&&(identical(other.query, query) || other.query == query)&&(identical(other.users, users) || other.users == users)&&(identical(other.searching, searching) || other.searching == searching)&&const DeepCollectionEquality().equals(other.changing, _changing));
}


@override
int get hashCode {
    return Object.hash(runtimeType,query,users,searching,const DeepCollectionEquality().hash(_changing));
}

@override
String toString() {
    return 'AdminUsersState(query: $query, users: $users, searching: $searching, changing: $changing)';
}


}

/// @nodoc
abstract mixin class _$AdminUsersStateCopyWith<$Res> implements $AdminUsersStateCopyWith<$Res> {
  factory _$AdminUsersStateCopyWith(_AdminUsersState value, $Res Function(_AdminUsersState) _then) = __$AdminUsersStateCopyWithImpl;
@override @useResult
$Res call({
 String query, PagedListState<AdminUser> users, bool searching, Set<String> changing
});


@override $PagedListStateCopyWith<AdminUser, $Res> get users;

}
/// @nodoc
class __$AdminUsersStateCopyWithImpl<$Res>
    implements _$AdminUsersStateCopyWith<$Res> {
  __$AdminUsersStateCopyWithImpl(this._self, this._then);

  final _AdminUsersState _self;
  final $Res Function(_AdminUsersState) _then;

/// Create a copy of AdminUsersState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? users = null,Object? searching = null,Object? changing = null,}) {
  return _then(_AdminUsersState(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,users: null == users ? _self.users : users // ignore: cast_nullable_to_non_nullable
as PagedListState<AdminUser>,searching: null == searching ? _self.searching : searching // ignore: cast_nullable_to_non_nullable
as bool,changing: null == changing ? _self._changing : changing // ignore: cast_nullable_to_non_nullable
as Set<String>,
  ));
}

/// Create a copy of AdminUsersState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PagedListStateCopyWith<AdminUser, $Res> get users {
  
  return $PagedListStateCopyWith<AdminUser, $Res>(_self.users, (value) {
    return _then(_self.copyWith(users: value));
  });
}
}

// dart format on
