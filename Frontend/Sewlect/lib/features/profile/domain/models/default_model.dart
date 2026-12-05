import 'package:freezed_annotation/freezed_annotation.dart';

part 'default_model.freezed.dart';

@freezed
abstract class DefaultModel with _$DefaultModel {
  const factory({required String id, required String imagePath}) =
      _DefaultModel;
}
