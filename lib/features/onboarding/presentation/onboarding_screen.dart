import 'package:material_ui/material_ui.dart';

import '../../nutrition/domain/nutrition_calculator.dart';
import '../../nutrition/presentation/nutrition_result_view.dart';
import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';
import 'labels.dart';

const _titles = ['About you', 'Your goal', 'Your food', 'Your daily targets'];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.profiles});
  final ProfileRepository profiles;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _forms = List.generate(3, (_) => GlobalKey<FormState>());
  final _name = TextEditingController();
  final _birthYear = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  final _target = TextEditingController();
  final _allergies = TextEditingController();
  final _dislikes = TextEditingController();

  int _step = 0;
  Sex? _sex;
  FitnessGoal? _goal;
  ActivityLevel? _activity;
  bool _underCare = false;
  bool _vegetarian = false;
  bool _eggs = true;
  bool _dairy = true;
  bool _chicken = false;
  bool _fish = false;
  bool _redMeat = false;
  Budget _budget = Budget.moderate;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _birthYear, _height, _weight, _target, _allergies, _dislikes]) {
      c.dispose();
    }
    super.dispose();
  }

  List<String> _list(String s) => s
      .split(',')
      .map((e) => e.trim())
      .where((e) => e.isNotEmpty)
      .take(30)
      .toList();

  UserProfile _draft() => UserProfile(
    fullName: _name.text.trim(),
    birthYear: int.parse(_birthYear.text.trim()),
    sex: _sex!,
    heightCm: double.parse(_height.text.trim()),
    weightKg: double.parse(_weight.text.trim()),
    targetWeightKg: double.parse(_target.text.trim()),
    goal: _goal!,
    activity: _activity!,
    underCare: _underCare,
    vegetarian: _vegetarian,
    eatsEggs: _eggs,
    eatsDairy: _dairy,
    eatsChicken: !_vegetarian && _chicken,
    eatsFish: !_vegetarian && _fish,
    eatsRedMeat: !_vegetarian && _redMeat,
    allergies: _list(_allergies.text),
    dislikedFoods: _list(_dislikes.text),
    budget: _budget,
  );

  void _next() {
    if (_forms[_step].currentState!.validate()) setState(() => _step++);
  }

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      // The router opens the app once the saved profile arrives.
      await widget.profiles.save(_draft());
    } catch (e) {
      debugPrint('Profile save failed: $e');
      if (mounted) {
        setState(() => _error = 'Could not save. Check your connection and try again.');
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? Function(String?) _range(String label, double min, double max) =>
      (v) {
        final n = double.tryParse((v ?? '').trim());
        return n == null || n < min || n > max
            ? 'Enter $label between ${min.round()} and ${max.round()}'
            : null;
      };

  Widget _number(String key, String label, String suffix, double min, double max) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          key: Key(key),
          controller: switch (key) {
            'height' => _height,
            'weight' => _weight,
            _ => _target,
          },
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(labelText: label, suffixText: suffix),
          validator: _range(label.toLowerCase(), min, max),
        ),
      );

  Widget _dropdown<T>(
    String key,
    String label,
    T? value,
    List<T> items,
    String Function(T) text,
    ValueChanged<T?> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: DropdownButtonFormField<T>(
      key: Key(key),
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      items: [
        for (final i in items) DropdownMenuItem(value: i, child: Text(text(i))),
      ],
      onChanged: onChanged,
      validator: (v) => v == null ? 'Choose one' : null,
    ),
  );

  Widget _aboutYou() => Column(
    children: [
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          key: const Key('name'),
          controller: _name,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
          validator: (v) {
            final s = (v ?? '').trim();
            return s.isEmpty || s.length > 80 ? 'Enter your name' : null;
          },
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 16),
        child: TextFormField(
          key: const Key('birthYear'),
          controller: _birthYear,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Birth year'),
          validator: (v) {
            final y = int.tryParse((v ?? '').trim());
            final age = y == null ? -1 : DateTime.now().year - y;
            return age < 10 || age > 100 ? 'Enter a valid birth year' : null;
          },
        ),
      ),
      _dropdown<Sex>(
        'sex',
        'Sex (used only in the calorie equation)',
        _sex,
        Sex.values,
        (s) => s.label,
        (v) => setState(() => _sex = v),
      ),
      _number('height', 'Height', 'cm', 100, 250),
      _number('weight', 'Current weight', 'kg', 30, 300),
      _number('target', 'Target weight', 'kg', 30, 300),
    ],
  );

  Widget _goalStep() => Column(
    children: [
      _dropdown<FitnessGoal>(
        'goal',
        'Fitness goal',
        _goal,
        FitnessGoal.values,
        (g) => g.label,
        (v) => setState(() => _goal = v),
      ),
      _dropdown<ActivityLevel>(
        'activity',
        'Activity level',
        _activity,
        ActivityLevel.values,
        (a) => a.label,
        (v) => setState(() => _activity = v),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        value: _underCare,
        onChanged: (v) => setState(() => _underCare = v ?? false),
        title: const Text(
          "I'm pregnant or breastfeeding, have a medical condition, or have "
          'had an eating disorder',
        ),
        subtitle: const Text(
          "We'll suggest a professional instead of giving calorie targets.",
        ),
      ),
    ],
  );

  Widget _foodStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SwitchListTile(
        key: const Key('vegetarian'),
        contentPadding: EdgeInsets.zero,
        title: const Text('Vegetarian'),
        value: _vegetarian,
        onChanged: (v) => setState(() => _vegetarian = v),
      ),
      const Text('I eat'),
      Wrap(
        spacing: 8,
        children: [
          _chip('Eggs', _eggs, (v) => _eggs = v),
          _chip('Dairy', _dairy, (v) => _dairy = v),
          if (!_vegetarian) ...[
            _chip('Chicken', _chicken, (v) => _chicken = v),
            _chip('Fish', _fish, (v) => _fish = v),
            _chip('Red meat', _redMeat, (v) => _redMeat = v),
          ],
        ],
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _allergies,
        decoration: const InputDecoration(
          labelText: 'Food allergies',
          helperText: 'Separate with commas, e.g. peanuts, shellfish',
        ),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _dislikes,
        decoration: const InputDecoration(
          labelText: 'Foods you dislike',
          helperText: 'Separate with commas',
        ),
      ),
      const SizedBox(height: 16),
      const Text('Food budget'),
      const SizedBox(height: 8),
      SegmentedButton<Budget>(
        segments: [
          for (final b in Budget.values)
            ButtonSegment(value: b, label: Text(b.label)),
        ],
        selected: {_budget},
        onSelectionChanged: (s) => setState(() => _budget = s.first),
      ),
    ],
  );

  Widget _chip(String label, bool selected, void Function(bool) set) =>
      FilterChip(
        label: Text(label),
        selected: selected,
        onSelected: (v) => setState(() => set(v)),
      );

  Widget _review() => NutritionResultView(
    calculateNutrition(_draft().toBody(DateTime.now().year)),
  );

  @override
  Widget build(BuildContext context) {
    final last = _step == 3;
    return Scaffold(
      appBar: AppBar(title: const Text('Set up FreeCoach')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            LinearProgressIndicator(value: (_step + 1) / 4),
            const SizedBox(height: 24),
            Text(_titles[_step], style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            if (_step < 3)
              Form(
                key: _forms[_step],
                child: [_aboutYou, _goalStep, _foodStep][_step](),
              )
            else
              _review(),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            const SizedBox(height: 24),
            Row(
              children: [
                if (_step > 0)
                  TextButton(
                    onPressed: _saving ? null : () => setState(() => _step--),
                    child: const Text('Back'),
                  ),
                const Spacer(),
                FilledButton(
                  onPressed: _saving ? null : (last ? _save : _next),
                  child: Text(last ? 'Save and start' : 'Next'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
