import 'dart:math' as math;

enum Sex { female, male }

/// Standard activity multipliers applied to BMR.
enum ActivityLevel {
  sedentary(1.2),
  light(1.375),
  moderate(1.55),
  veryActive(1.725);

  const ActivityLevel(this.multiplier);
  final double multiplier;
}

enum FitnessGoal {
  weightLoss(0.85, 2.0),
  muscleGain(1.10, 1.8),
  maintenance(1.0, 1.4),
  generalFitness(1.0, 1.2),
  strength(1.05, 1.8),
  endurance(1.0, 1.4),
  recomposition(1.0, 2.0);

  const FitnessGoal(this.calorieFactor, this.proteinPerKg);

  /// Share of maintenance calories to eat.
  final double calorieFactor;
  final double proteinPerKg;
}

enum BmiCategory { underweight, normal, overweight, obese }

class BodyProfile {
  const BodyProfile({
    required this.sex,
    required this.ageYears,
    required this.heightCm,
    required this.weightKg,
    required this.activity,
    required this.goal,
    this.underCare = false,
  });

  /// Sex used only by the Mifflin-St Jeor equation.
  final Sex sex;
  final int ageYears;
  final double heightCm;
  final double weightKg;
  final ActivityLevel activity;
  final FitnessGoal goal;

  /// Pregnant, breastfeeding, a medical condition, or eating-disorder risk.
  final bool underCare;
}

sealed class NutritionResult {
  const NutritionResult();
}

class NutritionPlan extends NutritionResult {
  const NutritionPlan({
    required this.bmi,
    required this.bmr,
    required this.tdee,
    required this.calorieTarget,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.waterLitres,
    required this.assumptions,
  });

  final double bmi;
  final double bmr;

  /// Maintenance calories.
  final double tdee;
  final int calorieTarget;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final double waterLitres;

  /// Plain-language notes to show next to the numbers.
  final List<String> assumptions;

  BmiCategory get category => bmiCategory(bmi);
}

/// No numbers are given: a generic formula isn't safe for this person.
class NeedsProfessional extends NutritionResult {
  const NeedsProfessional(this.reason);
  final String reason;
}

/// WHO Asia-Pacific cutoffs, which suit Indian adults. Not a health diagnosis.
BmiCategory bmiCategory(double bmi) {
  if (bmi < 18.5) return BmiCategory.underweight;
  if (bmi < 23) return BmiCategory.normal;
  if (bmi < 25) return BmiCategory.overweight;
  return BmiCategory.obese;
}

/// Throws [ArgumentError] for measurements that can't be real.
NutritionResult calculateNutrition(BodyProfile p) {
  if (p.ageYears < 10 || p.ageYears > 100) {
    throw ArgumentError.value(p.ageYears, 'ageYears', 'must be 10-100');
  }
  if (p.heightCm < 100 || p.heightCm > 250) {
    throw ArgumentError.value(p.heightCm, 'heightCm', 'must be 100-250');
  }
  if (p.weightKg < 30 || p.weightKg > 300) {
    throw ArgumentError.value(p.weightKg, 'weightKg', 'must be 30-300');
  }

  final bmi = p.weightKg / math.pow(p.heightCm / 100, 2);

  if (p.ageYears < 18) {
    return const NeedsProfessional(
      'Growing teenagers have different needs. Please ask a doctor or '
      'registered dietitian for calorie and protein targets.',
    );
  }
  if (p.underCare) {
    return const NeedsProfessional(
      'Pregnancy, breastfeeding, medical conditions and eating-disorder '
      'history need personal advice. Please ask a doctor or registered '
      'dietitian before following a calorie target.',
    );
  }
  if (bmi < 18.5 && p.goal == FitnessGoal.weightLoss) {
    return const NeedsProfessional(
      'Your weight is already low for your height, so a weight-loss plan '
      'would not be safe. Please speak to a doctor or dietitian.',
    );
  }

  final bmr =
      10 * p.weightKg +
      6.25 * p.heightCm -
      5 * p.ageYears +
      (p.sex == Sex.male ? 5 : -161);
  final tdee = bmr * p.activity.multiplier;

  final minKcal = p.sex == Sex.male ? 1500.0 : 1200.0;
  final wanted = tdee * p.goal.calorieFactor;
  final floored = p.goal.calorieFactor < 1 && wanted < minKcal;
  final target = (floored ? minKcal : wanted).round();

  final protein = (p.weightKg * p.goal.proteinPerKg).round();
  final fat = math.max(0.25 * target / 9, 0.6 * p.weightKg).round();
  final carbs = math.max(0, (target - protein * 4 - fat * 9) / 4).round();
  final water = (p.weightKg * 0.035).clamp(1.5, 4.0);

  return NutritionPlan(
    bmi: bmi,
    bmr: bmr,
    tdee: tdee,
    calorieTarget: target,
    proteinG: protein,
    carbsG: carbs,
    fatG: fat,
    waterLitres: (water * 10).round() / 10,
    assumptions: [
      'Resting energy (BMR) uses the Mifflin-St Jeor equation.',
      'Daily energy (TDEE) is BMR x ${p.activity.multiplier} for your '
          'activity level.',
      if (p.goal.calorieFactor != 1)
        'Your goal changes calories to '
            '${(p.goal.calorieFactor * 100).round()}% of maintenance.',
      if (floored)
        'Calories are held at ${minKcal.round()} so the deficit stays safe.',
      'Protein is ${p.goal.proteinPerKg} g per kg of body weight.',
      'Fat is about 25% of calories (at least 0.6 g per kg); carbohydrates '
          'fill the rest.',
      'Water is about 35 ml per kg, kept between 1.5 and 4 litres.',
      'BMI uses Asian cutoffs and is not a complete health assessment.',
    ],
  );
}
