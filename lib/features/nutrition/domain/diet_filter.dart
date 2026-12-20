import '../../onboarding/domain/user_profile.dart';
import 'food_catalog.dart';

// Words people type for an allergy, mapped to the food tags they mean.
const _allergyWords = {
  'peanut': FoodTag.peanut,
  'groundnut': FoodTag.peanut,
  'soy': FoodTag.soy,
  'wheat': FoodTag.wheat,
  'gluten': FoodTag.wheat,
  'egg': FoodTag.egg,
  'milk': FoodTag.dairy,
  'dairy': FoodTag.dairy,
  'lactose': FoodTag.dairy,
  'fish': FoodTag.fish,
  'chicken': FoodTag.chicken,
};

/// Whether a dish is safe to suggest to this person. Errs on the side of
/// hiding: an allergy or dislike that matches a dish or an ingredient hides it.
bool dishFitsProfile(Dish dish, UserProfile p) {
  final t = dish.tags;
  if (!p.eatsEggs && t.contains(FoodTag.egg)) return false;
  if (!p.eatsDairy && t.contains(FoodTag.dairy)) return false;
  if (t.contains(FoodTag.chicken) && (p.vegetarian || !p.eatsChicken)) {
    return false;
  }
  if (t.contains(FoodTag.fish) && (p.vegetarian || !p.eatsFish)) return false;
  if (t.contains(FoodTag.redMeat) && (p.vegetarian || !p.eatsRedMeat)) {
    return false;
  }

  for (final raw in p.allergies) {
    final term = raw.trim().toLowerCase();
    if (term.length < 3) continue;
    for (final e in _allergyWords.entries) {
      if (term.contains(e.key) && t.contains(e.value)) return false;
    }
    if (_mentions(dish, term)) return false;
  }
  for (final raw in p.dislikedFoods) {
    final term = raw.trim().toLowerCase();
    if (term.length >= 3 && _mentions(dish, term)) return false;
  }
  return true;
}

bool _mentions(Dish d, String term) =>
    d.name.toLowerCase().contains(term) ||
    d.ingredientNames.any((n) => n.contains(term));
