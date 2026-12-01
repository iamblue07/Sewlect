import 'dart:typed_data';

import 'package:sewlect/features/onboarding/domain/models/default_model.dart';
import 'package:sewlect/features/profile/profile.dart';

abstract interface class DefaultModelRepository {
  List<DefaultModel> modelsFor(Sex sex);

  Future<Uint8List> load(DefaultModel model);
}
