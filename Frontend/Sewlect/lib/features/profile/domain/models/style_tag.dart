import 'package:freezed_annotation/freezed_annotation.dart';

part 'style_tag.freezed.dart';

@freezed
abstract class StyleTag with _$StyleTag {
  const factory({required String id, required String name}) = _StyleTag;
}
