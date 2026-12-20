import 'package:flutter/foundation.dart';

import 'food_catalog.dart';

enum MealSlot {
  breakfast('Breakfast'),
  midMorning('Mid-morning snack'),
  lunch('Lunch'),
  eveningSnack('Evening snack'),
  dinner('Dinner');

  const MealSlot(this.label);
  final String label;
}

enum LogStatus { idle, loading, ready, failed }

/// One food eaten. Nutrition is a snapshot taken when it was logged.
class FoodLogEntry {
  const FoodLogEntry({
    required this.id,
    required this.meal,
    required this.dishId,
    required this.dishName,
    required this.servingLabel,
    required this.servings,
    required this.nutrition,
  });

  factory FoodLogEntry.fromDish(
    Dish dish,
    MealSlot meal,
    double servings, {
    required String id,
  }) => FoodLogEntry(
    id: id,
    meal: meal,
    dishId: dish.id,
    dishName: dish.name,
    servingLabel: dish.servingLabel,
    servings: servings,
    nutrition: dish.nutrition.times(servings),
  );

  factory FoodLogEntry.fromRow(Map<String, dynamic> r) => FoodLogEntry(
    id: r['id'] as String,
    meal: MealSlot.values.byName(r['meal'] as String),
    dishId: r['dish_id'] as String,
    dishName: r['dish_name'] as String,
    servingLabel: r['serving_label'] as String,
    servings: (r['servings'] as num).toDouble(),
    nutrition: Nutrition(
      kcal: (r['kcal'] as num).toDouble(),
      proteinG: (r['protein_g'] as num).toDouble(),
      carbsG: (r['carbs_g'] as num).toDouble(),
      fatG: (r['fat_g'] as num).toDouble(),
    ),
  );

  final String id;
  final MealSlot meal;
  final String dishId;
  final String dishName;
  final String servingLabel;
  final double servings;
  final Nutrition nutrition;

  FoodLogEntry withServings(double s) => FoodLogEntry(
    id: id,
    meal: meal,
    dishId: dishId,
    dishName: dishName,
    servingLabel: servingLabel,
    servings: s,
    nutrition: nutrition.times(s / servings),
  );

  /// Columns for the `food_logs` table, except id, user and date.
  Map<String, dynamic> toRow() => {
    'meal': meal.name,
    'dish_id': dishId,
    'dish_name': dishName,
    'serving_label': servingLabel,
    'servings': servings,
    'kcal': nutrition.kcal,
    'protein_g': nutrition.proteinG,
    'carbs_g': nutrition.carbsG,
    'fat_g': nutrition.fatG,
  };
}

/// Today's food log for the signed-in user.
abstract class FoodLogRepository extends ChangeNotifier {
  LogStatus get status;
  String? get error;
  List<FoodLogEntry> get entries;

  Nutrition get totals =>
      entries.fold(Nutrition.zero, (sum, e) => sum + e.nutrition);

  Future<void> load();

  /// Reload if the date has changed since the log was loaded.
  Future<void> refreshIfNewDay();

  Future<void> add(Dish dish, MealSlot meal, double servings);
  Future<void> setServings(String id, double servings);
  Future<void> remove(String id);

  /// Forget everything, e.g. after sign-out.
  void clear();
}
