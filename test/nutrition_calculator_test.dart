import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/features/nutrition/domain/nutrition_calculator.dart';

BodyProfile _body({
  Sex sex = Sex.male,
  int age = 30,
  double height = 175,
  double weight = 75,
  ActivityLevel activity = ActivityLevel.moderate,
  FitnessGoal goal = FitnessGoal.maintenance,
  bool underCare = false,
}) => BodyProfile(
  sex: sex,
  ageYears: age,
  heightCm: height,
  weightKg: weight,
  activity: activity,
  goal: goal,
  underCare: underCare,
);

NutritionPlan _plan(BodyProfile b) =>
    calculateNutrition(b) as NutritionPlan;

void main() {
  group('BMR and TDEE (Mifflin-St Jeor)', () {
    test('male', () {
      final p = _plan(_body());
      expect(p.bmr, closeTo(1698.75, 0.01)); // 750 + 1093.75 - 150 + 5
      expect(p.tdee, closeTo(2633.06, 0.01)); // x 1.55
      expect(p.calorieTarget, 2633);
    });

    test('female', () {
      final p = _plan(_body(sex: Sex.female, age: 25, height: 160, weight: 55));
      expect(p.bmr, closeTo(1264, 0.01)); // 550 + 1000 - 125 - 161
    });
  });

  group('goal adjustments and macros', () {
    test('weight loss is a 15% deficit with high protein', () {
      final p = _plan(_body(goal: FitnessGoal.weightLoss));
      expect(p.calorieTarget, 2238);
      expect(p.proteinG, 150); // 2.0 g/kg
      expect(p.fatG, 62); // 25% of calories
      expect(p.carbsG, 270); // what is left
    });

    test('muscle gain is a 10% surplus', () {
      expect(_plan(_body(goal: FitnessGoal.muscleGain)).calorieTarget, 2896);
    });

    test('calories never fall below a safe floor on a deficit', () {
      final p = _plan(
        _body(
          sex: Sex.female,
          age: 25,
          height: 150,
          weight: 45,
          activity: ActivityLevel.sedentary,
          goal: FitnessGoal.weightLoss,
        ),
      );
      expect(p.calorieTarget, 1200);
    });

    test('macros add up to the calorie target', () {
      final p = _plan(_body(goal: FitnessGoal.strength));
      final kcal = p.proteinG * 4 + p.carbsG * 4 + p.fatG * 9;
      expect(kcal, closeTo(p.calorieTarget, 10));
    });
  });

  group('water', () {
    test('about 35 ml per kg', () => expect(_plan(_body()).waterLitres, 2.6));
    test(
      'capped at 4 litres',
      () => expect(_plan(_body(weight: 150)).waterLitres, 4.0),
    );
  });

  group('BMI (Asian cutoffs)', () {
    BmiCategory at(double bmi) => bmiCategory(bmi);
    test('categories', () {
      expect(at(18.4), BmiCategory.underweight);
      expect(at(22.9), BmiCategory.normal);
      expect(at(23), BmiCategory.overweight);
      expect(at(25), BmiCategory.obese);
    });

    test('is calculated from height and weight', () {
      expect(_plan(_body(height: 175, weight: 75)).bmi, closeTo(24.49, 0.01));
    });
  });

  group('safety', () {
    test('minors are referred to a professional', () {
      expect(calculateNutrition(_body(age: 16)), isA<NeedsProfessional>());
    });

    test('pregnancy, medical conditions or eating-disorder risk', () {
      expect(
        calculateNutrition(_body(underCare: true)),
        isA<NeedsProfessional>(),
      );
    });

    test('no weight-loss plan for an underweight adult', () {
      final r = calculateNutrition(
        _body(height: 170, weight: 50, goal: FitnessGoal.weightLoss),
      );
      expect(r, isA<NeedsProfessional>());
    });

    test('underweight adults can still plan to gain muscle', () {
      final r = calculateNutrition(
        _body(height: 170, weight: 50, goal: FitnessGoal.muscleGain),
      );
      expect(r, isA<NutritionPlan>());
    });

    test('impossible measurements are rejected', () {
      expect(() => calculateNutrition(_body(weight: 5)), throwsArgumentError);
      expect(() => calculateNutrition(_body(height: 20)), throwsArgumentError);
      expect(() => calculateNutrition(_body(age: 3)), throwsArgumentError);
    });
  });
}
