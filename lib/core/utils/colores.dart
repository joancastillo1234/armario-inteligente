import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Utilidades de color: conversión hex ↔ Color y paleta base para elegir.
Color colorDeHex(String hex) {
  final limpio = hex.replaceAll('#', '').trim();
  if (limpio.length == 6) {
    final valor = int.tryParse('FF$limpio', radix: 16);
    if (valor != null) return Color(valor);
  }
  if (limpio.length == 8) {
    final valor = int.tryParse(limpio, radix: 16);
    if (valor != null) return Color(valor);
  }
  return const Color(0xFF9E9E9E); // gris por defecto
}

/// Convierte un Color en '#RRGGBB'.
String hexDeColor(Color c) {
  final argb = c.toARGB32();
  final rgb = argb & 0xFFFFFF;
  return '#${rgb.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}

/// ¿La cadena es un HEX válido (#RRGGBB, con o sin almohadilla)?
bool esHexValido(String s) {
  final t = s.trim().replaceAll('#', '');
  return t.length == 6 && int.tryParse(t, radix: 16) != null;
}

/// Normaliza un HEX introducido por el usuario a '#RRGGBB', o null si es
/// inválido.
String? hexNormalizado(String s) {
  final t = s.trim().replaceAll('#', '');
  if (!esHexValido(t)) return null;
  return '#${t.toUpperCase()}';
}

/// Componentes RGB 0-255 de un color.
(int r, int g, int b) rgbDeColor(Color c) => (
      (c.toARGB32() >> 16) & 0xFF,
      (c.toARGB32() >> 8) & 0xFF,
      c.toARGB32() & 0xFF,
    );

/// Construye un color a partir de RGB 0-255, acotando los valores.
Color colorDeRgb(int r, int g, int b) => Color.fromARGB(
      255,
      r.clamp(0, 255),
      g.clamp(0, 255),
      b.clamp(0, 255),
    );

/// Construye un color a partir de HSL (h 0-360, s y l 0-1).
Color colorDeHsl(double h, double s, double l) {
  final c = (1 - (2 * l - 1).abs()) * s;
  final hp = (h % 360) / 60;
  final x = c * (1 - (hp % 2 - 1).abs());
  final (r1, g1, b1) = switch (hp) {
    < 1 => (c, x, 0.0),
    < 2 => (x, c, 0.0),
    < 3 => (0.0, c, x),
    < 4 => (0.0, x, c),
    < 5 => (x, 0.0, c),
    _ => (c, 0.0, x),
  };
  final m = l - c / 2;
  return colorDeRgb(
    ((r1 + m) * 255).round(),
    ((g1 + m) * 255).round(),
    ((b1 + m) * 255).round(),
  );
}

/// Blanco o negro según dé mejor contraste sobre [fondo], para etiquetas
/// y leyendas sobre muestras de color.
Color textoContraste(Color fondo) =>
    hslDeColor(fondo).$3 > 0.55 ? const Color(0xFF1A1A1A) : Colors.white;

/// Divide la lista de colores secundarios '#AABBCC,#DDEEFF'.
List<Color> coloresSecundariosDe(String csv) => csv
    .split(',')
    .where((h) => h.trim().isNotEmpty)
    .map(colorDeHex)
    .toList();

/// Paleta de colores con nombre para elegir en las fichas.
const paletaBase = <(String nombre, int valor)>[
  ('Negro', 0xFF1C1C1C),
  ('Gris', 0xFF9E9E9E),
  ('Gris oscuro', 0xFF616161),
  ('Blanco', 0xFFFAFAFA),
  ('Beige', 0xFFE6D5B8),
  ('Marrón', 0xFF795548),
  ('Azul marino', 0xFF1A2A5E),
  ('Azul', 0xFF1976D2),
  ('Azul claro', 0xFF81D4FA),
  ('Turquesa', 0xFF009688),
  ('Verde', 0xFF43A047),
  ('Verde oliva', 0xFF827717),
  ('Amarillo', 0xFFFDD835),
  ('Naranja', 0xFFFB8C00),
  ('Coral', 0xFFFF6F61),
  ('Rojo', 0xFFD32F2F),
  ('Burdeos', 0xFF8E2433),
  ('Rosa', 0xFFF48FB1),
  ('Lila', 0xFFB39DDB),
  ('Morado', 0xFF6A1B9A),
  ('Dorado', 0xFFC9A227),
  ('Plateado', 0xFFC0C0C0),
];

Color colorDePaleta(int valor) => Color(valor | 0xFF000000);

// ---------------------------------------------------------------------------
// Color perceptual y familias de color
// ---------------------------------------------------------------------------

/// Familias cromáticas con nombre humano, pensadas para describir prendas y
/// decidir compatibilidades (cinturón-calzado, armonía, nombres automáticos).
enum FamiliaColor {
  negro,
  gris,
  blanco,
  marino,
  azul,
  marron,
  chocolate,
  conac,
  cuero,
  camel,
  beige,
  burdeos,
  rojo,
  verde,
  oliva,
  amarillo,
  rosa,
  morado,
  turquesa,
  plata,
  dorado,
  otro;

  String get etiqueta => switch (this) {
        FamiliaColor.negro => 'negro',
        FamiliaColor.gris => 'gris',
        FamiliaColor.blanco => 'blanco',
        FamiliaColor.marino => 'azul marino',
        FamiliaColor.azul => 'azul',
        FamiliaColor.marron => 'marrón',
        FamiliaColor.chocolate => 'chocolate',
        FamiliaColor.conac => 'coñac',
        FamiliaColor.cuero => 'cuero natural',
        FamiliaColor.camel => 'camel',
        FamiliaColor.beige => 'beige',
        FamiliaColor.burdeos => 'burdeos',
        FamiliaColor.rojo => 'rojo',
        FamiliaColor.verde => 'verde',
        FamiliaColor.oliva => 'verde oliva',
        FamiliaColor.amarillo => 'amarillo',
        FamiliaColor.rosa => 'rosa',
        FamiliaColor.morado => 'morado',
        FamiliaColor.turquesa => 'turquesa',
        FamiliaColor.plata => 'gris claro',
        FamiliaColor.dorado => 'dorado',
        FamiliaColor.otro => 'tono poco habitual',
      };

  /// Familias de cuero cálido que pueden convivir con matices pequeños.
  bool get esCueroCalido =>
      this == FamiliaColor.marron ||
      this == FamiliaColor.chocolate ||
      this == FamiliaColor.conac ||
      this == FamiliaColor.cuero ||
      this == FamiliaColor.camel;

  /// Familia oscura neutra (para permitir negro con gris, nunca con marrón).
  bool get esNeutroOscuro => this == FamiliaColor.negro || this == FamiliaColor.gris;
}

/// Referencias de color para clasificar por proximidad perceptual.
const _referenciasColor = <FamiliaColor, int>{
  FamiliaColor.negro: 0xFF121212,
  FamiliaColor.gris: 0xFF6E6E6E,
  FamiliaColor.blanco: 0xFFF7F6F2,
  FamiliaColor.marino: 0xFF1B2A4A,
  FamiliaColor.azul: 0xFF2F5F9E,
  FamiliaColor.marron: 0xFF4A3020,
  FamiliaColor.chocolate: 0xFF3A2318,
  FamiliaColor.conac: 0xFF8A4A22,
  FamiliaColor.cuero: 0xFFB08050,
  FamiliaColor.camel: 0xFFC09A62,
  FamiliaColor.beige: 0xFFD9C9AE,
  FamiliaColor.burdeos: 0xFF5E1F2A,
  FamiliaColor.rojo: 0xFFA62D2D,
  FamiliaColor.verde: 0xFF2F4A34,
  FamiliaColor.oliva: 0xFF6A6A3C,
  FamiliaColor.amarillo: 0xFFC9A227,
  FamiliaColor.rosa: 0xFFD3A0A8,
  FamiliaColor.morado: 0xFF5B3A72,
  FamiliaColor.turquesa: 0xFF2E7C86,
  FamiliaColor.plata: 0xFFB9BCBE,
  FamiliaColor.dorado: 0xFFB98B3C,
};

/// Convierte sRGB a CIELAB (iluminante D65).
(double, double, double) labDeColor(Color c) {
  double lineal(int v) {
    final s = v / 255.0;
    return s <= 0.04045 ? s / 12.92 : math.pow((s + 0.055) / 1.055, 2.4).toDouble();
  }

  final r = lineal((c.toARGB32() >> 16) & 0xFF);
  final g = lineal((c.toARGB32() >> 8) & 0xFF);
  final b = lineal(c.toARGB32() & 0xFF);

  final x = (0.4124 * r + 0.3576 * g + 0.1805 * b) / 0.95047;
  final y = (0.2126 * r + 0.7152 * g + 0.0722 * b) / 1.00000;
  final z = (0.0193 * r + 0.1192 * g + 0.9505 * b) / 1.08883;

  double f(double t) =>
      t > 0.008856 ? math.pow(t, 1 / 3).toDouble() : (7.787 * t + 16 / 116);

  final fx = f(x);
  final fy = f(y);
  final fz = f(z);
  return (116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz));
}

