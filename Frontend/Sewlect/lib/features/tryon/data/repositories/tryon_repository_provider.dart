import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/tryon/data/repositories/api_tryon_repository.dart';
import 'package:sewlect/features/tryon/domain/repositories/tryon_repository.dart';

part 'tryon_repository_provider.g.dart';

@Riverpod(keepAlive: true)
TryonRepository tryonRepository(Ref ref) =>
    ApiTryonRepository(client: ref.watch(sewlectApiProvider).virtualTryOn);
