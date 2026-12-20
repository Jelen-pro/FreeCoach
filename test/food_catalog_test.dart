import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/features/nutrition/domain/food_catalog.dart';

Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

FoodCatalog _realCatalog() => FoodCatalog.fromJson(
  _read('assets/data/ingredients.json'),
  _read('assets/data/dishes.json'),
);

void main() {
  group('recipe arithmetic', () {
    final catalog = FoodCatalog.fromJson(
      {
        'ingredients': [
          {
            'id': 'rice',
            'name': 'Rice',
            'state': 'raw',
            'quality': 'reference',
            'fdc_id': 1,
            'tags': <String>[],
            'kcal': 360.0,
            'protein_g': 7.0,
            'carbs_g': 80.0,
            'fat_g': 0.5,
            'fibre_g': 1.0,
          },
          {
            'id': 'ghee',
            'name': 'Ghee',
            'state': 'raw',
            'quality': 'reference',
            'fdc_id': 2,
            'tags': ['dairy'],
            'kcal': 900.0,
            'protein_g': 0.0,
            'carbs_g': 0.0,
            'fat_g': 100.0,
          },
        ],
      },
      {
        'dishes': [
          {
            'id': 'x',
            'name': 'X',
            'region': 'south',
            'category': 'rice',
            'serving': '1 bowl',
            'serving_grams': 200,
            'note': 'n',
            'lines': [
              {'ingredient': 'rice', 'grams': 50},
              {'ingredient': 'ghee', 'grams': 10},
            ],
          },
        ],
      },
    );

    test('a dish adds up its ingredients by weight', () {
      final n = catalog.dishes.single.nutrition;
      expect(n.kcal, closeTo(270, 0.01)); // 180 + 90
      expect(n.proteinG, closeTo(3.5, 0.01));
      expect(n.carbsG, closeTo(40, 0.01));
      expect(n.fatG, closeTo(10.25, 0.01));
      expect(n.fibreG, closeTo(0.5, 0.01)); // missing fibre counts as 0
    });

    test('dish tags come from its ingredients', () {
      expect(catalog.dishes.single.tags, {FoodTag.dairy});
      expect(catalog.dishes.single.isVegetarian, isTrue);
    });

    test('an unknown ingredient is an error, not a silent zero', () {
      expect(
        () => FoodCatalog.fromJson(
          {'ingredients': <dynamic>[]},
          {
            'dishes': [
              {
                'id': 'y',
                'name': 'Y',
                'region': 'south',
                'category': 'rice',
                'serving': '1',
                'serving_grams': 10,
                'note': '',
                'lines': [
                  {'ingredient': 'nope', 'grams': 5},
                ],
              },
            ],
          },
        ),
        throwsStateError,
      );
    });
  });

  group('bundled data', () {
    final catalog = _realCatalog();

    test('has the staple South and North Indian dishes', () {
      final names = catalog.dishes.map((d) => d.name).toSet();
      for (final n in [
        'Idli', 'Plain dosa', 'Masala dosa', 'Upma', 'Pongal', 'Sambar',
        'Rasam', 'Curd rice', 'Lemon rice', 'Plain rice', 'Chapati', 'Roti',
        'Paratha', 'Dal tadka', 'Rajma', 'Chole', 'Khichdi', 'Boiled egg',
        'Chicken curry', 'Fish curry', 'Soya chunks curry',
      ]) {
        expect(names, contains(n));
      }
    });

    test('ids are unique', () {
      expect(
        catalog.dishes.map((d) => d.id).toSet(),
        hasLength(catalog.dishes.length),
      );
      expect(
        catalog.ingredients.keys.toSet(),
        hasLength(catalog.ingredients.length),
      );
    });

    test('ingredient energy roughly matches its macros', () {
      for (final i in catalog.ingredients.values) {
        final fromMacros = 4 * i.per100g.proteinG +
            4 * i.per100g.carbsG +
            9 * i.per100g.fatG;
        expect(
          (i.per100g.kcal - fromMacros).abs(),
          lessThanOrEqualTo(0.15 * i.per100g.kcal + 10),
          reason: i.id,
        );
      }
    });

    test('dish servings are plausible', () {
      for (final d in catalog.dishes) {
        expect(d.nutrition.kcal, inInclusiveRange(40, 800), reason: d.id);
        final fromMacros = 4 * d.nutrition.proteinG +
            4 * d.nutrition.carbsG +
            9 * d.nutrition.fatG;
        expect(
          (d.nutrition.kcal - fromMacros).abs(),
          lessThanOrEqualTo(0.2 * d.nutrition.kcal + 10),
          reason: d.id,
        );
      }
    });

    test('stand-in ingredients explain themselves', () {
      for (final i in catalog.ingredients.values) {
        if (i.quality == DataQuality.proxy) {
          expect(i.note, isNotEmpty, reason: i.id);
        }
      }
    });

    test('meat dishes carry their meat tag', () {
      Dish d(String id) => catalog.dishes.firstWhere((x) => x.id == id);
      expect(d('chicken_curry').tags, contains(FoodTag.chicken));
      expect(d('fish_curry').tags, contains(FoodTag.fish));
      expect(d('chicken_curry').isVegetarian, isFalse);
      expect(d('sambar').isVegetarian, isTrue);
      expect(d('soya_chunks_curry').tags, contains(FoodTag.soy));
    });

    test('credits USDA', () {
      expect(catalog.attribution, contains('FoodData Central'));
    });
  });
}
