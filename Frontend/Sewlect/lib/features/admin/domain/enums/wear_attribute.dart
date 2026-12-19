/// One of the six facts the wear profile holds about a piece, in the order the
/// Fix facts sheet lists them.
enum WearAttribute {
  warmth('WARMTH'),
  formalityLevel('FORMALITY_LEVEL'),
  tradition('TRADITION'),
  patternLevel('PATTERN_LEVEL'),
  layerType('LAYER_TYPE'),
  garmentLength('GARMENT_LENGTH');

  new(this.wire);

  final String wire;

  /// The fact a wire name stands for, or null for one this app doesn't know.
  static WearAttribute? fromWire(String wire) {
    for (final attribute in values) {
      if (attribute.wire == wire) {
        return attribute;
      }
    }
    return null;
  }
}
