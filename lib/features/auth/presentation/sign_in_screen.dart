import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/auth_repository.dart';
import '../domain/validators.dart';
import 'auth_widgets.dart';
import 'code_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with SubmitState<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _creating = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    await run(() async {
      if (_creating) {
        await widget.auth.signUp(email, _password.text);
        // With email confirmation off, sign-up already created the session.
        if (mounted && !widget.auth.signedIn) {
          context.push('/verify', extra: CodeArgs(email, CodeMode.signUp));
        }
      } else {
        // The router opens the app once the session exists.
        await widget.auth.signIn(email, _password.text);
      }
    });
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: _creating ? 'Create your account' : 'Welcome back',
    children: [
      Form(
        key: _form,
        child: Column(
          children: [
            TextFormField(
              key: const Key('email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: validateEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('password'),
              controller: _password,
              obscureText: true,
              autofillHints: [
                _creating
                    ? AutofillHints.newPassword
                    : AutofillHints.password,
              ],
              decoration: const InputDecoration(labelText: 'Password'),
              validator: _creating
                  ? validatePassword
                  : (v) => (v ?? '').isEmpty ? 'Enter your password' : null,
            ),
          ],
        ),
      ),
      ErrorText(error),
      FilledButton(
        onPressed: busy ? null : _submit,
        child: Text(_creating ? 'Create account' : 'Sign in'),
      ),
      TextButton(
        onPressed: busy
            ? null
            : () => setState(() {
                _creating = !_creating;
                error = null;
              }),
        child: Text(
          _creating ? 'Have an account? Sign in' : 'New here? Create account',
        ),
      ),
      if (!_creating)
        TextButton(
          onPressed: busy ? null : () => context.push('/forgot'),
          child: const Text('Forgot password?'),
        ),
    ],
  );
}
