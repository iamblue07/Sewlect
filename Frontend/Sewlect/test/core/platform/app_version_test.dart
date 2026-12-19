import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sewlect/core/platform/app_version.dart';

void main() {
  test('it is the version alone, without the build number', () async {
    PackageInfo.setMockInitialValues(
      appName: 'Sewlect',
      packageName: 'com.sewlect.app',
      version: '1.9.2',
      buildNumber: '902',
      buildSignature: '',
    );
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(await container.read(appVersionProvider.future), '1.9.2');
  });
}
