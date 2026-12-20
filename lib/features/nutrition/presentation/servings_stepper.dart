import 'package:material_ui/material_ui.dart';

String formatServings(double s) =>
    s == s.roundToDouble() ? s.toInt().toString() : s.toStringAsFixed(1);

/// Servings in steps of half a serving, from 0.5 to 10.
class ServingsStepper extends StatelessWidget {
  const ServingsStepper({super.key, required this.value, required this.onChanged});
  final double value;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton.filledTonal(
        tooltip: 'Less',
        icon: const Icon(Icons.remove),
        onPressed: value > 0.5 ? () => onChanged(value - 0.5) : null,
      ),
      SizedBox(
        width: 64,
        child: Text(
          formatServings(value),
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      IconButton.filledTonal(
        tooltip: 'More',
        icon: const Icon(Icons.add),
        onPressed: value < 10 ? () => onChanged(value + 0.5) : null,
      ),
    ],
  );
}
