import 'package:material_ui/material_ui.dart';

abstract final class StockFlowColors {
  static const primary = Color(0xFF1D4ED8);
  static const onPrimary = Color(0xFFFFFFFF);
  static const primaryContainer = Color(0xFFDBEAFE);
  static const onPrimaryContainer = Color(0xFF1E3A8A);
  static const secondary = Color(0xFF475569);
  static const onSecondary = Color(0xFFFFFFFF);
  static const secondaryContainer = Color(0xFFE2E8F0);
  static const onSecondaryContainer = Color(0xFF1E293B);
  static const error = Color(0xFFB91C1C);
  static const onError = Color(0xFFFFFFFF);
  static const errorContainer = Color(0xFFFEE2E2);
  static const onErrorContainer = Color(0xFF7F1D1D);
  static const surface = Color(0xFFF8FAFC);
  static const onSurface = Color(0xFF0F172A);
  static const onSurfaceVariant = Color(0xFF475569);
  static const outline = Color(0xFF64748B);
  static const outlineVariant = Color(0xFFE2E8F0);
  static const surfaceContainerLowest = Color(0xFFFFFFFF);
  static const surfaceContainerLow = Color(0xFFF1F5F9);
  static const surfaceContainer = Color(0xFFE2E8F0);
  static const inverseSurface = Color(0xFF0F172A);
  static const inverseOnSurface = Color(0xFFF8FAFC);
  static const success = Color(0xFF15803D);
  static const onSuccess = Color(0xFFFFFFFF);
  static const successContainer = Color(0xFFDCFCE7);
  static const onSuccessContainer = Color(0xFF14532D);
}

abstract final class AppTheme {
  static final light = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: const ColorScheme.light(
      primary: StockFlowColors.primary,
      onPrimary: StockFlowColors.onPrimary,
      primaryContainer: StockFlowColors.primaryContainer,
      onPrimaryContainer: StockFlowColors.onPrimaryContainer,
      secondary: StockFlowColors.secondary,
      onSecondary: StockFlowColors.onSecondary,
      secondaryContainer: StockFlowColors.secondaryContainer,
      onSecondaryContainer: StockFlowColors.onSecondaryContainer,
      error: StockFlowColors.error,
      onError: StockFlowColors.onError,
      errorContainer: StockFlowColors.errorContainer,
      onErrorContainer: StockFlowColors.onErrorContainer,
      surface: StockFlowColors.surface,
      onSurface: StockFlowColors.onSurface,
      onSurfaceVariant: StockFlowColors.onSurfaceVariant,
      outline: StockFlowColors.outline,
      outlineVariant: StockFlowColors.outlineVariant,
      inverseSurface: StockFlowColors.inverseSurface,
      onInverseSurface: StockFlowColors.inverseOnSurface,
    ),
    fontFamily: 'Instrument Sans',
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: StockFlowColors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: StockFlowColors.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: StockFlowColors.error),
      ),
      filled: true,
      fillColor: StockFlowColors.surfaceContainerLowest,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        textStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.1,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: StockFlowColors.primary,
        textStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
      ),
    ),
  );

  static final dark = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: StockFlowColors.primary,
      brightness: Brightness.dark,
    ),
    fontFamily: 'Instrument Sans',
    inputDecorationTheme: InputDecorationTheme(
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      filled: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );
}
