import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'nav_bar_presence.g.dart';

@Riverpod(keepAlive: true)
class NavBarPresence extends _$NavBarPresence {
  @override
  bool build() => false;

  void show({required bool visible}) {
    if (ref.mounted) {
      state = visible;
    }
  }
}
