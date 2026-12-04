import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/polling/app_foreground.dart';

part 'app_foreground_provider.g.dart';

@Riverpod(keepAlive: true)
ValueListenable<bool> appForeground(Ref ref) {
  final foreground = AppForeground();
  ref.onDispose(foreground.dispose);
  return foreground;
}
