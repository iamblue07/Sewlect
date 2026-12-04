import 'package:sewlect/features/outfit/domain/enums/garment_role.dart';

GarmentRole? garmentRoleFromWire(String? value) => switch (value) {
  'TOP' => GarmentRole.top,
  'BOTTOM' => GarmentRole.bottom,
  'FULL_BODY' => GarmentRole.fullBody,
  'FOOTWEAR' => GarmentRole.footwear,
  'OUTERWEAR' => GarmentRole.outerwear,
  'ACCESSORY' => GarmentRole.accessory,
  _ => null,
};

extension GarmentRoleWire on GarmentRole {
  String get wire => switch (this) {
    GarmentRole.top => 'TOP',
    GarmentRole.bottom => 'BOTTOM',
    GarmentRole.fullBody => 'FULL_BODY',
    GarmentRole.footwear => 'FOOTWEAR',
    GarmentRole.outerwear => 'OUTERWEAR',
    GarmentRole.accessory => 'ACCESSORY',
  };
}
