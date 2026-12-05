import 'package:flutter/services.dart';
import 'package:sewlect/features/profile/domain/enums/sex.dart';
import 'package:sewlect/features/profile/domain/models/default_model.dart';
import 'package:sewlect/features/profile/domain/repositories/default_model_repository.dart';

final class AssetDefaultModelRepository implements DefaultModelRepository {
  new(this._bundle);

  static const _directory = 'assets/onboarding/default_models';
  static const perSex = 4;

  static final List<DefaultModel> _women = _series('women');
  static final List<DefaultModel> _men = _series('men');

  final AssetBundle _bundle;

  @override
  List<DefaultModel> modelsFor(Sex sex) => switch (sex) {
    Sex.female => _women,
    Sex.male => _men,
    Sex.other => [..._women, ..._men],
  };

  @override
  Future<Uint8List> load(DefaultModel model) async =>
      (await _bundle.load(model.imagePath)).buffer.asUint8List();

  static List<DefaultModel> _series(String prefix) => List.unmodifiable([
    for (var number = 1; number <= perSex; number++)
      DefaultModel(
        id: '${prefix}_$number',
        imagePath: '$_directory/${prefix}_$number.jpg',
      ),
  ]);
}
