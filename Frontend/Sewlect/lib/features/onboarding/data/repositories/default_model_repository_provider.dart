import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/features/onboarding/data/repositories/asset_default_model_repository.dart';
import 'package:sewlect/features/onboarding/domain/repositories/default_model_repository.dart';

part 'default_model_repository_provider.g.dart';

@Riverpod(keepAlive: true)
DefaultModelRepository defaultModelRepository(Ref ref) =>
    AssetDefaultModelRepository(rootBundle);
