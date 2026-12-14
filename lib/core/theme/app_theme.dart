import 'package:material_ui/material_ui.dart';

/// Sistema de diseño de TEVISTO.
///
/// Dirección artística: **dark luxury editorial fashion tech** — negro
/// profundo `#111215`, superficies pizarra `#1E2026`, borde sutil `#282B33`,
/// acento melocotón/arena `#DFB28D` (botones, pestañas activas, badges),
/// éxito aguamarina `#00D2B4` (progreso y confirmaciones), texto blanco y
/// gris frío `#8E95A2`. Tarjetas con radio 16-20 px, botones y chips en
/// cápsula, iconografía de trazo fino y fotografías de catálogo protagonistas.
///
/// Voz tipográfica:
/// - **Outfit**: titulares, cifras y etiquetas destacadas (marca).
/// - **Inter**: cuerpo de texto y microinformación.
abstract final class AppTheme {
  /// Fondo principal (negro profundo con temperatura).
  static const Color fondo = Color(0xFF111215);

  /// Superficie de tarjetas y contenedores.
  static const Color superficie = Color(0xFF1E2026);

  /// Tarjeta alternativa / campos (slate ligeramente más claro).
  static const Color superficieAlt = Color(0xFF1C1E23);

  /// Borde sutil de tarjetas e inputs (1 px, blanco al 4 %).
  static const Color borde = Color(0xFF282B33);

  /// Chip o píldora inactiva.
  static const Color chipInactivo = Color(0xFF24272F);

  /// Acento primario: melocotón/arena (CTA, tabs activas, badges).
  static const Color melocoton = Color(0xFFDFB28D);

  /// Versión viva del acento para brillos y gradientes.
  static const Color melocotonVivo = Color(0xFFE5AC82);

  /// Éxito y progreso: aguamarina.
  static const Color exito = Color(0xFF00D2B4);

  /// Texto secundario (subtítulos, descripciones).
  static const Color textoSecundario = Color(0xFF8E95A2);

  /// Alias retrocompatibles hacia el nuevo sistema de color.
  static const Color champagne = melocoton;
  static const Color champagneOscuro = Color(0xFF9A6538);
  static const Color laton = Color(0xFFB27A3E);

  /// Tokens no color del sistema, disponibles vía ThemeExtension.
  static const AppTokens tokens = AppTokens();

