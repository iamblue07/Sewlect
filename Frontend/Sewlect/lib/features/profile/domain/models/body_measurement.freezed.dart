// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'body_measurement.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BodyMeasurement {

 double get value; MeasurementKind get kind;



@override
bool operator ==(Object other) {
  final _this = this as BodyMeasurement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BodyMeasurement&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.kind, _this.kind) || other.kind == _this.kind));
}


@override
int get hashCode {
  final _this = this as BodyMeasurement;
  return Object.hash(runtimeType,_this.value,_this.kind);
}

@override
String toString() {
  final _this = this as BodyMeasurement;
  return 'BodyMeasurement(value: ${_this.value}, kind: ${_this.kind})';
}


}





/// @nodoc


class _BodyMeasurement implements BodyMeasurement {
  const _BodyMeasurement({required this.value, required this.kind});
  

@override final  double value;
@override final  MeasurementKind kind;




@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BodyMeasurement&&(identical(other.value, value) || other.value == value)&&(identical(other.kind, kind) || other.kind == kind));
}


@override
int get hashCode {
    return Object.hash(runtimeType,value,kind);
}

@override
String toString() {
    return 'BodyMeasurement._valid(value: $value, kind: $kind)';
}


}




// dart format on
