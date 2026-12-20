import 'package:material_ui/material_ui.dart';

import '../../auth/domain/auth_repository.dart';
import '../domain/profile_repository.dart';

/// Shown between sign-in and the app while the profile loads.
class ProfileLoadingScreen extends StatelessWidget {
  const ProfileLoadingScreen({
    super.key,
    required this.auth,
    required this.profiles,
  });
  final AuthRepository auth;
  final ProfileRepository profiles;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: ListenableBuilder(
        listenable: profiles,
        builder: (context, _) {
          if (profiles.status != ProfileStatus.failed) {
            return const CircularProgressIndicator();
          }
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(profiles.error ?? 'Something went wrong.'),
              const SizedBox(height: 16),
              FilledButton(onPressed: profiles.load, child: const Text('Retry')),
              TextButton(onPressed: auth.signOut, child: const Text('Sign out')),
            ],
          );
        },
      ),
    ),
  );
}
