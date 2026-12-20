import 'dart:convert';

import 'package:flutter/services.dart' show AssetBundle;

/// Foods that can be excluded from a user's plan.
enum FoodTag { egg, dairy, chicken, fish, redMeat, peanut, soy, wheat }

/// reference: the USDA food named is the food. proxy: a close stand-in.
enum DataQuality { reference, proxy }

class Nutrition {
  const Nutrition({
    required this.kcal,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fibreG = 0,
  });

  static const zero = Nutrition(kcal: 0, proteinG: 0, carbsG: 0, fatG: 0);

  final double kcal;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fibreG;

  Nutrition operator +(Nutrition o) => Nutrition(
    kcal: kcal + o.kcal,
    proteinG: proteinG + o.proteinG,
    carbsG: carbsG + o.carbsG,
    fatG: fatG + o.fatG,
    fibreG: fibreG + o.fibreG,
  );

  Nutrition times(double factor) => Nutrition(
    kcal: kcal * factor,
    proteinG: proteinG * factor,
    carbsG: carbsG * factor,
    fatG: fatG * factor,
    fibreG: fibreG * factor,
  );
}

class Ingredient {
  const Ingredient({
    required this.id,
    required this.name,
    required this.state,
    required this.quality,
    required this.note,
    required this.tags,
    required this.per100g,
  });

  final String id;
  final String name;

  /// 'raw' or 'cooked': the weight the values refer to.
  final String state;
  final DataQuality quality;
  final String note;
  final Set<FoodTag> tags;
  final Nutrition per100g;
}

class RecipeLine {
  const RecipeLine(this.ingredientId, this.grams);
  final String ingredientId;
  final double grams;
}

/// A home-style dish. Its numbers are estimated from [lines], never measured.
class Dish {
  const Dish({
    required this.id,
    required this.name,
    required this.region,
    required this.category,
    required this.servingLabel,
    required this.servingGrams,
    required this.note,
    required this.lines,
    required this.tags,
    required this.ingredientNames,
    required this.nutrition,
  });

  final String id;
  final String name;

  /// Lower-case names of what it is made from, for allergy and dislike checks.
  final List<String> ingredientNames;

  /// 'south', 'north' or 'pan_indian'.
  final String region;
  final String category;
  final String servingLabel;
  final double servingGrams;
  final String note;
  final List<RecipeLine> lines;
  final Set<FoodTag> tags;

  /// Per serving.
  final Nutrition nutrition;

  /// No chicken, fish or red meat. Eggs and dairy are tracked separately.
  bool get isVegetarian => !tags.any(
    {FoodTag.chicken, FoodTag.fish, FoodTag.redMeat}.contains,
  );
}

class FoodCatalog {
  FoodCatalog._(this.attribution, this.ingredients, this.dishes);

  /// Throws [StateError] if a recipe names an ingredient that doesn't exist.
  factory FoodCatalog.fromJson(
    Map<String, dynamic> ingredientsJson,
    Map<String, dynamic> dishesJson,
  ) {
    final ingredients = <String, Ingredient>{};
    for (final j in ingredientsJson['ingredients'] as List) {
      final m = j as Map<String, dynamic>;
      ingredients[m['id'] as String] = Ingredient(
        id: m['id'] as String,
        name: m['name'] as String,
        state: m['state'] as String,
        quality: DataQuality.values.byName(m['quality'] as String),
        note: (m['note'] as String?) ?? '',
        tags: {
          for (final t in m['tags'] as List) FoodTag.values.byName(t as String),
        },
        per100g: Nutrition(
          kcal: (m['kcal'] as num).toDouble(),
          proteinG: (m['protein_g'] as num).toDouble(),
          carbsG: (m['carbs_g'] as num).toDouble(),
          fatG: (m['fat_g'] as num).toDouble(),
          fibreG: ((m['fibre_g'] as num?) ?? 0).toDouble(),
        ),
      );
    }

    final dishes = <Dish>[];
    for (final j in dishesJson['dishes'] as List) {
      final m = j as Map<String, dynamic>;
      final lines = [
        for (final l in m['lines'] as List)
          RecipeLine(
            (l as Map<String, dynamic>)['ingredient'] as String,
            (l['grams'] as num).toDouble(),
          ),
      ];
      var total = Nutrition.zero;
      final tags = <FoodTag>{};
      for (final line in lines) {
        final ing = ingredients[line.ingredientId];
        if (ing == null) {
          throw StateError(
            'Dish ${m['id']} uses unknown ingredient ${line.ingredientId}',
          );
        }
        total += ing.per100g.times(line.grams / 100);
        tags.addAll(ing.tags);
      }
      dishes.add(
        Dish(
          id: m['id'] as String,
          name: m['name'] as String,
          region: m['region'] as String,
          category: m['category'] as String,
          servingLabel: m['serving'] as String,
          servingGrams: (m['serving_grams'] as num).toDouble(),
          note: m['note'] as String,
          lines: lines,
          tags: tags,
          ingredientNames: [
            for (final l in lines) ingredients[l.ingredientId]!.name.toLowerCase(),
          ],
          nutrition: total,
        ),
      );
    }

    return FoodCatalog._(
      (ingredientsJson['attribution'] as String?) ?? '',
      ingredients,
      dishes,
    );
  }

  /// Reads the data bundled in assets/data/.
  static Future<FoodCatalog> load(AssetBundle bundle) async => FoodCatalog.fromJson(
    jsonDecode(await bundle.loadString('assets/data/ingredients.json'))
        as Map<String, dynamic>,
    jsonDecode(await bundle.loadString('assets/data/dishes.json'))
        as Map<String, dynamic>,
  );

  /// Credit line required wherever the numbers are shown.
  final String attribution;
  final Map<String, Ingredient> ingredients;
  final List<Dish> dishes;
}
