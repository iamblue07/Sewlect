import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:sewlect/features/onboarding/presentation/state/onboarding_message.dart';
import 'package:sewlect/features/profile/profile.dart';

part 'style_step_state.freezed.dart';

@freezed
abstract class StyleStepState with _$StyleStepState {
  const factory({
    required List<StyleTag> tags,
    @Default(<String>{}) Set<String> picked,
    @Default(BudgetScale.noLimitIndex) int budgetIndex,
    @Default(false) bool submitted,
    @Default(false) bool submitting,
  }) = _StyleStepState;

  const new _();

  int? get budget => BudgetScale.valueAt(budgetIndex);

  int? get pieceCap => switch (budget) {
    final budget? => BudgetScale.pieceCapFor(budget),
    null => null,
  };

  OnboardingMessage? get stylesMessage => submitted && picked.isEmpty
      ? const OnboardingMessage.stylesRequired()
      : null;
}
