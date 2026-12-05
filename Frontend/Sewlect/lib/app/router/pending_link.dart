import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pending_link.g.dart';

class PendingLink {
  static final _outfitPath = RegExp(r'^/o/[^/]+$');

  static bool isOutfit(String location) => _outfitPath.hasMatch(location);

  String? _location;

  void remember(String location) {
    if (isOutfit(location)) {
      _location = location;
    }
  }

  String? take() {
    final location = _location;
    _location = null;
    return location;
  }

  void clear() => _location = null;
}

@Riverpod(keepAlive: true)
PendingLink pendingLink(Ref ref) => PendingLink();