/// Distancia perceptual CIE76 entre dos colores (0 = idénticos).
///
/// Es suficientemente fiel para distinguir negro de marrón oscuro o dos
/// cueros parecidos, y mucho más estable que comparar componentes RGB.
double distanciaPerceptual(Color a, Color b) {
  final (l1, a1, b1) = labDeColor(a);
  final (l2, a2, b2) = labDeColor(b);
  final dl = l1 - l2;
  final da = a1 - a2;
  final db = b1 - b2;
  return math.sqrt(dl * dl + da * da + db * db);
}

/// Familia cromática más cercana en espacio perceptual.
FamiliaColor familiaDeColor(Color c) {
  final (l, a, b) = labDeColor(c);
  final saturacion = math.sqrt(a * a + b * b);
  if (l < 14) return FamiliaColor.negro;
  if (l > 93 && saturacion < 12) return FamiliaColor.blanco;
  if (saturacion < 8) return FamiliaColor.gris;

  var mejor = FamiliaColor.otro;
  var distancia = double.infinity;
  for (final entrada in _referenciasColor.entries) {
    var d = distanciaPerceptual(c, colorDePaleta(entrada.value));
    // El blanco y el negro no deben robar prendas oscuras con matiz.
    if (entrada.key == FamiliaColor.blanco && l < 85) d += 30;
    if (entrada.key == FamiliaColor.negro && l > 22) d += 25;
    if (d < distancia) {
      distancia = d;
      mejor = entrada.key;
    }
  }
  return distancia > 42 ? FamiliaColor.otro : mejor;
}

