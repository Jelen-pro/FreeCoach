import '../../nutrition/domain/nutrition_calculator.dart';

enum Budget { low, moderate, flexible }

/// What onboarding collects. Meat flags are independent: a non-vegetarian
/// may still avoid chicken, fish or red meat.
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.birthYear,
    required this.sex,
    required this.heightCm,
    required this.weightKg,
    required this.targetWeightKg,
    required this.goal,
    required this.activity,
    required this.underCare,
    required this.vegetarian,
    required this.eatsEggs,
    required this.eatsDairy,
    required this.eatsChicken,
    required this.eatsFish,
    required this.eatsRedMeat,
    required this.allergies,
    required this.dislikedFoods,
    required this.budget,
  });

  final String fullName;
  final int birthYear;
  final Sex sex;
  final double heightCm;
  final double weightKg;
  final double targetWeightKg;
  final FitnessGoal goal;
  final ActivityLevel activity;
  final bool underCare;
  final bool vegetarian;
  final bool eatsEggs;
  final bool eatsDairy;
  final bool eatsChicken;
  final bool eatsFish;
  final bool eatsRedMeat;
  final List<String> allergies;
  final List<String> dislikedFoods;
  final Budget budget;

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  BodyProfile toBody(int currentYear) => BodyProfile(
    sex: sex,
    ageYears: currentYear - birthYear,
    heightCm: heightCm,
    weightKg: weightKg,
    activity: activity,
    goal: goal,
    underCare: underCare,
  );

  /// Columns of the `profiles` table; marks onboarding as finished.
  Map<String, dynamic> toRow() {
    final now = DateTime.now().toUtc().toIso8601String();
    return {
      'full_name': fullName,
      'sex': sex.name,
      'birth_year': birthYear,
      'height_cm': heightCm,
      'weight_kg': weightKg,
      'target_weight_kg': targetWeightKg,
      'goal': goal.name,
      'activity': activity.name,
      'under_care': underCare,
      'vegetarian': vegetarian,
      'eats_eggs': eatsEggs,
      'eats_dairy': eatsDairy,
      'eats_chicken': eatsChicken,
      'eats_fish': eatsFish,
      'eats_red_meat': eatsRedMeat,
      'allergies': allergies,
      'disliked_foods': dislikedFoods,
      'budget': budget.name,
      'onboarded_at': now,
      'updated_at': now,
    };
  }

  /// Null when the user hasn't finished onboarding yet.
  static UserProfile? fromRow(Map<String, dynamic> r) {
    if (r['onboarded_at'] == null) return null;
    return UserProfile(
      fullName: r['full_name'] as String,
      birthYear: r['birth_year'] as int,
      sex: Sex.values.byName(r['sex'] as String),
      heightCm: (r['height_cm'] as num).toDouble(),
      weightKg: (r['weight_kg'] as num).toDouble(),
      targetWeightKg: (r['target_weight_kg'] as num).toDouble(),
      goal: FitnessGoal.values.byName(r['goal'] as String),
      activity: ActivityLevel.values.byName(r['activity'] as String),
      underCare: r['under_care'] as bool,
      vegetarian: r['vegetarian'] as bool,
      eatsEggs: r['eats_eggs'] as bool,
      eatsDairy: r['eats_dairy'] as bool,
      eatsChicken: r['eats_chicken'] as bool,
      eatsFish: r['eats_fish'] as bool,
      eatsRedMeat: r['eats_red_meat'] as bool,
      allergies: List<String>.from(r['allergies'] as List),
      dislikedFoods: List<String>.from(r['disliked_foods'] as List),
      budget: Budget.values.byName(r['budget'] as String),
    );
  }
}
