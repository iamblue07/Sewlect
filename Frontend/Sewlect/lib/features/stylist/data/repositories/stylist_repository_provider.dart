import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/sewlect_api_provider.dart';
import 'package:sewlect/features/stylist/data/repositories/api_stylist_repository.dart';
import 'package:sewlect/features/stylist/domain/repositories/stylist_repository.dart';

part 'stylist_repository_provider.g.dart';

@Riverpod(keepAlive: true)
StylistRepository stylistRepository(Ref ref) =>
    ApiStylistRepository(client: ref.watch(sewlectApiProvider).stylist);
