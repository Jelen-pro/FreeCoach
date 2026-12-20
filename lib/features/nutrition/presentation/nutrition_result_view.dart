import 'package:material_ui/material_ui.dart';

import '../domain/nutrition_calculator.dart';

/// Daily targets, or the reason none are given.
class NutritionResultView extends StatelessWidget {
  const NutritionResultView(this.result, {super.key});
  final NutritionResult result;

  @override
  Widget build(BuildContext context) => switch (result) {
    NeedsProfessional(:final reason) => Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.health_and_safety_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(reason)),
          ],
        ),
      ),
    ),
    final NutritionPlan plan => _PlanView(plan),
  };
}

class _PlanView extends StatelessWidget {
  const _PlanView(this.plan);
  final NutritionPlan plan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text('Daily calories', style: TextStyle(color: muted)),
                Text(
                  '${plan.calorieTarget} kcal',
                  style: theme.textTheme.displaySmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Macro('Protein', '${plan.proteinG} g'),
                    _Macro('Carbs', '${plan.carbsG} g'),
                    _Macro('Fat', '${plan.fatG} g'),
                    _Macro('Water', '${plan.waterLitres} L'),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'BMI ${plan.bmi.toStringAsFixed(1)} (${plan.category.name}). '
          'BMI is only a rough guide, not a health check.',
          style: TextStyle(color: muted),
        ),
        ExpansionTile(
          title: const Text('How we worked this out'),
          tilePadding: EdgeInsets.zero,
          children: [
            for (final a in plan.assumptions)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text('• $a', style: TextStyle(color: muted)),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Macro extends StatelessWidget {
  const _Macro(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(value, style: Theme.of(context).textTheme.titleMedium),
      Text(
        label,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}
