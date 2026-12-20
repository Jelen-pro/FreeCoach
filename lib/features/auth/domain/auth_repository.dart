import 'package:flutter/foundation.dart';

/// An error that is safe to show to the user.
class AuthFailure implements Exception {
  const AuthFailure(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Notifies listeners when the user signs in or out.
abstract class AuthRepository extends ChangeNotifier {
  bool get signedIn;
  Future<void> signIn(String email, String password);
  Future<void> signUp(String email, String password);
  Future<void> verifySignUp(String email, String code);
  Future<void> sendRecovery(String email);
  Future<void> resetPassword(String email, String code, String newPassword);
  Future<void> signOut();
}
