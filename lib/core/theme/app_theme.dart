import 'package:material_ui/material_ui.dart';

/// Tema visual de la aplicación (Material 3).
///
/// Identidad: moda y organización personal. Superficies limpias, radios
/// suaves, sin sombras pesadas y tipografía con más carácter en títulos.
abstract final class AppTheme {
  /// Color semilla: azul índigo elegante y neutro.
  static const Color semilla = Color(0xFF3D5AFE);

  /// Acento cálido de moda para detalles concretos (badges IA, destacados).
  static const Color acentoModa = Color(0xFFC9A227);

  static ThemeData _base(Brightness brillo) {
    final esquema = ColorScheme.fromSeed(seedColor: semilla, brightness: brillo);
    final texto = ThemeData(brightness: brillo).textTheme;

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquema,
      // Tipografía: títulos con más presencia, cuerpo cómodo de leer.
      textTheme: texto.copyWith(
        titleLarge: texto.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.3,
        ),
        titleMedium: texto.titleMedium?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleSmall: texto.titleSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: esquema.onSurface,
        ),
        labelLarge: texto.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: esquema.surface,
        foregroundColor: esquema.onSurface,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: texto.titleLarge?.copyWith(
          fontWeight: FontWeight.w700,
          color: esquema.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: esquema.surfaceContainerLow,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
        filled: true,
        fillColor: esquema.surfaceContainerHighest.withValues(alpha: 0.4),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: esquema.outline.withValues(alpha: 0.5)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      // Transiciones suaves entre pantallas en todas las plataformas.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        indicatorColor: esquema.primaryContainer,
      ),
      navigationRailTheme: NavigationRailThemeData(
        indicatorColor: esquema.primaryContainer,
        selectedIconTheme: IconThemeData(color: esquema.primary),
        selectedLabelTextStyle: TextStyle(
          color: esquema.primary,
          fontWeight: FontWeight.w700,
        ),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 6,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 10),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      ),
    );
  }

  static ThemeData get clara => _base(Brightness.light);

  static ThemeData get oscura => _base(Brightness.dark);
}
