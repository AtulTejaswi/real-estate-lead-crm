import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Honest Phase 1 shell page: shows no data and changes nothing.
class ShellPlaceholder extends StatelessWidget {
  const ShellPlaceholder({
    super.key,
    required this.title,
    required this.phase,
    required this.description,
  });

  final String title;
  final String phase;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(DesignTokens.spacing_4),
      children: [
        Text(title, style: theme.textTheme.headlineSmall),
        const SizedBox(height: DesignTokens.spacing_2),
        Text(description, style: theme.textTheme.bodyLarge),
        const SizedBox(height: DesignTokens.spacing_4),
        Container(
          padding: const EdgeInsets.all(DesignTokens.spacing_3),
          decoration: BoxDecoration(
            color: DesignTokens.color_semantic_info_bg,
            border: Border.all(color: DesignTokens.color_semantic_info_border),
            borderRadius: BorderRadius.circular(DesignTokens.radius_md),
          ),
          child: Text(
            'Phase 1 shell only. This screen is built in $phase. It shows no data and changes nothing.',
            style: const TextStyle(
              fontSize: DesignTokens.type_sm_size,
              color: DesignTokens.color_semantic_info_fg,
            ),
          ),
        ),
      ],
    );
  }
}
