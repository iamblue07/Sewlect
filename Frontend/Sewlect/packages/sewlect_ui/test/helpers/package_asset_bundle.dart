import 'dart:io';

import 'package:flutter/services.dart';

class PackageAssetBundle extends CachingAssetBundle {
  static const _prefix = 'packages/sewlect_ui/';

  @override
  Future<ByteData> load(String key) async {
    final path = key.startsWith(_prefix) ? key.substring(_prefix.length) : key;
    return ByteData.sublistView(File(path).readAsBytesSync());
  }
}
