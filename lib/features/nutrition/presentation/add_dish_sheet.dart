import 'package:material_ui/material_ui.dart';

import '../../onboarding/domain/user_profile.dart';
import '../domain/diet_filter.dart';
import '../domain/food_catalog.dart';
import '../domain/food_log.dart';
import 'servings_stepper.dart';

/// Pick a food that fits the person's diet, choose servings, add it.
class AddDishSheet extends StatefulWidget {
  const AddDishSheet({
    super.key,
    required this.catalog,
    required this.profile,
    required this.meal,
    required this.onAdd,
  });

  final FoodCatalog catalog;
  final UserProfile profile;
  final MealSlot meal;
  final Future<void> Function(Dish dish, double servings) onAdd;

  @override
  State<AddDishSheet> createState() => _AddDishSheetState();
}

class _AddDishSheetState extends State<AddDishSheet> {
  String _query = '';
  Dish? _selected;
  double _servings = 1;
  bool _busy = false;
  String? _error;

  Future<void> _add() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onAdd(_selected!, _servings);
      if (mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) {
        setState(() => _error = 'Could not save. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.8,
        child: _selected == null ? _list(context) : _detail(context, _selected!),
      ),
    ),
  );

  Widget _list(BuildContext context) {
    final fitting = [
      for (final d in widget.catalog.dishes)
        if (dishFitsProfile(d, widget.profile)) d,
    ];
    final q = _query.trim().toLowerCase();
    final shown = [
      for (final d in fitting)
        if (q.isEmpty || d.name.toLowerCase().contains(q)) d,
    ];
    final hidden = widget.catalog.dishes.length - fitting.length;
    final muted = TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Add to ${widget.meal.label}', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        TextField(
          key: const Key('search'),
          decoration: const InputDecoration(
            labelText: 'Search foods',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: (v) => setState(() => _query = v),
        ),
        if (hidden > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '$hidden foods hidden by your diet and allergy settings.',
              style: muted,
            ),
          ),
        Expanded(
          child: shown.isEmpty
              ? Center(child: Text('No matching foods.', style: muted))
              : ListView(
                  children: [
                    for (final d in shown)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(d.name),
                        subtitle: Text(
                          '${d.servingLabel} · ${d.nutrition.kcal.round()} kcal · '
                          '${d.nutrition.proteinG.round()} g protein',
                        ),
                        onTap: () => setState(() {
                          _selected = d;
                          _servings = 1;
                        }),
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _detail(BuildContext context, Dish dish) {
    final theme = Theme.of(context);
    final n = dish.nutrition.times(_servings);
    final muted = TextStyle(color: theme.colorScheme.onSurfaceVariant);
    return ListView(
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _busy ? null : () => setState(() => _selected = null),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back'),
          ),
        ),
        Text(dish.name, style: theme.textTheme.headlineSmall),
        Text('1 serving = ${dish.servingLabel}', style: muted),
        const SizedBox(height: 16),
        Center(child: ServingsStepper(value: _servings, onChanged: (v) => setState(() => _servings = v))),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _stat('${n.kcal.round()}', 'kcal'),
                _stat('${n.proteinG.round()} g', 'Protein'),
                _stat('${n.carbsG.round()} g', 'Carbs'),
                _stat('${n.fatG.round()} g', 'Fat'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Estimated from a typical home recipe. ${dish.note}',
          style: muted,
        ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
          ),
        const SizedBox(height: 16),
        FilledButton(
          onPressed: _busy ? null : _add,
          child: Text('Add to ${widget.meal.label}'),
        ),
      ],
    );
  }

  Widget _stat(String value, String label) => Column(
    children: [
      Text(value, style: Theme.of(context).textTheme.titleMedium),
      Text(
        label,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}
