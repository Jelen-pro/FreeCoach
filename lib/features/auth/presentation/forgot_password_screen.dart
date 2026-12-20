import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/auth_repository.dart';
import '../domain/validators.dart';
import 'auth_widgets.dart';
import 'code_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, required this.auth});
  final AuthRepository auth;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen>
    with SubmitState<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final email = _email.text.trim();
    await run(() async {
      await widget.auth.sendRecovery(email);
      if (mounted) {
        context.pushReplacement(
          '/verify',
          extra: CodeArgs(email, CodeMode.recovery),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
    title: 'Reset your password',
    showBack: true,
    children: [
      Form(
        key: _form,
        child: TextFormField(
          key: const Key('email'),
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: const InputDecoration(labelText: 'Email'),
          validator: validateEmail,
        ),
      ),
      ErrorText(error),
      FilledButton(
        onPressed: busy ? null : _submit,
        child: const Text('Send code'),
      ),
    ],
  );
}