  static ThemeData _base(Brightness brillo) {
    final oscuro = brillo == Brightness.dark;

    final semilla = oscuro ? melocoton : melocotonVivo;
    final esquema = ColorScheme.fromSeed(
      seedColor: semilla,
      brightness: brillo,
    );

    final texto = ThemeData(brightness: brillo).textTheme;

    // Dark luxury: negro profundo con acento arena. La variante clara
    // deriva del mismo acento manteniendo la misma estructura.
    final fondo = oscuro ? AppTheme.fondo : const Color(0xFFF6F2EC);
    final superficie = oscuro ? AppTheme.superficie : const Color(0xFFFFFFFF);
    final esquemaAjustado = esquema.copyWith(
      primary: oscuro ? melocoton : const Color(0xFFB27A3E),
      onPrimary: oscuro ? const Color(0xFF1A1512) : Colors.white,
      primaryContainer: oscuro ? const Color(0xFF3A2A1D) : const Color(0xFFF4E2CC),
      onPrimaryContainer:
          oscuro ? const Color(0xFFF7E7D5) : const Color(0xFF2E1F0E),
      secondary: oscuro ? exito : const Color(0xFF008A76),
      onSecondary: oscuro ? const Color(0xFF002A24) : Colors.white,
      secondaryContainer:
          oscuro ? const Color(0xFF0E3A33) : const Color(0xFFC7F2EA),
      onSecondaryContainer:
          oscuro ? const Color(0xFFBFF5EB) : const Color(0xFF0A2A24),
      surface: superficie,
      surfaceContainerLowest: superficie,
      surfaceContainerLow:
          oscuro ? const Color(0xFF191B20) : const Color(0xFFFBFAF7),
      surfaceContainer:
          oscuro ? const Color(0xFF1E2026) : const Color(0xFFF1EDE6),
      surfaceContainerHigh:
          oscuro ? const Color(0xFF262932) : const Color(0xFFEAE4DA),
      onSurface: oscuro ? const Color(0xFFF3F4F6) : const Color(0xFF1C1917),
      onSurfaceVariant:
          oscuro ? textoSecundario : const Color(0xFF6B655C),
      outline: oscuro ? borde : const Color(0xFF9A9188),
      outlineVariant:
          oscuro ? const Color(0xFF2E313A) : const Color(0xFFE0D9CE),
      surfaceTint: oscuro ? melocoton : const Color(0xFFB27A3E),
    );

    // Voz de marca para titulares y cifras (tipo editorial display).
    TextStyle? marca(TextStyle? estilo, {FontWeight? peso, double? tamano}) =>
        estilo?.copyWith(
          fontFamily: 'Outfit',
          fontWeight: peso ?? FontWeight.w600,
          letterSpacing: -0.6,
          height: 1.05,
          fontSize: tamano ?? estilo.fontSize,
          color: esquemaAjustado.onSurface,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: esquemaAjustado,
      scaffoldBackgroundColor: fondo,
      fontFamily: 'Inter',
      extensions: [tokens],
      textTheme: texto.copyWith(
        displayLarge: marca(texto.displayLarge, peso: FontWeight.w800,
            tamano: 56),
        displayMedium: marca(texto.displayMedium, peso: FontWeight.w800,
            tamano: 44),
        displaySmall: marca(texto.displaySmall, peso: FontWeight.w800,
            tamano: 34),
        headlineLarge: marca(texto.headlineLarge, peso: FontWeight.w700,
            tamano: 28),
        headlineMedium: marca(texto.headlineMedium, peso: FontWeight.w700,
            tamano: 24),
        headlineSmall: marca(texto.headlineSmall, peso: FontWeight.w700,
            tamano: 20),
        titleLarge: marca(texto.titleLarge, peso: FontWeight.w700, tamano: 22),
        titleMedium: marca(texto.titleMedium, peso: FontWeight.w600, tamano: 17),
        titleSmall: marca(texto.titleSmall, peso: FontWeight.w600, tamano: 14)
            ?.copyWith(letterSpacing: 0, color: esquemaAjustado.onSurface),
        bodyLarge: texto.bodyLarge?.copyWith(height: 1.5),
        bodyMedium: texto.bodyMedium?.copyWith(height: 1.5),
        bodySmall: texto.bodySmall?.copyWith(height: 1.4),
        labelLarge: texto.labelLarge?.copyWith(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w600,
          letterSpacing: 0.3,
        ),
        labelMedium: texto.labelMedium?.copyWith(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w500,
          letterSpacing: 0.2,
        ),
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
          letterSpacing: -0.3,
          color: esquemaAjustado.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: superficie,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radioTarjeta),
          side: BorderSide(
            color: oscuro ? borde : const Color(0xFFE2DCD1),
            width: 1,
          ),
        ),
        margin: EdgeInsets.zero,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: esquemaAjustado.primary,
          foregroundColor: esquemaAjustado.onPrimary,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radioBoton)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          textStyle: const TextStyle(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w700,
              fontSize: 15,
              letterSpacing: 0.2),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radioBoton)),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          side: BorderSide(color: esquemaAjustado.outline.withValues(alpha: 0.5)),
          textStyle: const TextStyle(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w600,
              fontSize: 15),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(tokens.radioCampo)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(tokens.radioCampo),
          borderSide: BorderSide(
              color: esquemaAjustado.outline.withValues(alpha: 0.35)),
        ),
        filled: true,
        fillColor: oscuro
            ? const Color(0xFF191B20)
            : Colors.black.withValues(alpha: 0.03),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radioChip)),
        side: BorderSide(
            color: oscuro
                ? borde
                : Colors.black.withValues(alpha: 0.08)),
        backgroundColor: oscuro ? chipInactivo : const Color(0xFFF1EDE6),
        selectedColor: oscuro ? const Color(0xFF3A2A1D) : const Color(0xFFF4E2CC),
        checkmarkColor: oscuro ? melocoton : const Color(0xFFB27A3E),
        labelStyle: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: esquemaAjustado.onSurface,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      snackBarTheme: const SnackBarThemeData(
          behavior: SnackBarBehavior.floating),
      dividerTheme:
          DividerThemeData(color: esquemaAjustado.outline.withValues(alpha: 0.25)),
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
    this.radioTarjeta = 18,
    this.radioTarjetaGrande = 26,
    this.radioBoton = 999,
    this.radioCampo = 14,
    this.radioChip = 999,
    this.radioDialogo = 24,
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
