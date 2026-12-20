// Builds assets/data/ingredients.json from the USDA FoodData Central
// "SR Legacy" CSV download (public domain, CC0).
//
//   dart run tool/build_food_data.dart <folder containing food_nutrient.csv>
import 'dart:convert';
import 'dart:io';

const _nutrients = {
  '1008': 'kcal',
  '1003': 'protein_g',
  '1005': 'carbs_g',
  '1004': 'fat_g',
  '1079': 'fibre_g',
};

const _attribution =
    'Nutrient values: U.S. Department of Agriculture, Agricultural Research '
    'Service. FoodData Central, SR Legacy (April 2018). fdc.nal.usda.gov. '
    'Public domain (CC0 1.0). Dish values are FreeCoach estimates built from '
    'these ingredient values.';

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run tool/build_food_data.dart <usda folder>');
    exit(64);
  }
  final sources =
      (jsonDecode(File('tool/ingredient_sources.json').readAsStringSync())
              as List)
          .cast<Map<String, dynamic>>();
  final wanted = {for (final s in sources) s['fdc'] as int};

  // Lines look like: "id","fdc_id","nutrient_id","amount",...
  final row = RegExp(r'^"\d+","(\d+)","(\d+)","([^"]*)"');
  final values = <int, Map<String, double>>{};
  for (final line in File('${args[0]}/food_nutrient.csv').readAsLinesSync()) {
    final m = row.firstMatch(line);
    if (m == null) continue;
    final fdc = int.parse(m[1]!);
    final key = _nutrients[m[2]];
    final amount = double.tryParse(m[3]!);
    if (key == null || amount == null || !wanted.contains(fdc)) continue;
    (values[fdc] ??= {})[key] = amount;
  }

  final out = <Map<String, dynamic>>[];
  var failed = false;
  for (final s in sources) {
    final v = values[s['fdc']] ?? const <String, double>{};
    final missing = [
      'kcal',
      'protein_g',
      'carbs_g',
      'fat_g',
    ].where((k) => !v.containsKey(k));
    if (missing.isNotEmpty) {
      stderr.writeln('${s['id']} (fdc ${s['fdc']}): missing $missing');
      failed = true;
      continue;
    }
    out.add({
      'id': s['id'],
      'name': s['name'],
      'state': s['state'],
      'quality': s['quality'],
      'note': s['note'] ?? '',
      'tags': s['tags'],
      'fdc_id': s['fdc'],
      ...v,
    });
  }
  if (failed) exit(1);

  File('assets/data/ingredients.json')
    ..createSync(recursive: true)
    ..writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert({'attribution': _attribution, 'ingredients': out})}\n',
    );
  stdout.writeln('Wrote ${out.length} ingredients.');
}
