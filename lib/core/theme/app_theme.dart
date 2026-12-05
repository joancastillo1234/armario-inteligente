import 'package:material_ui/material_ui.dart';

/// Sistema de diseño de TEVISTO.
///
/// Dirección artística: **editorial de moda** — minimalismo suizo con
/// fotografía protagonista, rosa moda como color de marca y oro como
/// único acento (favoritos e identificación IA).
///
/// Tipografía en tres voces:
/// - **Playfair Display**: titulares y cifras hero (voz editorial).
/// - **Outfit**: títulos de sección y etiquetas de interfaz.
/// - **Inter**: cuerpo de texto y microinformación.
abstract final class AppTheme {
  /// Color de marca: rosa moda profundo.
  static const Color semilla = Color(0xFFBE185D);

  /// Acento oro: solo para favoritos e identificación IA.
  static const Color oro = Color(0xFFB45309);

  /// Tinte de fondo rosado muy suave (papel de la aplicación).
  static const Color papel = Color(0xFFFCF7F9);

  /// Tokens no color del sistema, disponibles vía ThemeExtension.
  static const AppTokens tokens = AppTokens();

  static ThemeData _base(Brightness brillo) {
    final esquema = ColorScheme.fromSeed(
      seedColor: semilla,
      brightness: brillo,
    );

    final texto = ThemeData(brightness: brillo).textTheme;
    final oscuro = brillo == Brightness.dark;

    // Papel de fondo: en claro, un rosado casi blanco; en oscuro, un
    // carbón cálido con la misma temperatura.
    final fondo = oscuro ? const Color(0xFF171216) : papel;
    final superficie = oscuro ? const Color(0xFF221A1F) : Colors.white;
    final esquemaAjustado = esquema.copyWith(
      surface: superficie,
      surfaceContainerLowest: superficie,
      surfaceContainerLow: oscuro ? const Color(0xFF261E23) : Colors.white,
      surfaceContainer: oscuro ? const Color(0xFF2A2126) : const Color(0xFFF9EEF3),
    );

    // Voz editorial para titulares.
    TextStyle? editorial(TextStyle? estilo, {FontWeight? peso}) => estilo
        ?.copyWith(
          fontFamily: 'PlayfairDisplay',
          fontWeight: peso ?? FontWeight.w600,
          letterSpacing: -0.2,
          color: esquemaAjustado.onSurface,
        );

    // Voz de interfaz para títulos de sección y etiquetas destacadas.
    TextStyle? interfaz(TextStyle? estilo) => estilo?.copyWith(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w600,
          letterSpacing: 0.1,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquemaAjustado,
      scaffoldBackgroundColor: fondo,
      fontFamily: 'Inter',
      extensions: [tokens],
      textTheme: texto.copyWith(
        displayLarge: editorial(texto.displayLarge, peso: FontWeight.w700),
        displayMedium: editorial(texto.displayMedium, peso: FontWeight.w700),
        displaySmall: editorial(texto.displaySmall, peso: FontWeight.w700),
        headlineLarge: editorial(texto.headlineLarge, peso: FontWeight.w700),
        headlineMedium: editorial(texto.headlineMedium, peso: FontWeight.w600),
        headlineSmall: editorial(texto.headlineSmall, peso: FontWeight.w700),
        titleLarge: interfaz(texto.titleLarge)?.copyWith(
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
        ),
        titleMedium: interfaz(texto.titleMedium),
        titleSmall: interfaz(texto.titleSmall)
            ?.copyWith(color: esquemaAjustado.onSurface),
        bodyLarge: texto.bodyLarge?.copyWith(height: 1.45),
        bodyMedium: texto.bodyMedium?.copyWith(height: 1.45),
        bodySmall: texto.bodySmall?.copyWith(height: 1.35),
        labelLarge: texto.labelLarge?.copyWith(fontWeight: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: fondo,
        foregroundColor: esquemaAjustado.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        titleTextStyle: texto.titleLarge?.copyWith(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w700,
          letterSpacing: -0.2,
          color: esquemaAjustado.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radioTarjeta),
          side: BorderSide(
            color: esquemaAjustado.outline.withValues(alpha: oscuro ? 0.4 : 0.22),
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radioBoton)),
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radioBoton)),
          padding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: esquemaAjustado.outline.withValues(alpha: 0.5)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(tokens.radioCampo)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radioCampo),
          borderSide: BorderSide(
              color: esquemaAjustado.outline.withValues(alpha: 0.4)),
        ),
        filled: true,
        fillColor: oscuro
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.black.withValues(alpha: 0.025),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radioChip)),
        side: BorderSide(color: esquemaAjustado.outline.withValues(alpha: 0.45)),
        labelStyle: const TextStyle(fontSize: 12.5),
      ),
      snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating),
      dividerTheme:
          DividerThemeData(color: esquemaAjustado.outline.withValues(alpha: 0.3)),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
          TargetPlatform.windows: ZoomPageTransitionsBuilder(),
        },
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: fondo,
        indicatorColor: esquemaAjustado.primaryContainer,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: fondo,
        indicatorColor: esquemaAjustado.primaryContainer,
        selectedIconTheme: IconThemeData(color: esquemaAjustado.primary),
        selectedLabelTextStyle: TextStyle(
          fontFamily: 'Outfit',
          color: esquemaAjustado.primary,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: 'Outfit',
          color: esquemaAjustado.onSurfaceVariant,
        ),
      ),
      expansionTileTheme: ExpansionTileThemeData(
        shape: const Border(),
        collapsedShape: const Border(),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 5,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: superficie,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radioDialogo)),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: esquemaAjustado.inverseSurface,
          borderRadius: BorderRadius.circular(8),
        ),
        textStyle: TextStyle(
            color: esquemaAjustado.onInverseSurface, fontSize: 12),
      ),
    );
  }

  static ThemeData get clara => _base(Brightness.light);

  static ThemeData get oscura => _base(Brightness.dark);
}