/// Nombre humano del color: familia + matiz de luminosidad cuando aporta.
String nombreHumanoDeColor(Color c) {
  final familia = familiaDeColor(c);
  final (_, _, l) = labDeColor(c);
  if (familia == FamiliaColor.gris) {
    if (l < 32) return 'gris antracita';
    if (l > 72) return 'gris perla';
    return 'gris';
  }
  if (familia == FamiliaColor.marron && l < 22) return 'marrón oscuro';
  if (familia == FamiliaColor.azul && l > 62) return 'azul claro';
  if (familia == FamiliaColor.verde && l < 26) return 'verde oscuro';
  if (familia == FamiliaColor.beige && l > 88) return 'marfil';
  return familia.etiqueta;
}

/// Acabado material de una prenda, tal y como se puede observar o declarar.
enum Acabado {
  pielLisa,
  ante,
  serraje,
  textil,
  metal,
  otro,
  desconocido;

  String get etiqueta => switch (this) {
        Acabado.pielLisa => 'piel lisa',
        Acabado.ante => 'ante',
        Acabado.serraje => 'serraje',
        Acabado.textil => 'textil',
        Acabado.metal => 'metal',
        Acabado.otro => 'otro acabado',
        Acabado.desconocido => 'sin dato',
      };

  bool get esPielOSerraje => this == pielLisa || this == ante || this == serraje;
}

