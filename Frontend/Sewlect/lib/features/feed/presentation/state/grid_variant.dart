enum GridVariant {
  a,
  b;

  GridVariant get other => this == a ? b : a;
}
