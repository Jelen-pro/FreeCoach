import 'package:material_ui/material_ui.dart';

import '../../onboarding/domain/user_profile.dart';
import '../domain/food_catalog.dart';
import '../domain/food_log.dart';
import '../domain/nutrition_calculator.dart';
import 'add_dish_sheet.dart';
import 'progress_summary.dart';
import 'servings_stepper.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({
    super.key,
    required this.profile,
    required this.catalog,
    required this.log,
  });

  final UserProfile profile;
  final FoodCatalog catalog;
  final FoodLogRepository log;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Nutrition')),
    body: ListenableBuilder(
      listenable: log,
      builder: (context, _) {
        if (log.status == LogStatus.failed) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(log.error ?? 'Something went wrong.'),
                const SizedBox(height: 16),
                FilledButton(onPressed: log.load, child: const Text('Retry')),
              ],
            ),
          );
        }
        if (log.status != LogStatus.ready) {
          return const Center(child: CircularProgressIndicator());
        }
        return _Day(profile: profile, catalog: catalog, log: log);
      },
    ),
  );
}

class _Day extends StatelessWidget {
  const _Day({required this.profile, required this.catalog, required this.log});
  final UserProfile profile;
  final FoodCatalog catalog;
  final FoodLogRepository log;

  /// Runs a change and tells the person if it didn't save.
  Future<void> _try(BuildContext context, Future<void> Function() change) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await change();
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not save. Check your connection.')),
      );
    }
  }

  Future<void> _edit(BuildContext context, FoodLogEntry e) async {
    final servings = await showDialog<double>(
      context: context,
      builder: (context) {
        var value = e.servings;
        return StatefulBuilder(
          builder: (context, setState) => AlertDialog(
            title: Text(e.dishName),
            content: ServingsStepper(
              value: value,
              onChanged: (v) => setState(() => value = v),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, value),
                child: const Text('Save'),
              ),
            ],
          ),
        );
      },
    );
    if (servings != null && servings != e.servings && context.mounted) {
      await _try(context, () => log.setServings(e.id, servings));
    }
  }

  @override
  Widget build(BuildContext context) {
    final plan = calculateNutrition(profile.toBody(DateTime.now().year));
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProgressSummary(
          eaten: log.totals,
          targetKcal: plan is NutritionPlan ? plan.calorieTarget : null,
          targetProteinG: plan is NutritionPlan ? plan.proteinG : null,
        ),
        for (final meal in MealSlot.values) ...[
          const SizedBox(height: 8),
          _MealCard(
            meal: meal,
            entries: [for (final e in log.entries) if (e.meal == meal) e],
            onAdd: () => showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              builder: (_) => AddDishSheet(
                catalog: catalog,
                profile: profile,
                meal: meal,
                onAdd: (dish, servings) => log.add(dish, meal, servings),
              ),
            ),
            onEdit: (e) => _edit(context, e),
            onRemove: (e) => _try(context, () => log.remove(e.id)),
          ),
        ],
        const SizedBox(height: 16),
        Text(
          'Dish values are estimates from typical home recipes. '
          '${catalog.attribution}',
          style: muted.copyWith(fontSize: 12),
        ),
      ],
    );
  }
}

class _MealCard extends StatelessWidget {
  const _MealCard({
    required this.meal,
    required this.entries,
    required this.onAdd,
    required this.onEdit,
    required this.onRemove,
  });

  final MealSlot meal;
  final List<FoodLogEntry> entries;
  final VoidCallback onAdd;
  final void Function(FoodLogEntry) onEdit;
  final void Function(FoodLogEntry) onRemove;

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final kcal = entries.fold<double>(0, (s, e) => s + e.nutrition.kcal);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    meal.label,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                if (entries.isNotEmpty) Text('${kcal.round()} kcal', style: muted),
                const SizedBox(width: 8),
              ],
            ),
            for (final e in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.dishName),
                subtitle: Text('${formatServings(e.servings)} × ${e.servingLabel}'),
                onTap: () => onEdit(e),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${e.nutrition.kcal.round()} kcal', style: muted),
                    IconButton(
                      tooltip: 'Remove ${e.dishName}',
                      icon: const Icon(Icons.close),
                      onPressed: () => onRemove(e),
                    ),
                  ],
                ),
              ),
            TextButton.icon(
              key: Key('add-${meal.name}'),
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add food'),
            ),
          ],
        ),
      ),
    );
  }
}