/// Deduce el acabado del texto de material declarado o detectado.
Acabado acabadoDeMaterial(String? material) {
  if (material == null || material.trim().isEmpty) return Acabado.desconocido;
  final m = material.toLowerCase();
  if (m.contains('serraje') || m.contains('nobuk') || m.contains('nubuck')) {
    return Acabado.serraje;
  }
  if (m.contains('ante') || m.contains('suede') || m.contains('gamuza')) {
    return Acabado.ante;
  }
  if (m.contains('piel') ||
      m.contains('cuero') ||
      m.contains('leather') ||
      m.contains('charol')) {
    return Acabado.pielLisa;
  }
  if (m.contains('acero') ||
      m.contains('metal') ||
      m.contains('titanio') ||
      m.contains('oro') ||
      m.contains('plata')) {
    return Acabado.metal;
  }
  if (m.contains('lona') ||
      m.contains('textil') ||
      m.contains('algodón') ||
      m.contains('algodon') ||
      m.contains('lino') ||
      m.contains('denim') ||
      m.contains('mezclilla') ||
      m.contains('punto') ||
      m.contains('lana') ||
      m.contains('seda') ||
      m.contains('nailon') ||
      m.contains('poliester') ||
      m.contains('poliéster')) {
    return Acabado.textil;
  }
  return Acabado.otro;
}

/// Ante y serraje se consideran el mismo acabado a efectos de conjuntar.
bool acabadosCompatibles(Acabado a, Acabado b) {
  if (a == Acabado.desconocido || b == Acabado.desconocido) return true;
  if (a == b) return true;
  final aSuede = a == Acabado.ante || a == Acabado.serraje;
  final bSuede = b == Acabado.ante || b == Acabado.serraje;
  return aSuede && bSuede;
}

/// Resultado de comparar un accesorio de cuero (cinturón, correa) con el
/// calzado.
class CompatibilidadCuero {
  const CompatibilidadCuero({
    required this.valido,
    required this.puntos,
    required this.motivo,
  });

  final bool valido;
  final double puntos;
  final String motivo;
}

/// Regla clásica de sastrería: el cinturón y el zapato deben compartir
/// familia de color y acabado. Nunca negro con marrón ni piel lisa con ante.
///
/// [exigirAcabado] permite relajar la exigencia cuando el material no se
/// conoce; en ese caso se permite pero se puntúa peor.
CompatibilidadCuero compatibilidadCuero({
  required Color accesorio,
  required String? materialAccesorio,
  required Color zapato,
  required String? materialZapato,
  bool exigirAcabado = true,
}) {
  final familiaA = familiaDeColor(accesorio);
  final familiaZ = familiaDeColor(zapato);
  final delta = distanciaPerceptual(accesorio, zapato);
  final acabadoA = acabadoDeMaterial(materialAccesorio);
  final acabadoZ = acabadoDeMaterial(materialZapato);

  if (!acabadosCompatibles(acabadoA, acabadoZ) && exigirAcabado) {
    return CompatibilidadCuero(
      valido: false,
      puntos: -80,
      motivo: 'acabado ${acabadoA.etiqueta} frente a ${acabadoZ.etiqueta}',
    );
  }

  final mismoAcabado = acabadoA == acabadoZ && acabadoA != Acabado.desconocido;

  if (familiaA == FamiliaColor.negro) {
    if (!familiaZ.esNeutroOscuro) {
      return const CompatibilidadCuero(
        valido: false,
        puntos: -80,
        motivo: 'negro con un tono cálido',
      );
    }
    return CompatibilidadCuero(
      valido: true,
      puntos: 14 + (mismoAcabado ? 6 : 0) + (delta < 12 ? 3 : 0),
      motivo: 'negro a juego',
    );
  }

  if (familiaA.esCueroCalido) {
    if (!familiaZ.esCueroCalido) {
      return const CompatibilidadCuero(
        valido: false,
        puntos: -80,
        motivo: 'cuero cálido con un tono frío o negro',
      );
    }
    // Marrón, chocolate, coñac, cuero natural y camel forman la familia de
    // los marrones: pueden convivir si el salto de tono no es excesivo.
    if (delta > 42) {
      return CompatibilidadCuero(
        valido: false,
        puntos: -60,
        motivo: '${familiaA.etiqueta} frente a ${familiaZ.etiqueta}',
      );
    }
    return CompatibilidadCuero(
      valido: true,
      puntos: 12 +
          (mismoAcabado ? 8 : 0) +
          (familiaA == familiaZ ? 4 : 0) -
          (delta > 24 ? 3 : 0),
      motivo: mismoAcabado ? 'mismo cuero y acabado' : 'cueros próximos',
    );
  }

  if (familiaZ == FamiliaColor.negro) {
    return const CompatibilidadCuero(
      valido: false,
      puntos: -80,
      motivo: 'tono cálido con zapato negro',
    );
  }
  if (familiaA == familiaZ && delta <= 30) {
    return CompatibilidadCuero(
      valido: true,
      puntos: 10 + (mismoAcabado ? 6 : 0),
      motivo: 'misma familia de color',
    );
  }
  if (delta <= 14) {
    return const CompatibilidadCuero(
      valido: true,
      puntos: 6,
      motivo: 'tonos muy próximos',
    );
  }
  return const CompatibilidadCuero(
    valido: false,
    puntos: -40,
    motivo: 'colores poco relacionados',
  );
}

