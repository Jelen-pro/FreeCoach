import '../../nutrition/domain/nutrition_calculator.dart';
import '../domain/user_profile.dart';

extension SexLabel on Sex {
  String get label => switch (this) {
    Sex.female => 'Female',
    Sex.male => 'Male',
  };
}

extension GoalLabel on FitnessGoal {
  String get label => switch (this) {
    FitnessGoal.weightLoss => 'Weight loss',
    FitnessGoal.muscleGain => 'Muscle gain',
    FitnessGoal.maintenance => 'Weight maintenance',
    FitnessGoal.generalFitness => 'General fitness',
    FitnessGoal.strength => 'Strength improvement',
    FitnessGoal.endurance => 'Endurance improvement',
    FitnessGoal.recomposition => 'Body recomposition',
  };
}

extension ActivityLabel on ActivityLevel {
  String get label => switch (this) {
    ActivityLevel.sedentary => 'Sedentary (desk job, little exercise)',
    ActivityLevel.light => 'Lightly active (1–3 days a week)',
    ActivityLevel.moderate => 'Moderately active (3–5 days a week)',
    ActivityLevel.veryActive => 'Very active (6–7 days a week)',
  };
}

extension BudgetLabel on Budget {
  String get label => switch (this) {
    Budget.low => 'Low',
    Budget.moderate => 'Moderate',
    Budget.flexible => 'Flexible',
  };
}
