import 'package:crm_mobile/features/shell/shell_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class PropertiesScreen extends StatelessWidget {
  const PropertiesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShellPlaceholder(
      title: 'Properties',
      phase: 'Phase 6',
      description: 'Properties and their linked leads will appear here.',
    );
  }
}
