import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 theme built only from the generated design tokens (design/tokens.json).
/// One light theme; dark mode is out of scope for v1 (plan 4.9).
ThemeData buildAppTheme() {
  const colorScheme = ColorScheme.light(
    primary: DesignTokens.color_primary_500,
    onPrimary: DesignTokens.color_button_primary_fg,
    secondary: DesignTokens.color_accent_500,
    onSecondary: DesignTokens.color_text_inverse,
    surface: DesignTokens.color_surface_card,
    onSurface: DesignTokens.color_text_primary,
    error: DesignTokens.color_semantic_danger_fg,
    onError: DesignTokens.color_text_inverse,
    outline: DesignTokens.color_surface_border_strong,
  );

  final base = ThemeData(
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DesignTokens.color_surface_page,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineSmall: _textStyle(
        size: DesignTokens.type_xl_size,
        lineHeight: DesignTokens.type_xl_lineHeight,
        weight: DesignTokens.type_xl_weight,
        color: DesignTokens.color_text_primary,
      ),
      titleLarge: _textStyle(
        size: DesignTokens.type_lg_size,
        lineHeight: DesignTokens.type_lg_lineHeight,
        weight: DesignTokens.type_lg_weight,
        color: DesignTokens.color_text_primary,
      ),
      titleMedium: _textStyle(
        size: DesignTokens.type_md_size,
        lineHeight: DesignTokens.type_md_lineHeight,
        weight: DesignTokens.typography_weights_semibold,
        color: DesignTokens.color_text_primary,
      ),
      bodyLarge: _textStyle(
        size: DesignTokens.type_md_size,
        lineHeight: DesignTokens.type_md_lineHeight,
        weight: DesignTokens.type_md_weight,
        color: DesignTokens.color_text_primary,
      ),
      bodyMedium: _textStyle(
        size: DesignTokens.type_sm_size,
        lineHeight: DesignTokens.type_sm_lineHeight,
        weight: DesignTokens.type_sm_weight,
        color: DesignTokens.color_text_secondary,
      ),
      bodySmall: _textStyle(
        size: DesignTokens.type_xs_size,
        lineHeight: DesignTokens.type_xs_lineHeight,
        weight: DesignTokens.type_xs_weight,
        color: DesignTokens.color_text_secondary,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: DesignTokens.color_surface_card,
      foregroundColor: DesignTokens.color_text_primary,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: DesignTokens.color_surface_card,
      indicatorColor: DesignTokens.color_primary_50,
      surfaceTintColor: Colors.transparent,
      height: DesignTokens.size_bottom_nav_height,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
    ),
    dividerTheme: const DividerThemeData(
      color: DesignTokens.color_surface_border,
      thickness: 1,
      space: 1,
    ),
    inputDecorationTheme: InputDecorationTheme(
      contentPadding: const EdgeInsets.all(DesignTokens.spacing_3),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(
          color: DesignTokens.color_surface_border_strong,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(color: DesignTokens.color_surface_border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, DesignTokens.size_touch_target_min),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        ),
      ),
    ),
    focusColor: DesignTokens.color_focus_ring.withValues(alpha: 0.24),
  );
}

TextStyle _textStyle({
  required double size,
  required double lineHeight,
  required FontWeight weight,
  required Color color,
}) {
  return TextStyle(
    fontSize: size,
    height: lineHeight / size,
    fontWeight: weight,
    color: color,
  );
}
