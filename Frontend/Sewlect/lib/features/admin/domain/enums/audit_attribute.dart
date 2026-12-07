import 'package:sewlect/features/admin/domain/enums/audit_check.dart';

/// A product attribute the classifier can suggest a new value for.
enum AuditAttribute {
  gender('GENDER', AuditCheck.gender),
  articleType('ARTICLE_TYPE', AuditCheck.articleType),
  baseColour('BASE_COLOUR', AuditCheck.baseColour),
  usage('USAGE', AuditCheck.usage);

  new(this.wire, this.check);

  final String wire;
  final AuditCheck check;

  /// Changing the article type also moves the category and the garment role.
  bool get movesCategory => this == articleType;

  static AuditAttribute? fromWire(String wire) {
    for (final attribute in values) {
      if (attribute.wire == wire) {
        return attribute;
      }
    }
    return null;
  }
}
