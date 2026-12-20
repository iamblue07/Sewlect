import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/profile/data/repositories/default_model_repository_provider.dart';
import 'package:sewlect/features/profile/domain/enums/sex.dart';
import 'package:sewlect/features/profile/domain/models/default_model.dart';

part 'default_models.g.dart';

/// The ready-made model photos offered for a catalog.
@riverpod
List<DefaultModel> defaultModels(Ref ref, Sex sex) =>
    ref.watch(defaultModelRepositoryProvider).modelsFor(sex);
