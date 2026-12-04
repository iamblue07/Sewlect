import 'package:freezed_annotation/freezed_annotation.dart';

part 'budget_standing.freezed.dart';

@freezed
sealed class BudgetStanding with _$BudgetStanding {
  const factory under(int amount) = BudgetUnder;

  const factory onBudget() = BudgetOn;

  const factory over(int amount) = BudgetOver;

  factory of({required double total, required double budget}) {
    final difference = total - budget;
    if (difference.abs() < 1) {
      return const BudgetStanding.onBudget();
    }
    return difference < 0
        ? BudgetStanding.under((-difference).round())
        : BudgetStanding.over(difference.round());
  }
}
