import 'package:material_ui/material_ui.dart';

import '../../nutrition/domain/food_log.dart';
import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/presentation/nutrition_result_view.dart';
import '../../nutrition/presentation/progress_summary.dart';
import '../../onboarding/domain/user_profile.dart';
import '../../onboarding/presentation/labels.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.profile,
    required this.log,
    this.actions,
  });
  final UserProfile profile;
  final FoodLogRepository log;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = calculateNutrition(profile.toBody(DateTime.now().year));
    return Scaffold(
      appBar: AppBar(title: const Text('Home'), actions: actions),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Hi, ${profile.firstName}', style: theme.textTheme.headlineMedium),
          Text(
            'Goal: ${profile.goal.label}',
            style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          if (log.status == LogStatus.ready)
            ProgressSummary(
              eaten: log.totals,
              targetKcal: result is NutritionPlan ? result.calorieTarget : null,
              targetProteinG: result is NutritionPlan ? result.proteinG : null,
            ),
          const SizedBox(height: 8),
          NutritionResultView(result),
        ],
      ),
    );
  }
}
