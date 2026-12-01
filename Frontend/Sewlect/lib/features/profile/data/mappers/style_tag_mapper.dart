import 'package:sewlect/features/profile/domain/models/style_tag.dart';
import 'package:sewlect_api/sewlect_api.dart' as api;

extension StyleTagMapper on api.StyleTagResponse {
  StyleTag toDomain() => StyleTag(id: id, name: name);
}
