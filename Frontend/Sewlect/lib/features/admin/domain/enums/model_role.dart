enum ModelRole {
  chat('CHAT'),
  classifier('CLASSIFIER'),
  embedding('EMBEDDING'),
  embeddingShadow('EMBEDDING_SHADOW');

  new(this.wire);

  final String wire;

  static ModelRole? fromWire(String wire) {
    for (final role in values) {
      if (role.wire == wire) {
        return role;
      }
    }
    return null;
  }
}
