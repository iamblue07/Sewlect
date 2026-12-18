enum AccountRole {
  user,
  premium,
  admin;

  /// Admins always render; standard accounts have one free render only.
  bool get canRenderTryons => this == premium || this == admin;
}
