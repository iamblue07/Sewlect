import 'dart:typed_data';

import 'package:sewlect/features/profile/domain/enums/sex.dart';
import 'package:sewlect/features/profile/domain/models/default_model.dart';

abstract interface class DefaultModelRepository {
  List<DefaultModel> modelsFor(Sex sex);

  Future<Uint8List> load(DefaultModel model);
}
