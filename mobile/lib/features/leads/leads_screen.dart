import 'package:crm_mobile/features/shell/shell_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class LeadsScreen extends StatelessWidget {
  const LeadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShellPlaceholder(
      title: 'Leads',
      phase: 'Phase 3',
      description: 'Search, filters and saved views will appear here.',
    );
  }
}
