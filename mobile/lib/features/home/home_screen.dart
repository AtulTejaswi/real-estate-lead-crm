import 'package:crm_mobile/features/shell/shell_placeholder.dart';
import 'package:material_ui/material_ui.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const ShellPlaceholder(
      title: 'Home',
      phase: 'Phase 5',
      description:
          "Overdue and today's follow-ups, visits and counts will appear here.",
    );
  }
}
