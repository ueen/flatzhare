import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../settings/device_prefs.dart';

/// Material 3 with a bit more depth and shape than the defaults: soft
/// shadows on buttons and cards, generous corner radii, filled inputs and
/// bolder titles (inspired by the Voice audiobook player).
abstract final class AppTheme {
  static ThemeData light([Color seed = AppPalette.defaultSeed]) =>
      _build(Brightness.light, seed);
  static ThemeData dark([Color seed = AppPalette.defaultSeed]) =>
      _build(Brightness.dark, seed);

  static ThemeData _build(Brightness brightness, Color seed) {
    final scheme = ColorScheme.fromSeed(
      seedColor: seed,
      brightness: brightness,
    );
    final dark = brightness == Brightness.dark;
    // Shadows tinted with the primary colour read as depth, not as dirt.
    final shadow = dark
        ? Colors.black.withValues(alpha: 0.6)
        : scheme.primary.withValues(alpha: 0.28);

    RoundedRectangleBorder rounded(double r) =>
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(r));

    /// Raised a little at rest, more on hover and press.
    WidgetStateProperty<double> lift(double rest) =>
        WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) return 0;
          if (states.contains(WidgetState.pressed)) return rest + 1;
          if (states.contains(WidgetState.hovered)) return rest + 2;
          return rest;
        });

    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      brightness: brightness,
      // The web uses the bundled Roboto instead of fetching it from Google;
      // the phones keep their system font.
      fontFamily: kIsWeb ? 'Roboto' : null,
    );
    // ThemeData only adds font sizes later (Theme.of localizes them), so
    // merge the geometry in here, or styles copied into component themes
    // (app bar title, nav labels) would fall back to 14 px.
    final sized = Typography.material2021().englishLike.merge(base.textTheme);
    final text = sized.copyWith(
      headlineSmall: sized.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
      titleLarge: sized.titleLarge?.copyWith(fontWeight: FontWeight.w700),
      titleMedium: sized.titleMedium?.copyWith(fontWeight: FontWeight.w600),
      titleSmall: sized.titleSmall?.copyWith(
        fontWeight: FontWeight.w700,
        letterSpacing: 0.2,
      ),
      labelLarge: sized.labelLarge?.copyWith(fontWeight: FontWeight.w600),
    );

    return base.copyWith(
      visualDensity: VisualDensity.standard,
      textTheme: text,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: scheme.surface,
        scrolledUnderElevation: 3,
        shadowColor: shadow,
        titleTextStyle: text.titleLarge?.copyWith(color: scheme.onSurface),
      ),
      cardTheme: CardThemeData(
        elevation: 1.5,
        shadowColor: shadow,
        color: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        shape: rounded(22),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainerHighest.withValues(alpha: 0.6),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: scheme.error, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(52)),
          shape: WidgetStatePropertyAll(rounded(18)),
          elevation: lift(2),
          shadowColor: WidgetStatePropertyAll(shadow),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 24),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(52),
          shape: rounded(18),
          side: BorderSide(color: scheme.outlineVariant, width: 1.5),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: rounded(14),
          textStyle: text.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(shape: rounded(14)),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 4,
        focusElevation: 5,
        hoverElevation: 6,
        highlightElevation: 3,
        backgroundColor: scheme.primaryContainer,
        foregroundColor: scheme.onPrimaryContainer,
        shape: rounded(22),
        extendedTextStyle: text.labelLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 72,
        elevation: 3,
        shadowColor: shadow,
        backgroundColor: scheme.surfaceContainer,
        indicatorColor: scheme.primaryContainer,
        indicatorShape: rounded(16),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelMedium?.copyWith(
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w500,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(rounded(14)),
          textStyle: WidgetStatePropertyAll(text.labelLarge),
        ),
      ),
      chipTheme: ChipThemeData(shape: rounded(12)),
      dialogTheme: DialogThemeData(shape: rounded(28), elevation: 6),
      bottomSheetTheme: BottomSheetThemeData(
        elevation: 6,
        showDragHandle: true,
        backgroundColor: scheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        shape: rounded(16),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant.withValues(alpha: 0.6),
        space: 1,
      ),
      switchTheme: SwitchThemeData(
        thumbIcon: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? const Icon(Icons.check)
              : null,
        ),
      ),
    );
  }
}
