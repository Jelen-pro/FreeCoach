import 'package:material_ui/material_ui.dart';

import '../domain/auth_repository.dart';
import '../domain/validators.dart';
import 'auth_widgets.dart';

enum CodeMode { signUp, recovery }

class CodeArgs {
  const CodeArgs(this.email, this.mode);
  final String email;
  final CodeMode mode;
}

/// Confirms an email address, or resets a password, with the emailed code.
class CodeScreen extends StatefulWidget {
  const CodeScreen({super.key, required this.auth, required this.args});
  final AuthRepository auth;
  final CodeArgs args;

  @override
  State<CodeScreen> createState() => _CodeScreenState();
}

class _CodeScreenState extends State<CodeScreen> with SubmitState<CodeScreen> {
  final _form = GlobalKey<FormState>();
  final _code = TextEditingController();
  final _password = TextEditingController();

  bool get _recovery => widget.args.mode == CodeMode.recovery;

  @override
  void dispose() {
    _code.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final email = widget.args.email;
    final code = _code.text.trim();
    // The router opens the app once the session exists.
    await run(
      () => _recovery
          ? widget.auth.resetPassword(email, code, _password.text)
          : widget.auth.verifySignUp(email, code),
    );
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Enter your code',
    showBack: true,
    children: [
      Text(
        'We sent a code to ${widget.args.email}.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 16),
      Form(
        key: _form,
        child: Column(
          children: [
            TextFormField(
              key: const Key('code'),
              controller: _code,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Code'),
              validator: validateCode,
            ),
            if (_recovery) ...[
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('new-password'),
                controller: _password,
                obscureText: true,
                autofillHints: const [AutofillHints.newPassword],
                decoration: const InputDecoration(labelText: 'New password'),
                validator: validatePassword,
              ),
            ],
          ],
        ),
      ),
      ErrorText(error),
      FilledButton(
        onPressed: busy ? null : _submit,
        child: Text(_recovery ? 'Set new password' : 'Verify'),
      ),
    ],
  );
}
