import 'package:crm_mobile/core/theme/tokens.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 theme built only from the generated design tokens (design/tokens.json).
/// One light theme; dark mode is out of scope for v1 (plan 4.9).
ThemeData buildAppTheme() {
  const colorScheme = ColorScheme.light(
    primary: DesignTokens.color_primary_500,
    onPrimary: DesignTokens.color_button_primary_fg,
    primaryContainer: DesignTokens.color_primary_50,
    onPrimaryContainer: DesignTokens.color_primary_800,
    secondary: DesignTokens.color_accent_500,
    onSecondary: DesignTokens.color_text_inverse,
    secondaryContainer: DesignTokens.color_accent_50,
    onSecondaryContainer: DesignTokens.color_accent_800,
    surface: DesignTokens.color_surface_card,
    onSurface: DesignTokens.color_text_primary,
    error: DesignTokens.color_semantic_danger_fg,
    onError: DesignTokens.color_text_inverse,
    outline: DesignTokens.color_surface_border_strong,
    outlineVariant: DesignTokens.color_surface_border,
  );

  final base = ThemeData(
    useMaterial3: true,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DesignTokens.color_surface_page,
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );

  final controlShape = RoundedRectangleBorder(
    borderRadius: BorderRadius.circular(DesignTokens.radius_md),
  );

  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineSmall: _textStyle(
        size: 28,
        lineHeight: 34,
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
      labelLarge: _textStyle(
        size: DesignTokens.type_sm_size,
        lineHeight: DesignTokens.type_sm_lineHeight,
        weight: DesignTokens.typography_weights_semibold,
        color: DesignTokens.color_button_primary_fg,
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: DesignTokens.color_primary_800,
      foregroundColor: DesignTokens.color_text_inverse,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.1,
        color: DesignTokens.color_text_inverse,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: DesignTokens.color_surface_card,
      indicatorColor: DesignTokens.color_primary_50,
      surfaceTintColor: Colors.transparent,
      height: DesignTokens.size_bottom_nav_height,
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      iconTheme: WidgetStateProperty.resolveWith(
        (states) => IconThemeData(
          color: states.contains(WidgetState.selected)
              ? DesignTokens.color_primary_700
              : DesignTokens.color_text_tertiary,
        ),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => TextStyle(
          fontSize: 11,
          fontWeight: states.contains(WidgetState.selected)
              ? FontWeight.w700
              : FontWeight.w500,
          color: states.contains(WidgetState.selected)
              ? DesignTokens.color_primary_700
              : DesignTokens.color_text_tertiary,
        ),
      ),
    ),
    dividerTheme: const DividerThemeData(
      color: DesignTokens.color_surface_border,
      thickness: 1,
      space: 1,
    ),
    cardTheme: CardThemeData(
      color: DesignTokens.color_surface_card,
      elevation: 0,
      margin: EdgeInsets.zero,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: DesignTokens.color_surface_border),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: DesignTokens.color_surface_card,
      selectedColor: DesignTokens.color_primary_50,
      disabledColor: DesignTokens.color_surface_sunken,
      side: const BorderSide(color: DesignTokens.color_surface_border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      labelStyle: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: DesignTokens.color_text_secondary,
      ),
      secondaryLabelStyle: const TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w700,
        color: DesignTokens.color_primary_700,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      showCheckmark: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DesignTokens.color_surface_card,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DesignTokens.spacing_4,
        vertical: DesignTokens.spacing_3,
      ),
      labelStyle: const TextStyle(
        fontSize: DesignTokens.type_sm_size,
        fontWeight: FontWeight.w500,
        color: DesignTokens.color_text_secondary,
      ),
      floatingLabelStyle: const TextStyle(
        fontSize: DesignTokens.type_sm_size,
        fontWeight: FontWeight.w600,
        color: DesignTokens.color_primary_700,
      ),
      hintStyle: const TextStyle(color: DesignTokens.color_text_tertiary),
      prefixIconColor: DesignTokens.color_text_tertiary,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(
          color: DesignTokens.color_surface_border_strong,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(
          color: DesignTokens.color_surface_border_strong,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(
          color: DesignTokens.color_primary_500,
          width: 1.6,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(color: DesignTokens.color_surface_border),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
        borderSide: const BorderSide(
          color: DesignTokens.color_semantic_danger_fg,
        ),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: DesignTokens.color_button_primary_bg,
        foregroundColor: DesignTokens.color_button_primary_fg,
        disabledBackgroundColor: DesignTokens.color_button_disabled_bg,
        disabledForegroundColor: DesignTokens.color_button_disabled_fg,
        elevation: 0,
        minimumSize: const Size(64, DesignTokens.size_touch_target_min),
        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing_5),
        shape: controlShape,
        textStyle: const TextStyle(
          fontSize: DesignTokens.type_sm_size,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DesignTokens.color_button_primary_bg,
        foregroundColor: DesignTokens.color_button_primary_fg,
        disabledBackgroundColor: DesignTokens.color_button_disabled_bg,
        disabledForegroundColor: DesignTokens.color_button_disabled_fg,
        elevation: 0,
        shadowColor: Colors.transparent,
        minimumSize: const Size(64, DesignTokens.size_touch_target_min),
        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing_5),
        shape: controlShape,
        textStyle: const TextStyle(
          fontSize: DesignTokens.type_sm_size,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        backgroundColor: DesignTokens.color_button_secondary_bg,
        foregroundColor: DesignTokens.color_button_secondary_fg,
        disabledForegroundColor: DesignTokens.color_button_disabled_fg,
        side: const BorderSide(
          color: DesignTokens.color_button_secondary_border,
        ),
        minimumSize: const Size(64, DesignTokens.size_control_height_md),
        padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spacing_4),
        shape: controlShape,
        textStyle: const TextStyle(
          fontSize: DesignTokens.type_sm_size,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DesignTokens.color_text_link,
        shape: controlShape,
        textStyle: const TextStyle(
          fontSize: DesignTokens.type_sm_size,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      iconColor: DesignTokens.color_text_secondary,
      titleTextStyle: TextStyle(
        fontSize: DesignTokens.type_sm_size,
        fontWeight: FontWeight.w600,
        color: DesignTokens.color_text_primary,
      ),
      subtitleTextStyle: TextStyle(
        fontSize: 13,
        color: DesignTokens.color_text_secondary,
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DesignTokens.color_primary_900,
      contentTextStyle: const TextStyle(
        color: DesignTokens.color_text_inverse,
        fontSize: DesignTokens.type_sm_size,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DesignTokens.radius_md),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: DesignTokens.color_surface_card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: DesignTokens.color_surface_card,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: DesignTokens.color_primary_500,
    ),
    textSelectionTheme: const TextSelectionThemeData(
      cursorColor: DesignTokens.color_primary_500,
      selectionColor: DesignTokens.color_primary_200,
      selectionHandleColor: DesignTokens.color_primary_500,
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
