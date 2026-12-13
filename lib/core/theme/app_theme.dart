import 'package:material_ui/material_ui.dart';

/// Sistema de diseño de TEVISTO.
///
/// Dirección artística: **noir cálido** — negro casi puro con temperatura
/// de moda, champagne como color de marca, fotografía protagonista y
/// tipografía geométrica única (Outfit) con Inter para el cuerpo.
///
/// Voz tipográfica:
/// - **Outfit**: titulares, cifras y etiquetas destacadas (marca).
/// - **Inter**: cuerpo de texto y microinformación.
///
/// Verde de éxito reservado a confirmaciones (registro del día, datos
/// verificados); champagne no se usa para errores ni avisos.
abstract final class AppTheme {
  /// Color de marca: champagne cálido (versión clara del acento).
  static const Color champagne = Color(0xFFE5BE93);

  /// Champagne tostado: versión con contraste AA sobre fondos claros.
  static const Color champagneOscuro = Color(0xFF96632F);

  /// Latón: acento editorial para destacados (cifras, líneas, iconos).
  static const Color laton = Color(0xFF9C7A3C);

  /// Confirmaciones y datos verificados.
  static const Color exito = Color(0xFF4CAF7D);

  /// Tokens no color del sistema, disponibles vía ThemeExtension.
  static const AppTokens tokens = AppTokens();

  static ThemeData _base(Brightness brillo) {
    final oscuro = brillo == Brightness.dark;

    final semilla = oscuro ? champagne : champagneOscuro;
    final esquema = ColorScheme.fromSeed(
      seedColor: semilla,
      brightness: brillo,
    );

    final texto = ThemeData(brightness: brillo).textTheme;

    // Editorial cálido: marfil/piedra en claro; tinta con temperatura en
    // oscuro (nunca negro puro ni azul).
    final fondo = oscuro ? const Color(0xFF161310) : const Color(0xFFF5F1EA);
    final superficie = oscuro ? const Color(0xFF1E1B16) : const Color(0xFFFDFBF7);
    final esquemaAjustado = esquema.copyWith(
      primary: oscuro ? champagne : laton,
      onPrimary: oscuro ? const Color(0xFF2A1B08) : Colors.white,
      primaryContainer:
          oscuro ? const Color(0xFF4A3620) : const Color(0xFFF1E4CE),
      onPrimaryContainer:
          oscuro ? const Color(0xFFF6E4CD) : const Color(0xFF3A2A12),
      secondary: esquema.secondary,
      surface: superficie,
      surfaceContainerLowest: superficie,
      surfaceContainerLow: oscuro ? const Color(0xFF242019) : const Color(0xFFF9F6F0),
      surfaceContainer:
          oscuro ? const Color(0xFF2B271F) : const Color(0xFFEFE9DF),
      surfaceContainerHigh:
          oscuro ? const Color(0xFF332E25) : const Color(0xFFEAE2D4),
      onSurface: oscuro ? const Color(0xFFF1EAE0) : const Color(0xFF241F1A),
      onSurfaceVariant:
          oscuro ? const Color(0xFFC9BFB2) : const Color(0xFF5D554A),
      outline: oscuro ? const Color(0xFF8C8377) : const Color(0xFF83796C),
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
        displayLarge: marca(texto.displayLarge, peso: FontWeight.w700,
            tamano: 56),
        displayMedium: marca(texto.displayMedium, peso: FontWeight.w700,
            tamano: 44),
        displaySmall: marca(texto.displaySmall, peso: FontWeight.w700,
            tamano: 38),
        headlineLarge: marca(texto.headlineLarge, peso: FontWeight.w700,
            tamano: 30),
        headlineMedium: marca(texto.headlineMedium, tamano: 26),
        headlineSmall: marca(texto.headlineSmall, peso: FontWeight.w700,
            tamano: 22),
        titleLarge: marca(texto.titleLarge, peso: FontWeight.w700, tamano: 19),
        titleMedium: marca(texto.titleMedium, tamano: 16),
        titleSmall: marca(texto.titleSmall)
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
            color: (oscuro ? Colors.white : Colors.black)
                .withValues(alpha: oscuro ? 0.10 : 0.08),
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
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radioBoton)),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          side: BorderSide(color: esquemaAjustado.outline.withValues(alpha: 0.5)),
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
            ? Colors.white.withValues(alpha: 0.05)
            : Colors.black.withValues(alpha: 0.03),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.radioChip)),
        side: BorderSide(color: esquemaAjustado.outline.withValues(alpha: 0.4)),
        labelStyle: const TextStyle(fontSize: 12.5),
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
    this.radioBoton = 14,
    this.radioCampo = 14,
    this.radioChip = 10,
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
