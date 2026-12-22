import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 theme built only from the generated design tokens (design/tokens.json).
/// One light theme; dark mode is out of scope for v1 (plan 4.9).
ThemeData buildAppTheme() {
  const colorScheme = ColorScheme.light(
    primary: DesignTokens.color_primary_500,
    onPrimary: DesignTokens.color_button_primary_fg,
    secondary: DesignTokens.color_accent_500,
    onSecondary: Colors.white,
    surface: DesignTokens.color_surface_card,
    onSurface: DesignTokens.color_text_primary,
    error: DesignTokens.color_semantic_danger_fg,
    onError: Colors.white,
    outline: DesignTokens.color_surface_border_strong,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DesignTokens.color_surface_page,
    visualDensity: VisualDensity.standard,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    splashFactory: InkSparkle.splashFactory,
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineSmall: const TextStyle(
        fontSize: DesignTokens.type_xl_size,
        height: DesignTokens.type_xl_lineHeight / DesignTokens.type_xl_size,
        fontWeight: FontWeight.w600,
        color: DesignTokens.color_text_primary,
      ),
      titleLarge: const TextStyle(
        fontSize: DesignTokens.type_lg_size,
        height: DesignTokens.type_lg_lineHeight / DesignTokens.type_lg_size,
        fontWeight: FontWeight.w600,
        color: DesignTokens.color_text_primary,
      ),
      titleMedium: const TextStyle(
        fontSize: DesignTokens.type_md_size,
        height: DesignTokens.type_md_lineHeight / DesignTokens.type_md_size,
        fontWeight: FontWeight.w600,
        color: DesignTokens.color_text_primary,
      ),
      bodyLarge: const TextStyle(
        fontSize: DesignTokens.type_md_size,
        height: DesignTokens.type_md_lineHeight / DesignTokens.type_md_size,
        color: DesignTokens.color_text_primary,
      ),
      bodyMedium: const TextStyle(
        fontSize: DesignTokens.type_sm_size,
        height: DesignTokens.type_sm_lineHeight / DesignTokens.type_sm_size,
        color: DesignTokens.color_text_secondary,
      ),
      bodySmall: const TextStyle(
        fontSize: DesignTokens.type_xs_size,
        height: DesignTokens.type_xs_lineHeight / DesignTokens.type_xs_size,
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
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing_3,
        vertical: DesignTokens.spacing_3,
      ),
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
