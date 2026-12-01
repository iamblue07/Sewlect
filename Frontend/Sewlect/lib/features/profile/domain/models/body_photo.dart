import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/photo_type.dart';

part 'body_photo.freezed.dart';

@freezed
abstract class BodyPhoto with _$BodyPhoto {
  const factory({required PhotoType type, required Uri downloadUrl}) =
      _BodyPhoto;
}
