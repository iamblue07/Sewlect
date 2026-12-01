import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/core/feedback/toast_controller.dart';
import 'package:sewlect/core/feedback/toast_tone.dart';
import 'package:sewlect/core/session/session_controller.dart';
import 'package:sewlect/core/session/session_state.dart';
import 'package:sewlect/core/session/token_store.dart';
import 'package:sewlect/core/session/token_store_provider.dart';
import 'package:sewlect/features/auth/auth.dart';
import 'package:sewlect/features/auth/domain/enums/email_issue.dart';
import 'package:sewlect/features/auth/domain/enums/password_issue.dart';
import 'package:sewlect/features/auth/presentation/controllers/auth_controller.dart';
import 'package:sewlect/features/auth/presentation/state/auth_form_state.dart';
import 'package:sewlect/features/auth/presentation/state/auth_message.dart';

import '../../../../helpers/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late TokenStore store;
  late ProviderContainer container;

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    repository = FakeAuthRepository();
    store = TokenStore(const FlutterSecureStorage());
    container = ProviderContainer.test(
      overrides: [
        authRepositoryProvider.overrideWithValue(repository),
        tokenStoreProvider.overrideWithValue(store),
      ],
    )..listen(authControllerProvider, (_, _) {});
  });

  AuthController controller() =>
      container.read(authControllerProvider.notifier);
  AuthFormState form() => container.read(authControllerProvider);

  void fill({
    String email = 'daniel@sewlect.app',
    String password = 'pass1234',
  }) {
    controller()
      ..changeEmail(email)
      ..changePassword(password);
  }

  Future<void> submitFailing(AppFailure failure, {AuthMode? mode}) async {
    repository.failure = failure;
    fill();
    await controller().submit(mode ?? AuthMode.signIn);
  }

  group('client issues', () {
    test('stay hidden before the first submit', () {
      fill(email: 'daniel@', password: 'short');

      expect(form().emailMessage, isNull);
      expect(form().passwordMessage, isNull);
    });

    test('show after the first submit without calling the backend', () async {
      fill(email: 'daniel@', password: 'short');

      await controller().submit(AuthMode.signIn);

      expect(
        form().emailMessage,
        const AuthMessage.email(EmailIssue.invalidFormat),
      );
      expect(
        form().passwordMessage,
        const AuthMessage.password(PasswordIssue.tooShort),
      );
      expect(repository.calls, isEmpty);
    });

    test('follow the input live once shown', () async {
      fill(email: '');
      await controller().submit(AuthMode.createAccount);
      expect(form().emailMessage, const AuthMessage.email(EmailIssue.empty));

      controller().changeEmail('daniel@sewlect.app');
      expect(form().emailMessage, isNull);

      controller().changeEmail('daniel@');
      expect(
        form().emailMessage,
        const AuthMessage.email(EmailIssue.invalidFormat),
      );
    });

    test('hide again after switching mode', () async {
      fill(email: 'daniel@');
      await controller().submit(AuthMode.signIn);

      controller().switchMode();

      expect(form().emailMessage, isNull);
      expect(form().email, 'daniel@');
    });
  });

  group('submitting', () {
    test('is busy while the request runs and ignores repeats', () async {
      final pending = repository.pending = Completer();
      fill();

      final submission = controller().submit(AuthMode.signIn);
      unawaited(controller().submit(AuthMode.signIn));
      await Future<void>.delayed(Duration.zero);

      expect(form().submitting, isTrue);
      expect(repository.calls, hasLength(1));

      pending.complete(FakeAuthRepository.pair);
      await submission;
    });

    test('signs in with the trimmed email', () async {
      fill(email: '  daniel@sewlect.app ');

      await controller().submit(AuthMode.signIn);

      final (method, email, password) = repository.calls.single;
      expect(method, 'signIn');
      expect(email.value, 'daniel@sewlect.app');
      expect(password.value, 'pass1234');
    });

    test('registers in create-account mode', () async {
      fill();

      await controller().submit(AuthMode.createAccount);

      expect(repository.calls.single.$1, 'register');
    });

    test('establishes the session on success and does not navigate', () async {
      fill();

      await controller().submit(AuthMode.signIn);

      expect(container.read(sessionControllerProvider), isA<SessionSignedIn>());
      expect(await store.read(), FakeAuthRepository.pair);
      expect(form().submitting, isTrue);
    });
  });

  group('failures', () {
    test(
      'validation errors land on their fields; the rest on the form',
      () async {
        await submitFailing(
          const AppFailure.validation(
            fieldErrors: {
              'email': 'must be a well-formed email address',
              'password': 'size must be between 8 and 2147483647',
              'displayName': 'must not be blank',
            },
          ),
          mode: AuthMode.createAccount,
        );

        expect(
          form().emailMessage,
          const AuthMessage.server('must be a well-formed email address'),
        );
        expect(
          form().passwordMessage,
          const AuthMessage.server('size must be between 8 and 2147483647'),
        );
        expect(
          form().formMessage,
          const AuthMessage.server('must not be blank'),
        );
        expect(form().submitting, isFalse);
      },
    );

    test('a validation error without field errors is a form notice', () async {
      await submitFailing(const AppFailure.validation(message: 'Bad'));

      expect(form().formMessage, const AuthMessage.checkDetails());
    });

    test('field errors alone leave no form notice', () async {
      await submitFailing(
        const AppFailure.validation(fieldErrors: {'email': 'bad'}),
      );

      expect(form().formMessage, isNull);
    });

    test('a 401 on sign in is a wrong email or password notice', () async {
      await submitFailing(const AppFailure.unauthenticated());

      expect(form().formMessage, const AuthMessage.wrongCredentials());
      expect(container.read(toastControllerProvider), isEmpty);
    });

    test('a 409 on create account marks the email as taken', () async {
      await submitFailing(
        const AppFailure.conflict(),
        mode: AuthMode.createAccount,
      );

      expect(form().emailMessage, const AuthMessage.emailTaken());
      expect(form().emailTaken, isTrue);
      expect(form().formMessage, isNull);
    });

    test('a 429 is a too-many-attempts notice', () async {
      await submitFailing(const AppFailure.rateLimited());

      expect(form().formMessage, const AuthMessage.tooManyAttempts());
      expect(container.read(toastControllerProvider), isEmpty);
    });

    for (final failure in [
      const AppFailure.network(),
      const AppFailure.unavailable(),
      const AppFailure.upstream(correlationId: 'corr-1'),
      const AppFailure.unexpected(),
    ]) {
      test('${failure.runtimeType} becomes an error toast', () async {
        await submitFailing(failure);

        final toast = container.read(toastControllerProvider).single;
        expect(toast.tone, ToastTone.error);
        expect(toast.correlationId, failure.correlationId);
        expect(form().formMessage, isNull);
        expect(form().emailMessage, isNull);
        expect(form().submitting, isFalse);
      });
    }

    test('editing a field clears the server failure', () async {
      await submitFailing(const AppFailure.unauthenticated());

      controller().changePassword('pass12345');

      expect(form().formMessage, isNull);
    });
  });
}
