import 'package:sewlect/features/profile/domain/models/avatar.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension AvatarResponseMapper on api.AvatarResponse {
  Avatar toDomain() =>
      Avatar(url: Uri.parse(url), updatedAt: updatedAt.toUtc());
}
