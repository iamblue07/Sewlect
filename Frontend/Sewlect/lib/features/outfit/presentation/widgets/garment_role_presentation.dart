import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';
import 'package:sewlect/l10n/app_localizations.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

extension GarmentRolePresentation on GarmentRole {
  String title(AppLocalizations l10n) => switch (this) {
    GarmentRole.outerwear => l10n.outfitRoleOuterwear,
    GarmentRole.top => l10n.outfitRoleTop,
    GarmentRole.fullBody => l10n.outfitRoleFullBody,
    GarmentRole.bottom => l10n.outfitRoleBottom,
    GarmentRole.footwear => l10n.outfitRoleFootwear,
    GarmentRole.accessory => l10n.outfitRoleAccessory,
  };

  SewlectIconName get icon => switch (this) {
    GarmentRole.outerwear => SewlectIconName.outerwear,
    GarmentRole.top => SewlectIconName.top,
    GarmentRole.fullBody => SewlectIconName.fullBody,
    GarmentRole.bottom => SewlectIconName.bottom,
    GarmentRole.footwear => SewlectIconName.footwear,
    GarmentRole.accessory => SewlectIconName.accessory,
  };
}
