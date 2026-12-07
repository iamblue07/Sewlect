/// The garment role of an audited product.
enum AuditRole {
  top('TOP'),
  bottom('BOTTOM'),
  fullBody('FULL_BODY'),
  footwear('FOOTWEAR'),
  outerwear('OUTERWEAR'),
  accessory('ACCESSORY');

  new(this.wire);

  final String wire;

  static AuditRole? fromWire(String? wire) {
    for (final role in values) {
      if (role.wire == wire) {
        return role;
      }
    }
    return null;
  }
}
