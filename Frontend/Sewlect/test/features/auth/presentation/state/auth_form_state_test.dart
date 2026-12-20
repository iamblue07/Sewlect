import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/features/auth/presentation/state/auth_form_state.dart';

void main() {
  test('toString hides the password and keeps the rest', () {
    const state = AuthFormState(
      email: 'ana@example.com',
      password: 'hunter2-secret',
      submitted: true,
    );

    final printed = state.toString();

    expect(printed, isNot(contains('hunter2-secret')));
    expect(printed, contains('password: ***'));
    expect(printed, contains('ana@example.com'));
    expect(printed, contains('submitted: true'));
  });
}
