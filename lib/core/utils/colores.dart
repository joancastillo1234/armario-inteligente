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

  final (hueA, _, _) = hslDeColor(a);
  final (hueB, _, _) = hslDeColor(b);
  var diff = (hueA - hueB).abs();
  if (diff > 180) diff = 360 - diff;

  if (diff < 20) return 5; // monocromo: elegante
  if (diff <= 45) return 4; // análogos: armónico
  if (diff <= 90) return 1; // aceptable
  if (diff <= 150) return 3; // contraste vivo, puede funcionar
  if (diff <= 170) return 4; // complementarios: llamativo pero correcto
  return -25; // casi opuestos exactos: riesgo de choque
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
