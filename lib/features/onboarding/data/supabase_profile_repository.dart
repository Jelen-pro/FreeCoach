import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/profile_repository.dart';
import '../domain/user_profile.dart';

class SupabaseProfileRepository extends ProfileRepository {
  final _db = Supabase.instance.client;
  ProfileStatus _status = ProfileStatus.idle;
  UserProfile? _profile;
  String? _error;

  // Bumped on clear(), so a slow load can't resurrect a signed-out user.
  int _generation = 0;

  @override
  ProfileStatus get status => _status;
  @override
  UserProfile? get profile => _profile;
  @override
  String? get error => _error;

  @override
  Future<void> load() async {
    final generation = ++_generation;
    _status = ProfileStatus.loading;
    _error = null;
    notifyListeners();
    try {
      final row = await _db
          .from('profiles')
          .select()
          .eq('id', _db.auth.currentUser!.id)
          .single();
      if (generation != _generation) return;
      _profile = UserProfile.fromRow(row);
      _status = ProfileStatus.ready;
    } catch (e) {
      if (generation != _generation) return;
      debugPrint('Profile load failed: $e');
      _error = 'Could not load your profile. Check your connection.';
      _status = ProfileStatus.failed;
    }
    notifyListeners();
  }

  @override
  Future<void> save(UserProfile profile) async {
    final saved = await _db
        .from('profiles')
        .update(profile.toRow())
        .eq('id', _db.auth.currentUser!.id)
        .select();
    // Row-level security hides rows that aren't yours: no row means no save.
    if (saved.isEmpty) throw StateError('Profile row not found');
    _profile = profile;
    notifyListeners();
  }

  @override
  void clear() {
    _generation++;
    _status = ProfileStatus.idle;
    _profile = null;
    _error = null;
    notifyListeners();
  }
}
