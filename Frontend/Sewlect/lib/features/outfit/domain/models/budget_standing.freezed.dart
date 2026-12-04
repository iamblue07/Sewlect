// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'budget_standing.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BudgetStanding {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetStanding);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BudgetStanding()';
}


}

/// @nodoc
class $BudgetStandingCopyWith<$Res>  {
$BudgetStandingCopyWith(BudgetStanding _, $Res Function(BudgetStanding) __);
}


/// Adds pattern-matching-related methods to [BudgetStanding].
extension BudgetStandingPatterns on BudgetStanding {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( BudgetUnder value)?  under,TResult Function( BudgetOn value)?  onBudget,TResult Function( BudgetOver value)?  over,required TResult orElse(),}){
final _that = this;
switch (_that) {
case BudgetUnder() when under != null:
return under(_that);case BudgetOn() when onBudget != null:
return onBudget(_that);case BudgetOver() when over != null:
return over(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( BudgetUnder value)  under,required TResult Function( BudgetOn value)  onBudget,required TResult Function( BudgetOver value)  over,}){
final _that = this;
switch (_that) {
case BudgetUnder():
return under(_that);case BudgetOn():
return onBudget(_that);case BudgetOver():
return over(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( BudgetUnder value)?  under,TResult? Function( BudgetOn value)?  onBudget,TResult? Function( BudgetOver value)?  over,}){
final _that = this;
switch (_that) {
case BudgetUnder() when under != null:
return under(_that);case BudgetOn() when onBudget != null:
return onBudget(_that);case BudgetOver() when over != null:
return over(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int amount)?  under,TResult Function()?  onBudget,TResult Function( int amount)?  over,required TResult orElse(),}) {final _that = this;
switch (_that) {
case BudgetUnder() when under != null:
return under(_that.amount);case BudgetOn() when onBudget != null:
return onBudget();case BudgetOver() when over != null:
return over(_that.amount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int amount)  under,required TResult Function()  onBudget,required TResult Function( int amount)  over,}) {final _that = this;
switch (_that) {
case BudgetUnder():
return under(_that.amount);case BudgetOn():
return onBudget();case BudgetOver():
return over(_that.amount);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int amount)?  under,TResult? Function()?  onBudget,TResult? Function( int amount)?  over,}) {final _that = this;
switch (_that) {
case BudgetUnder() when under != null:
return under(_that.amount);case BudgetOn() when onBudget != null:
return onBudget();case BudgetOver() when over != null:
return over(_that.amount);case _:
  return null;

}
}

}

/// @nodoc


class BudgetUnder implements BudgetStanding {
  const BudgetUnder(this.amount);
  

 final  int amount;

/// Create a copy of BudgetStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetUnderCopyWith<BudgetUnder> get copyWith => _$BudgetUnderCopyWithImpl<BudgetUnder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetUnder&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,amount);
}

@override
String toString() {
    return 'BudgetStanding.under(amount: $amount)';
}


}

/// @nodoc
abstract mixin class $BudgetUnderCopyWith<$Res> implements $BudgetStandingCopyWith<$Res> {
  factory $BudgetUnderCopyWith(BudgetUnder value, $Res Function(BudgetUnder) _then) = _$BudgetUnderCopyWithImpl;
@useResult
$Res call({
 int amount
});




}
/// @nodoc
class _$BudgetUnderCopyWithImpl<$Res>
    implements $BudgetUnderCopyWith<$Res> {
  _$BudgetUnderCopyWithImpl(this._self, this._then);

  final BudgetUnder _self;
  final $Res Function(BudgetUnder) _then;

/// Create a copy of BudgetStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amount = null,}) {
  return _then(BudgetUnder(
null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class BudgetOn implements BudgetStanding {
  const BudgetOn();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetOn);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'BudgetStanding.onBudget()';
}


}




/// @nodoc


class BudgetOver implements BudgetStanding {
  const BudgetOver(this.amount);
  

 final  int amount;

/// Create a copy of BudgetStanding
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BudgetOverCopyWith<BudgetOver> get copyWith => _$BudgetOverCopyWithImpl<BudgetOver>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is BudgetOver&&(identical(other.amount, amount) || other.amount == amount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,amount);
}

@override
String toString() {
    return 'BudgetStanding.over(amount: $amount)';
}


}

/// @nodoc
abstract mixin class $BudgetOverCopyWith<$Res> implements $BudgetStandingCopyWith<$Res> {
  factory $BudgetOverCopyWith(BudgetOver value, $Res Function(BudgetOver) _then) = _$BudgetOverCopyWithImpl;
@useResult
$Res call({
 int amount
});




}
/// @nodoc
class _$BudgetOverCopyWithImpl<$Res>
    implements $BudgetOverCopyWith<$Res> {
  _$BudgetOverCopyWithImpl(this._self, this._then);

  final BudgetOver _self;
  final $Res Function(BudgetOver) _then;

/// Create a copy of BudgetStanding
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? amount = null,}) {
  return _then(BudgetOver(
null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
