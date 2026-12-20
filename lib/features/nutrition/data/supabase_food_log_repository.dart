import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/food_catalog.dart';
import '../domain/food_log.dart';

class SupabaseFoodLogRepository extends FoodLogRepository {
  final _db = Supabase.instance.client;
  LogStatus _status = LogStatus.idle;
  var _entries = <FoodLogEntry>[];
  String? _error;
  String? _loadedDay;

  // Bumped on clear(), so a slow load can't resurrect a signed-out user.
  int _generation = 0;

  @override
  LogStatus get status => _status;
  @override
  String? get error => _error;
  @override
  List<FoodLogEntry> get entries => List.unmodifiable(_entries);

  static String _today() {
    final n = DateTime.now();
    return '${n.year}-${n.month.toString().padLeft(2, '0')}-'
        '${n.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<void> load() async {
    final generation = ++_generation;
    final day = _today();
    _status = LogStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final rows = await _db
          .from('food_logs')
          .select()
          .eq('logged_on', day)
          .order('created_at');
      if (generation != _generation) return;
      _entries = [for (final r in rows) FoodLogEntry.fromRow(r)];
      _loadedDay = day;
      _status = LogStatus.ready;
    } catch (e) {
      if (generation != _generation) return;
      debugPrint('Food log load failed: $e');
      _error = 'Could not load today’s food log. Check your connection.';
      _status = LogStatus.failed;
    }
    notifyListeners();
  }

  @override
  Future<void> refreshIfNewDay() async {
    if (_status == LogStatus.ready && _loadedDay != _today()) await load();
  }

  @override
  Future<void> add(Dish dish, MealSlot meal, double servings) async {
    // A log left open past midnight must not file food under yesterday.
    await refreshIfNewDay();
    final entry = FoodLogEntry.fromDish(dish, meal, servings, id: '');
    final row = await _db
        .from('food_logs')
        .insert({...entry.toRow(), 'logged_on': _loadedDay ?? _today()})
        .select()
        .single();
    _entries = [..._entries, FoodLogEntry.fromRow(row)];
    notifyListeners();
  }

  @override
  Future<void> setServings(String id, double servings) async {
    final updated = _entries.firstWhere((e) => e.id == id).withServings(servings);
    final row = await _db
        .from('food_logs')
        .update({
          'servings': updated.servings,
          'kcal': updated.nutrition.kcal,
          'protein_g': updated.nutrition.proteinG,
          'carbs_g': updated.nutrition.carbsG,
          'fat_g': updated.nutrition.fatG,
        })
        .eq('id', id)
        .select()
        .single();
    _entries = [
      for (final e in _entries) e.id == id ? FoodLogEntry.fromRow(row) : e,
    ];
    notifyListeners();
  }

  @override
  Future<void> remove(String id) async {
    await _db.from('food_logs').delete().eq('id', id);
    _entries = _entries.where((e) => e.id != id).toList();
    notifyListeners();
  }

  @override
  void clear() {
    _generation++;
    _status = LogStatus.idle;
    _entries = [];
    _error = null;
    _loadedDay = null;
    notifyListeners();
  }
}