/// Componentes HSL de un color (h 0-360, s y l 0-1).
(double h, double s, double l) hslDeColor(Color c) {
  final r = ((c.toARGB32() >> 16) & 0xFF) / 255;
  final g = ((c.toARGB32() >> 8) & 0xFF) / 255;
  final b = (c.toARGB32() & 0xFF) / 255;
  final maximo = [r, g, b].reduce((a, b) => a > b ? a : b);
  final minimo = [r, g, b].reduce((a, b) => a < b ? a : b);
  final d = maximo - minimo;
  final l = (maximo + minimo) / 2;
  if (d == 0) return (0, 0, l);
  final s = l > 0.5 ? d / (2 - maximo - minimo) : d / (maximo + minimo);
  double h;
  if (maximo == r) {
    h = ((g - b) / d + (g < b ? 6 : 0)) * 60;
  } else if (maximo == g) {
    h = ((b - r) / d + 2) * 60;
  } else {
    h = ((r - g) / d + 4) * 60;
  }
  return (h, s, l);
}

/// Un color es neutro si tiene poca saturación o es muy claro/oscuro.
bool esColorNeutro(Color c) {
  final (h, s, l) = hslDeColor(c);
  return s < 0.15 || l < 0.12 || l > 0.9;
}

/// Dos colores «se parecen» si son cercanos en tono y luminosidad
/// razonable, o si ambos son neutros.
///
/// Se usa para el filtro cromático del armario y la detección de
/// duplicados: colores percibidos como el mismo tono.
bool coloresParecidos(Color a, Color b) {
  if (esColorNeutro(a) && esColorNeutro(b)) {
    final (_, _, la) = hslDeColor(a);
    final (_, _, lb) = hslDeColor(b);
    return (la - lb).abs() < 0.25;
  }
  final (ha, sa, _) = hslDeColor(a);
  final (hb, sb, _) = hslDeColor(b);
  if (sa < 0.15 || sb < 0.15) return false;
  var diff = (ha - hb).abs();
  if (diff > 180) diff = 360 - diff;
  return diff <= 30;
}

/// Puntuación de compatibilidad entre dos colores de prendas.
///
/// Positivo: combinan bien. Negativo: chocan.
double puntuacionArmoniaColor(Color a, Color b) {
  final neutroA = esColorNeutro(a);
  final neutroB = esColorNeutro(b);

  if (neutroA && neutroB) return 2; // dos neutros: seguro
  if (neutroA || neutroB) return 3; // neutro + color: clásico que funciona

  final (hueA, satA, lumA) = hslDeColor(a);
  final (hueB, satB, lumB) = hslDeColor(b);
  var diff = (hueA - hueB).abs();
  if (diff > 180) diff = 360 - diff;
  final saturacionMax = math.max(satA, satB);
  final contraste = (lumA - lumB).abs();

  if (diff < 20) return 5; // monocromo: elegante
  if (diff <= 45) return 4; // análogos: armónico
  if (diff <= 90) return 1; // aceptable
  if (diff <= 150) {
    // Contraste medio: funciona mejor si uno de los dos es más apagado.
    // Dos tonos muy saturados y de luminosidad parecida compiten (rojo y
    // verde vivo, por ejemplo): no son una pareja elegante.
    if (saturacionMax > 0.72 && contraste < 0.25) return -8;
    if (saturacionMax > 0.72) return 0;
    return 1;
  }
  // Complementarios: NO siempre funcionan. Dos tonos muy saturados y de
  // luminosidad parecida compiten y gritan; si uno es apagado, muy claro u
  // oscuro, la pareja puede ser elegante.
  if (diff <= 175) {
    if (saturacionMax > 0.72 && contraste < 0.35) return -8;
    if (saturacionMax > 0.55) return 0;
    return 2;
  }
  if (saturacionMax > 0.35) return -25; // casi opuestos: riesgo de choque
  return -4;
}

