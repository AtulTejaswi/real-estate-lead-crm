import 'package:crm_mobile/features/shell/shell_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class FollowUpsScreen extends StatelessWidget {
  const FollowUpsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShellPlaceholder(
      title: 'Follow-ups',
      phase: 'Phase 5',
      description: 'Overdue, today and upcoming follow-ups will appear here.',
    );
  }
}
