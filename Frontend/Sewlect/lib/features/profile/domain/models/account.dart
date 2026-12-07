import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/profile/domain/enums/account_role.dart';
import 'package:sewlect/features/profile/domain/models/avatar.dart';
import 'package:sewlect/features/profile/domain/models/onboarding_state.dart';

part 'account.freezed.dart';

@freezed
abstract class Account with _$Account {
  const factory({
    required String id,
    required String email,
    required AccountRole role,
    required DateTime createdAt,
    required OnboardingState onboarding,
    String? displayName,
    Avatar? avatar,
  }) = _Account;
}