/// Temperatura cromática percibida de un color.
enum TemperaturaColor { calido, frio, neutro }

TemperaturaColor temperaturaCromatica(Color c) {
  if (esColorNeutro(c)) return TemperaturaColor.neutro;
  final (h, _, _) = hslDeColor(c);
  if (h < 75 || h >= 330) return TemperaturaColor.calido;
  if (h >= 75 && h < 180) return TemperaturaColor.neutro;
  return TemperaturaColor.frio;
}

/// Relación cromática entre dos colores, para explicar la armonía.
String relacionCromatica(Color a, Color b) {
  if (esColorNeutro(a) || esColorNeutro(b)) return 'neutro';
  final (hueA, _, _) = hslDeColor(a);
  final (hueB, _, _) = hslDeColor(b);
  var diff = (hueA - hueB).abs();
  if (diff > 180) diff = 360 - diff;
  if (diff < 20) return 'monocromático';
  if (diff <= 45) return 'análogo';
  if (diff <= 150) return 'contraste moderado';
  return 'complementario';
}

/// Diferencia de luminosidad HSL entre dos colores (0-1).
double contrasteLuminosidad(Color a, Color b) =>
    (hslDeColor(a).$3 - hslDeColor(b).$3).abs();

/// Proporción de color: cuántos acentos no neutros distintos hay. La regla
/// clásica 60-30-10 pide un dominante neutro y como mucho un acento.
int numeroAcentos(List<Color> colores) {
  final acentos = <int>{};
  for (final c in colores) {
    if (esColorNeutro(c)) continue;
    final (h, s, _) = hslDeColor(c);
    if (s < 0.22) continue;
    acentos.add((h / 20).round() % 18);
  }
  return acentos.length;
}

/// Bonifica pantalón oscuro con parte superior más clara (combinación
/// clásica).
double bonificacionContrasteVertical(Color superior, Color inferior) {
  final (_, _, lSup) = hslDeColor(superior);
  final (_, _, lInf) = hslDeColor(inferior);
  return lSup > lInf + 0.15 ? 3 : 0;
}

/// Intenta convertir un nombre de color en español ('azul marino') en un
/// Color de la paleta base. Devuelve null si no encuentra coincidencia.
Color? colorDeNombre(String nombre) {
  final limpio = nombre.trim().toLowerCase();
  if (limpio.isEmpty) return null;
  for (final (nombrePaleta, valor) in paletaBase) {
    final clave = nombrePaleta.toLowerCase();
    if (limpio == clave || limpio.contains(clave)) {
      return colorDePaleta(valor);
    }
  }
  return null;
}

/// Nombre en español del color de la paleta más cercano al dado; null si
/// todos quedan demasiado lejos (tono muy peculiar).
String? nombreDeColor(Color c) {
  String? mejor;
  var mejorDistancia = double.infinity;
  for (final (nombre, valor) in paletaBase) {
    final candidato = colorDePaleta(valor);
    if (coloresParecidos(c, candidato)) {
      final (r1, g1, b1) = rgbDeColor(c);
      final (r2, g2, b2) = rgbDeColor(candidato);
      final d = ((r1 - r2) * (r1 - r2) +
              (g1 - g2) * (g1 - g2) +
              (b1 - b2) * (b1 - b2))
          .toDouble();
      if (d < mejorDistancia) {
        mejorDistancia = d;
        mejor = nombre;
      }
    }
  }
  return mejor;
}
