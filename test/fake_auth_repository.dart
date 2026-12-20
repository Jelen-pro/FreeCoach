import 'package:freecoach/features/auth/domain/auth_repository.dart';

class FakeAuthRepository extends AuthRepository {
  FakeAuthRepository({this.signedIn = false});

  @override
  bool signedIn;
  final calls = <String>[];

  void _set(bool value) {
    signedIn = value;
    notifyListeners();
  }

  @override
  Future<void> signIn(String email, String password) async {
    calls.add('signIn $email');
    _set(true);
  }

  @override
  Future<void> signUp(String email, String password) async =>
      calls.add('signUp $email');

  @override
  Future<void> verifySignUp(String email, String code) async {
    calls.add('verifySignUp $code');
    _set(true);
  }

  @override
  Future<void> sendRecovery(String email) async => calls.add('recovery $email');

  @override
  Future<void> resetPassword(String email, String code, String pw) async {
    calls.add('reset $code');
    _set(true);
  }

  @override
  Future<void> signOut() async => _set(false);
}
