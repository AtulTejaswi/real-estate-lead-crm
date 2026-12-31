import 'package:crm_mobile/features/auth/sign_out.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Widget _sectionLabel(BuildContext context, String text) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
        _sectionLabel(context, 'Account security'),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: const Icon(Icons.lock_outline),
          title: const Text('Change password'),
          subtitle: const Text(
            'Update your password and sign out other devices.',
          ),
          onTap: () => context.push('/change-password'),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: const Icon(Icons.verified_user_outlined),
          title: const Text('Two-factor authentication'),
          subtitle: const Text(
            'Protect your account with an authenticator app.',
          ),
          onTap: () => context.push('/mfa-enrol'),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: const Icon(Icons.devices_outlined),
          title: const Text('Devices and sessions'),
          subtitle: const Text(
            'See active sessions and sign out other devices.',
          ),
          onTap: () => context.push('/sessions'),
        ),
        _sectionLabel(context, 'Support'),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: const Icon(Icons.help_outline),
          title: const Text('Forgot password'),
          onTap: () => context.push('/forgot-password'),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
          leading: const Icon(Icons.menu_book_outlined),
          title: const Text('Help & getting started'),
          onTap: () => context.push('/help'),
        ),
        const SizedBox(height: 8),
        const Divider(),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 8),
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
