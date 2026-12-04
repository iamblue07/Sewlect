import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/polling/app_foreground_provider.dart';
import 'package:sewlect/core/polling/poller.dart';

part 'poller_provider.g.dart';

@Riverpod(keepAlive: true)
Poller poller(Ref ref) => Poller(foreground: ref.watch(appForegroundProvider));
