import 'package:sewlect/features/profile/profile.dart';
import 'package:sewlect/features/tryon/domain/models/tryon_quota.dart';

/// Whether the person may start a render.
///
/// [unknown] is what shows until the account and the quota have loaded: the
/// screens behave as if nothing were locked, and the server has the last word.
enum TryonAccess {
  unknown,
  premium,
  free,
  locked;

  /// [premiumRequired] is set when the server refused a render, which is
  /// stronger than a quota that may still be on its way.
  static TryonAccess of({
    required AccountRole? role,
    required TryonQuota? quota,
    bool premiumRequired = false,
  }) {
    if (role?.canRenderTryons ?? false) {
      return premium;
    }
    if (premiumRequired) {
      return locked;
    }
    if (quota == null) {
      return unknown;
    }
    if (quota.freeTryonAvailable) {
      return free;
    }
    return role == null ? unknown : locked;
  }

  bool get canStart => this != locked;
}
