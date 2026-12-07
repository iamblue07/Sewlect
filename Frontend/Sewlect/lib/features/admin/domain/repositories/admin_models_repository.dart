import 'package:sewlect/features/admin/domain/enums/model_role.dart';
import 'package:sewlect/features/admin/domain/models/admin_models.dart';

abstract interface class AdminModelsRepository {
  Future<AdminModels> models();

  /// Only [ModelRole.chat] and [ModelRole.classifier] can be set this way.
  Future<AdminModels> select(ModelRole role, String model);

  Future<AdminModels> activateShadow();

  Future<AdminModels> rollBack();

  Future<AdminModels> discardShadow();
}
