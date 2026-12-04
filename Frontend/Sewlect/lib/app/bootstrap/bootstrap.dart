import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sewlect/app/bootstrap/lock_portrait.dart';
import 'package:sewlect/app/sewlect_app.dart';
import 'package:sewlect/core/config/app_environment.dart';
import 'package:sewlect/core/config/app_environment_provider.dart';
import 'package:sewlect_ui/sewlect_ui.dart';

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  final environment = AppEnvironment.fromDartDefines();
  await lockPortrait();
  registerSewlectLicenses();
  runApp(
    ProviderScope(
      overrides: [appEnvironmentProvider.overrideWithValue(environment)],
      child: const SewlectApp(),
    ),
  );
}
