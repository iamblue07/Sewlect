import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/network/api_dio_provider.dart';
import 'package:sewlect_api/sewlect_api.dart';

part 'sewlect_api_provider.g.dart';

@Riverpod(keepAlive: true)
SewlectApi sewlectApi(Ref ref) => SewlectApi(ref.watch(apiDioProvider));
