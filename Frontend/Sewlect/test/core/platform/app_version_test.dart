import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sewlect/core/platform/app_version.dart';

void main() {
  void installed({required String version, required String build}) {
    PackageInfo.setMockInitialValues(
      appName: 'Sewlect',
      packageName: 'com.sewlect.app',
      version: version,
      buildNumber: build,
      buildSignature: '',
    );
  }

  Future<String> read() {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    return container.read(appVersionProvider.future);
  }

  test('the version carries its build number', () async {
    installed(version: '1.1.0', build: '23');

    expect(await read(), '1.1.0 (23)');
  });

  test('a missing build number leaves the bare version', () async {
    installed(version: '1.1.0', build: '');

    expect(await read(), '1.1.0');
  });
}
