import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/auth_repository.dart';

class SupabaseAuthRepository extends AuthRepository {
  SupabaseAuthRepository() {
    _sub = _auth.onAuthStateChange.listen((_) {
      if (!_hold) notifyListeners();
    });
  }

  final _auth = Supabase.instance.client.auth;
  late final StreamSubscription<AuthState> _sub;

  // Set while a password reset is half done, so the router doesn't open the
  // app before the new password is saved.
  bool _hold = false;

  @override
  bool get signedIn => _auth.currentSession != null;

  @override
  Future<void> signIn(String email, String password) =>
      _guard(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<void> signUp(String email, String password) =>
      _guard(() => _auth.signUp(email: email, password: password));

  @override
  Future<void> verifySignUp(String email, String code) => _guard(
    () => _auth.verifyOTP(email: email, token: code, type: OtpType.signup),
  );

  @override
  Future<void> sendRecovery(String email) =>
      _guard(() => _auth.resetPasswordForEmail(email));

  @override
  Future<void> resetPassword(String email, String code, String newPassword) =>
      _guard(() async {
        _hold = true;
        try {
          await _auth.verifyOTP(
            email: email,
            token: code,
            type: OtpType.recovery,
          );
          await _auth.updateUser(UserAttributes(password: newPassword));
        } catch (_) {
          // Never stay signed in on a recovery session without a new password.
          if (_auth.currentSession != null) await _auth.signOut();
          rethrow;
        } finally {
          _hold = false;
        }
        notifyListeners();
      });

  @override
  Future<void> signOut() => _guard(_auth.signOut);

  Future<void> _guard(Future<void> Function() run) async {
    try {
      await run();
    } on AuthException catch (e) {
      throw AuthFailure(e.message);
    } on Exception {
      throw const AuthFailure(
        'Could not reach the server. Check your connection and try again.',
      );
    }
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
