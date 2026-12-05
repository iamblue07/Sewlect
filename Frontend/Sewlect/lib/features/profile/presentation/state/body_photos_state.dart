import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/photo_type.dart';

part 'body_photos_state.freezed.dart';

@freezed
abstract class BodyPhotosState with _$BodyPhotosState {
  const factory({
    @Default(<PhotoType, Uri>{}) Map<PhotoType, Uri> urls,
    PhotoType? replacing,
  }) = _BodyPhotosState;

  const new _();

  Uri? get front => urls[PhotoType.front];

  Uri? get back => urls[PhotoType.back];
}
