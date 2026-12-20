import 'package:flutter_test/flutter_test.dart';
import 'package:freecoach/features/nutrition/domain/diet_filter.dart';
import 'package:freecoach/features/nutrition/domain/food_catalog.dart';
import 'package:freecoach/features/onboarding/domain/user_profile.dart';

import 'fake_profile_repository.dart';
import 'test_app.dart';

UserProfile _with({
  bool vegetarian = false,
  bool eggs = true,
  bool dairy = true,
  bool chicken = true,
  bool fish = true,
  List<String> allergies = const [],
  List<String> dislikes = const [],
}) {
  final p = sampleProfile();
  return UserProfile(
    fullName: p.fullName,
    birthYear: p.birthYear,
    sex: p.sex,
    heightCm: p.heightCm,
    weightKg: p.weightKg,
    targetWeightKg: p.targetWeightKg,
    goal: p.goal,
    activity: p.activity,
    underCare: false,
    vegetarian: vegetarian,
    eatsEggs: eggs,
    eatsDairy: dairy,
    eatsChicken: chicken && !vegetarian,
    eatsFish: fish && !vegetarian,
    eatsRedMeat: false,
    allergies: allergies,
    dislikedFoods: dislikes,
    budget: Budget.low,
  );
}

Set<String> _ids(UserProfile p) => {
  for (final d in testCatalog().dishes)
    if (dishFitsProfile(d, p)) d.id,
};

void main() {
  test('a non-vegetarian who eats everything sees every dish', () {
    expect(_ids(_with()), hasLength(testCatalog().dishes.length));
  });

  test('vegetarians never see meat', () {
    final ids = _ids(_with(vegetarian: true));
    expect(ids, isNot(contains('chicken_curry')));
    expect(ids, isNot(contains('fish_curry')));
    expect(ids, contains('sambar'));
  });

  test('meats are excluded one by one', () {
    final ids = _ids(_with(chicken: false));
    expect(ids, isNot(contains('chicken_curry')));
    expect(ids, contains('fish_curry'));
  });

  test('no eggs, no dairy', () {
    expect(_ids(_with(eggs: false)), isNot(contains('egg_bhurji')));
    final ids = _ids(_with(dairy: false));
    for (final id in ['curd', 'milk', 'curd_rice', 'pongal', 'khichdi']) {
      expect(ids, isNot(contains(id)), reason: id);
    }
  });

  test('allergies hide matching dishes', () {
    final peanut = _ids(_with(allergies: ['Peanuts']));
    expect(peanut, isNot(contains('peanuts')));
    expect(peanut, isNot(contains('lemon_rice')));
    expect(_ids(_with(allergies: ['gluten'])), isNot(contains('chapati')));
    expect(_ids(_with(allergies: ['soya'])), isNot(contains('soya_chunks_curry')));
  });

  test('disliked foods hide dishes made with them', () {
    final ids = _ids(_with(dislikes: ['brinjal']));
    expect(ids, isNot(contains('sambar')));
    expect(_ids(_with(dislikes: ['mushroom'])), hasLength(testCatalog().dishes.length));
  });

  test('a dish with a stand-in tag still obeys tags', () {
    final catalog = testCatalog();
    final soy = catalog.dishes.firstWhere((d) => d.id == 'soya_chunks_curry');
    expect(soy.tags, contains(FoodTag.soy));
  });
}
