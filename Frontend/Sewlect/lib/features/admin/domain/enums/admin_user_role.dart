/// What an account is, as the console sees it. Only a standard or a Premium
/// account can be changed here.
enum AdminUserRole {
  standard,
  premium,
  admin;

  bool get changeable => this != admin;
}
