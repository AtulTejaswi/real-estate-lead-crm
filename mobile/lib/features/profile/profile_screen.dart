import 'package:crm_mobile/features/shell/shell_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShellPlaceholder(
      title: 'Profile',
      phase: 'Phase 9',
      description: 'Devices, password, notifications, help, privacy notice and sign out will appear here.',
    );
  }
}
