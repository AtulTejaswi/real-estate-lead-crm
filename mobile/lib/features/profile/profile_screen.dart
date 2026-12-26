import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        ListTile(
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change password'),
          onTap: () => context.push('/change-password'),
        ),
        ListTile(
          leading: const Icon(Icons.verified_user_outlined),
          title: const Text('Two-factor authentication'),
          onTap: () => context.push('/mfa-enrol'),
        ),
        ListTile(
          leading: const Icon(Icons.help_outline),
          title: const Text('Forgot password'),
          onTap: () => context.push('/forgot-password'),
        ),
        ListTile(
          leading: const Icon(Icons.menu_book_outlined),
          title: const Text('Help & getting started'),
          onTap: () => context.push('/help'),
        ),
      ],
    );
  }
}
