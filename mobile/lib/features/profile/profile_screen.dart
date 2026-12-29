import 'package:crm_mobile/features/auth/sign_out.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          leading: const Icon(Icons.devices_outlined),
          title: const Text('Devices and sessions'),
          subtitle: const Text('See active sessions and sign out other devices.'),
          onTap: () => context.push('/sessions'),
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
        const Divider(),
        ListTile(
          leading: const Icon(Icons.logout),
          title: const Text('Sign out'),
          subtitle: const Text('Removes your sign-in tokens from this device.'),
          onTap: () async {
            await signOut(ref);
            if (context.mounted) context.go('/sign-in');
          },
        ),
      ],
    );
  }
}