/// Tokens del sistema de diseño de TEVISTO (no color).
///
/// Widgets solo referencian estos tokens o el ColorScheme del tema,
/// nunca valores sueltos.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    this.radioTarjeta = 16,
    this.radioTarjetaGrande = 22,
    this.radioBoton = 12,
    this.radioCampo = 12,
    this.radioChip = 9,
    this.radioDialogo = 20,
    this.radioPildora = 20,
    this.espaciadoXs = 4,
    this.espaciadoSm = 8,
    this.espaciadoMd = 16,
    this.espaciadoLg = 24,
    this.espaciadoXl = 32,
    this.anchoContenido = 720,
  });

  final double radioTarjeta;
  final double radioTarjetaGrande;
  final double radioBoton;
  final double radioCampo;
  final double radioChip;
  final double radioDialogo;
  final double radioPildora;
  final double espaciadoXs;
  final double espaciadoSm;
  final double espaciadoMd;
  final double espaciadoLg;
  final double espaciadoXl;
  final double anchoContenido;

  @override
  AppTokens copyWith({
    double? radioTarjeta,
    double? radioTarjetaGrande,
    double? radioBoton,
    double? radioCampo,
    double? radioChip,
    double? radioDialogo,
    double? radioPildora,
    double? espaciadoXs,
    double? espaciadoSm,
    double? espaciadoMd,
    double? espaciadoLg,
    double? espaciadoXl,
    double? anchoContenido,
  }) =>
      AppTokens(
        radioTarjeta: radioTarjeta ?? this.radioTarjeta,
        radioTarjetaGrande: radioTarjetaGrande ?? this.radioTarjetaGrande,
        radioBoton: radioBoton ?? this.radioBoton,
        radioCampo: radioCampo ?? this.radioCampo,
        radioChip: radioChip ?? this.radioChip,
        radioDialogo: radioDialogo ?? this.radioDialogo,
        radioPildora: radioPildora ?? this.radioPildora,
        espaciadoXs: espaciadoXs ?? this.espaciadoXs,
        espaciadoSm: espaciadoSm ?? this.espaciadoSm,
        espaciadoMd: espaciadoMd ?? this.espaciadoMd,
        espaciadoLg: espaciadoLg ?? this.espaciadoLg,
        espaciadoXl: espaciadoXl ?? this.espaciadoXl,
        anchoContenido: anchoContenido ?? this.anchoContenido,
      );

  @override
  AppTokens lerp(AppTokens? other, double t) {
    if (other is! AppTokens) return this;
    double l(double a, double b) => a + (b - a) * t;
    return AppTokens(
      radioTarjeta: l(radioTarjeta, other.radioTarjeta),
      radioTarjetaGrande: l(radioTarjetaGrande, other.radioTarjetaGrande),
      radioBoton: l(radioBoton, other.radioBoton),
      radioCampo: l(radioCampo, other.radioCampo),
      radioChip: l(radioChip, other.radioChip),
      radioDialogo: l(radioDialogo, other.radioDialogo),
      radioPildora: l(radioPildora, other.radioPildora),
      espaciadoXs: l(espaciadoXs, other.espaciadoXs),
      espaciadoSm: l(espaciadoSm, other.espaciadoSm),
      espaciadoMd: l(espaciadoMd, other.espaciadoMd),
      espaciadoLg: l(espaciadoLg, other.espaciadoLg),
      espaciadoXl: l(espaciadoXl, other.espaciadoXl),
      anchoContenido: l(anchoContenido, other.anchoContenido),
    );
  }
}

/// Acceso cómodo a los tokens del sistema desde cualquier widget.
extension AppTokensContext on BuildContext {
  AppTokens get tokens => Theme.of(this).extension<AppTokens>() ?? AppTheme.tokens;
}
