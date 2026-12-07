/// One of the six things the classifier checks about a product.
enum AuditCheck {
  singleItem('SINGLE_ITEM', 'single_item'),
  name('NAME', 'name'),
  gender('GENDER', 'gender'),
  articleType('ARTICLE_TYPE', 'article_type'),
  baseColour('BASE_COLOUR', 'base_colour'),
  usage('USAGE', 'usage');

  new(this.wire, this.thresholdKey);

  /// The key in an audit's scores and thresholds.
  final String wire;

  /// The key of a threshold when a job is started.
  final String thresholdKey;

  static AuditCheck? fromWire(String wire) {
    for (final check in values) {
      if (check.wire == wire) {
        return check;
      }
    }
    return null;
  }
}
