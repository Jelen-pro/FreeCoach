import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:freecoach/app/app.dart';
import 'package:freecoach/features/auth/domain/auth_repository.dart';
import 'package:freecoach/features/nutrition/domain/food_catalog.dart';
import 'package:freecoach/features/nutrition/domain/food_log.dart';
import 'package:freecoach/features/onboarding/domain/profile_repository.dart';

import 'fake_auth_repository.dart';
import 'fake_profile_repository.dart';

Map<String, dynamic> _read(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

/// The real bundled food data, read from disk.
FoodCatalog testCatalog() => FoodCatalog.fromJson(
  _read('assets/data/ingredients.json'),
  _read('assets/data/dishes.json'),
);

class FakeFoodLogRepository extends FoodLogRepository {
  LogStatus _status = LogStatus.idle;
  final _entries = <FoodLogEntry>[];
  var _next = 0;

  @override
  LogStatus get status => _status;
  @override
  String? get error => null;
  @override
  List<FoodLogEntry> get entries => List.unmodifiable(_entries);

  @override
  Future<void> load() async {
    _status = LogStatus.ready;
    notifyListeners();
  }

  @override
  Future<void> refreshIfNewDay() async {}

  @override
  Future<void> add(Dish dish, MealSlot meal, double servings) async {
    _entries.add(FoodLogEntry.fromDish(dish, meal, servings, id: '${_next++}'));
    notifyListeners();
  }

  @override
  Future<void> setServings(String id, double servings) async {
    final i = _entries.indexWhere((e) => e.id == id);
    _entries[i] = _entries[i].withServings(servings);
    notifyListeners();
  }

  @override
  Future<void> remove(String id) async {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  @override
  void clear() {
    _status = LogStatus.idle;
    _entries.clear();
    notifyListeners();
  }
}

/// The whole app wired to fakes.
Widget testApp({
  AuthRepository? auth,
  ProfileRepository? profiles,
  FoodLogRepository? foodLog,
}) => FreeCoachApp(
  auth: auth ?? FakeAuthRepository(signedIn: true),
  profiles: profiles ?? FakeProfileRepository(profile: sampleProfile()),
  foodLog: foodLog ?? FakeFoodLogRepository(),
  catalog: testCatalog(),
);
