import 'package:material_ui/material_ui.dart';

import '../domain/food_catalog.dart';

/// Calories and protein eaten so far, against the targets when there are any.
class ProgressSummary extends StatelessWidget {
  const ProgressSummary({
    super.key,
    required this.eaten,
    this.targetKcal,
    this.targetProteinG,
  });

  final Nutrition eaten;
  final int? targetKcal;
  final int? targetProteinG;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    final kcal = eaten.kcal.round();
    final protein = eaten.proteinG.round();
    final left = targetKcal == null ? null : targetKcal! - kcal;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$kcal kcal eaten', style: theme.textTheme.titleLarge),
            if (left != null) ...[
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: (kcal / targetKcal!).clamp(0.0, 1.0),
                borderRadius: BorderRadius.circular(4),
              ),
              const SizedBox(height: 4),
              Text(
                left >= 0 ? '$left kcal left' : '${-left} kcal over',
                style: muted,
              ),
            ],
            const SizedBox(height: 16),
            Text(
              targetProteinG == null
                  ? 'Protein $protein g'
                  : 'Protein $protein / $targetProteinG g',
            ),
            if (targetProteinG != null) ...[
              const SizedBox(height: 4),
              LinearProgressIndicator(
                value: (protein / targetProteinG!).clamp(0.0, 1.0),
                borderRadius: BorderRadius.circular(4),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Carbs ${eaten.carbsG.round()} g · Fat ${eaten.fatG.round()} g',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
