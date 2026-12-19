import 'package:sewlect/features/admin/domain/enums/wear_attribute.dart';
import 'package:sewlect/features/admin/domain/models/wear_profile.dart';

abstract interface class AdminWearFactsRepository {
  Future<WearProfile> get(String productId);

  /// Sets the given facts by hand. Only these change, and each becomes a
  /// manual value that no job overwrites. A value the piece's kind doesn't
  /// allow fails with a validation failure that names the fact.
  Future<WearProfile> set(
    String productId,
    Map<WearAttribute, String> changes,
  );
}
