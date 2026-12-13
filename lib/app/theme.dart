import 'package:material_ui/material_ui.dart';
import 'package:ocr_scanner/app/app_icons.dart';
import 'package:ocr_scanner/app/app_palette.dart';
import 'package:ocr_scanner/app/design_tokens.dart';
import 'package:ocr_scanner/core/config/app_config.dart';

abstract final class AppTheme {
  static const fontFamily = 'Inter';
  static const fontFamilyFallback = ['NotoSansBengali'];

  static ThemeData light([ColorScheme? dynamicScheme]) =>
      _build(dynamicScheme ?? brandScheme(Brightness.light), AppPalette.light);

  static ThemeData dark([ColorScheme? dynamicScheme]) =>
      _build(dynamicScheme ?? brandScheme(Brightness.dark), AppPalette.dark);

  // Tonal spot gives calm containers and surfaces; light mode pins primary to the exact brand
  // blue (5.3:1 on white). Fidelity keeps the amber accent vivid.
  static ColorScheme brandScheme(Brightness brightness) {
    final base = ColorScheme.fromSeed(seedColor: AppConfig.brandColor, brightness: brightness);
    final accent = ColorScheme.fromSeed(
      seedColor: AppConfig.accentColor,
      brightness: brightness,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    );
    return base.copyWith(
      primary: brightness == Brightness.light ? AppConfig.brandColor : null,
      onPrimary: brightness == Brightness.light ? Colors.white : null,
      tertiary: accent.primary,
      onTertiary: accent.onPrimary,
      tertiaryContainer: accent.primaryContainer,
      onTertiaryContainer: accent.onPrimaryContainer,
    );
  }

  static ThemeData _build(ColorScheme scheme, AppPalette palette) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: fontFamily,
      fontFamilyFallback: fontFamilyFallback,
      textTheme: _textTheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
    final text = base.textTheme;
    const controlShape = RoundedRectangleBorder(borderRadius: Radii.control);
    const buttonSize = Size(64, 48);
    final buttonText = text.labelLarge?.copyWith(fontWeight: FontWeight.w600);

    return base.copyWith(
      extensions: [palette],
      actionIconTheme: ActionIconThemeData(
        backButtonIconBuilder: (_) => const Icon(AppIcons.back),
        closeButtonIconBuilder: (_) => const Icon(AppIcons.close),
      ),
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: Radii.card,
          side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: buttonSize,
          shape: controlShape,
          textStyle: buttonText,
          side: BorderSide(color: scheme.outlineVariant),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(shape: controlShape, textStyle: buttonText),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        elevation: 2,
        focusElevation: 2,
        hoverElevation: 3,
        highlightElevation: 2,
        shape: const RoundedRectangleBorder(borderRadius: Radii.card),
        extendedTextStyle: buttonText,
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainerHigh,
        contentPadding: const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: Insets.md),
        border: const OutlineInputBorder(borderRadius: Radii.control, borderSide: BorderSide.none),
        enabledBorder: const OutlineInputBorder(
          borderRadius: Radii.control,
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: Radii.control,
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        hintStyle: text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
      ),
      chipTheme: ChipThemeData(
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(Radii.sm)),
        ),
        side: BorderSide(color: scheme.outlineVariant),
        labelStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: SegmentedButton.styleFrom(textStyle: buttonText),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: Radii.control),
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(color: scheme.onInverseSurface),
        actionTextColor: scheme.inversePrimary,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        showDragHandle: true,
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(Radii.sheet)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(Radii.xl)),
        ),
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: Insets.lg),
        iconColor: scheme.onSurfaceVariant,
        titleTextStyle: text.bodyLarge?.copyWith(
          color: scheme.onSurface,
          fontWeight: FontWeight.w500,
        ),
        subtitleTextStyle: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        thickness: 1,
        space: 1,
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        linearTrackColor: scheme.surfaceContainerHighest,
        linearMinHeight: 6,
        borderRadius: const BorderRadius.all(Radius.circular(3)),
      ),
      searchBarTheme: SearchBarThemeData(
        elevation: const WidgetStatePropertyAll(0),
        backgroundColor: WidgetStatePropertyAll(scheme.surfaceContainerHigh),
        shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: Radii.card)),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: Insets.lg)),
        textStyle: WidgetStatePropertyAll(text.bodyLarge),
        hintStyle: WidgetStatePropertyAll(text.bodyLarge?.copyWith(color: scheme.onSurfaceVariant)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: const BorderRadius.all(Radius.circular(Radii.sm)),
        ),
        textStyle: text.bodySmall?.copyWith(color: scheme.onInverseSurface),
      ),
    );
  }

  // Weights and tracking only: sizes and colours come from Material's 2021 type scale.
  static const _textTheme = TextTheme(
    displayLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -1),
    displayMedium: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.75),
    displaySmall: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
    headlineLarge: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
    headlineMedium: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.4),
    headlineSmall: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.3),
    titleLarge: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.2),
    titleMedium: TextStyle(fontWeight: FontWeight.w600, letterSpacing: -0.1),
    titleSmall: TextStyle(fontWeight: FontWeight.w600),
    labelLarge: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0),
    labelMedium: TextStyle(fontWeight: FontWeight.w500, letterSpacing: 0.2),
    bodyLarge: TextStyle(letterSpacing: 0),
    bodyMedium: TextStyle(letterSpacing: 0),
  );
}
