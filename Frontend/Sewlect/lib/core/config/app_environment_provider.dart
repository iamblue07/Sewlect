import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/config/app_environment.dart';

part 'app_environment_provider.g.dart';

@Riverpod(keepAlive: true)
AppEnvironment appEnvironment(Ref ref) => throw UnimplementedError(
  'appEnvironmentProvider is overridden by bootstrap or by the test setup.',
);
