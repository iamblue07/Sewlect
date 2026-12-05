import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:sewlect/core/error/app_failure.dart';
import 'package:sewlect/features/auth/data/repositories/account_security_repository_provider.dart';
import 'package:sewlect/features/auth/domain/enums/account_deletion.dart';
import 'package:sewlect/features/auth/presentation/state/delete_account_state.dart';

part 'delete_account_controller.g.dart';

@riverpod
class DeleteAccountController extends _$DeleteAccountController {
  @override
  DeleteAccountState build() => const DeleteAccountState();

  void edited() {
    if (!state.deleting && state != const DeleteAccountState()) {
      state = const DeleteAccountState();
    }
  }

  Future<bool> delete(String password) async {
    if (state.deleting || password.isEmpty) {
      return false;
    }
    state = const DeleteAccountState(deleting: true);
    final repository = ref.read(accountSecurityRepositoryProvider);
    final link = ref.keepAlive();
    try {
      switch (await repository.deleteAccount(password)) {
        case AccountDeletion.deleted:
          return true;
        case AccountDeletion.wrongPassword:
          if (ref.mounted) {
            state = const DeleteAccountState(wrongPassword: true);
          }
          return false;
      }
    } on AppFailure catch (failure) {
      if (ref.mounted) {
        state = DeleteAccountState(failure: failure);
      }
      return false;
    } finally {
      link.close();
    }
  }
}
