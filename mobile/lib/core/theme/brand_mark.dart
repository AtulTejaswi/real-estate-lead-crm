import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Amber house tile that matches the web brand mark.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 34});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: DesignTokens.color_accent_300,
        borderRadius: BorderRadius.circular(size * 0.28),
        boxShadow: [
          BoxShadow(
            color: DesignTokens.color_primary_900.withValues(alpha: 0.28),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(
        Icons.home_rounded,
        size: size * 0.62,
        color: DesignTokens.color_primary_800,
      ),
    );
  }
}
