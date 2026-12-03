import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Color;

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';

/// Un par de prendas que parecen el mismo artículo.
typedef ParDuplicado = (Prenda a, Prenda b, double semejanza);

/// Detecta posibles duplicados en el armario: mismas prendas fotografiadas
/// dos veces, compras repetidas, etc.
///
/// El criterio combina nombre (similitud de palabras), categoría y color
/// principal parecido. Es orientativo: el usuario decide.
List<ParDuplicado> posiblesDuplicados(List<Prenda> prendas) {
  final resultado = <ParDuplicado>[];
  for (int i = 0; i < prendas.length; i++) {
    for (int j = i + 1; j < prendas.length; j++) {
      final a = prendas[i];
      final b = prendas[j];
      if (a.categoria != b.categoria) continue;

      final semejanzaNombre = _semejanzaTexto(a.nombre, b.nombre);
      final colorParecido = coloresParecidos(
        colorDeHex(a.colorPrincipal),
        colorDeHex(b.colorPrincipal),
      );

      double puntos = 0;
      if (semejanzaNombre >= 0.6) puntos += 0.5;
      if (colorParecido) puntos += 0.4;
      if (a.subcategoria.isNotEmpty &&
          a.subcategoria.toLowerCase() == b.subcategoria.toLowerCase()) {
        puntos += 0.2;
      }

      if (puntos >= 0.7) {
        resultado.add((a, b, puntos));
      }
    }
  }
  resultado.sort((x, y) => y.$3.compareTo(x.$3));
  return resultado;
}

/// Similitud 0-1 entre dos textos por bigramas de caracteres.
double _semejanzaTexto(String a, String b) {
  final na = _normalizar(a);
  final nb = _normalizar(b);
  if (na.isEmpty || nb.isEmpty) return 0;
  if (na == nb) return 1;
  final bigramas = <String>{};
  for (int i = 0; i < na.length - 1; i++) {
    bigramas.add(na.substring(i, i + 2));
  }
  var comunes = 0;
  for (int i = 0; i < nb.length - 1; i++) {
    if (bigramas.contains(nb.substring(i, i + 2))) comunes++;
  }
  final total = (na.length - 1) + (nb.length - 1);
  return total == 0 ? 0 : (2 * comunes) / total;
}

String _normalizar(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll(RegExp(r'[^a-z0-9 ]'), '')
    .replaceAll(RegExp(r'\s+'), ' ');

/// Puntuación de armonía entre colores ya definida en core/utils/colores.
///
/// Aquí solo se reexporta un umbral útil para el motor de outfits:
/// distancias de tono en grados.
double distanciaTono(Color a, Color b) {
  final (ha, _, _) = hslDeColor(a);
  final (hb, _, _) = hslDeColor(b);
  var diff = (ha - hb).abs();
  if (diff > 180) diff = 360 - diff;
  return diff;
}

/// Contribución al bienestar de rotación: penaliza prendas muy usadas.
/// (Se mantiene en el motor; esta función se deja para pruebas futuras.)
double penalizacionUso(int vecesUsado) =>
    math.max(0, 10 - 2 * vecesUsado).toDouble();
