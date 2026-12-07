import 'package:sewlect/features/profile/profile.dart';

final class FakeAccountRepository implements AccountRepository {
  new([this.answer]);

  Future<Account> Function()? answer;
  int calls = 0;

  @override
  Future<Account> getCurrent() {
    calls++;
    return answer?.call() ?? Future.value(testAccount());
  }
}

Account testAccount({
  bool profileComplete = true,
  bool stylesChosen = true,
  bool frontPhotoUploaded = true,
  AccountRole role = AccountRole.user,
  Avatar? avatar,
}) => Account(
  id: '0b6e7c1e-4d51-4c1c-9d8e-5d6f2b9a1c10',
  email: 'daniel@sewlect.app',
  role: role,
  avatar: avatar,
  createdAt: DateTime.utc(2026, 11, 30),
  onboarding: OnboardingState(
    profileComplete: profileComplete,
    stylesChosen: stylesChosen,
    frontPhotoUploaded: frontPhotoUploaded,
  ),
);
