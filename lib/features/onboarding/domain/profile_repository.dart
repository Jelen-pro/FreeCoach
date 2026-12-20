import 'package:flutter/foundation.dart';

import 'user_profile.dart';

enum ProfileStatus { idle, loading, ready, failed }

/// Holds the signed-in user's profile. Notifies when status or profile change.
abstract class ProfileRepository extends ChangeNotifier {
  ProfileStatus get status;

  /// Null until the user has finished onboarding.
  UserProfile? get profile;

  String? get error;

  Future<void> load();
  Future<void> save(UserProfile profile);

  /// Forget everything, e.g. after sign-out.
  void clear();
}
