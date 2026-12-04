import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/app/bootstrap/lock_portrait.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('asks the platform for portrait up only', () async {
    final calls = <MethodCall>[];
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
            calls.add(call);
            return null;
          });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );

    await lockPortrait();

    expect(calls.single.method, 'SystemChrome.setPreferredOrientations');
    expect(calls.single.arguments, ['DeviceOrientation.portraitUp']);
  });
}
