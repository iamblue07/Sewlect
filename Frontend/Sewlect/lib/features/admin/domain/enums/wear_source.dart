/// Where a wear fact's value came from.
enum WearSource {
  rule('RULE'),
  keyword('KEYWORD'),
  judge('JUDGE'),
  manual('MANUAL');

  new(this.wire);

  final String wire;
}
