/// Calcula prendas similares a una prenda de referencia usando el clasificador
/// local y atributos de color/estilo ya disponibles en el armario.
///
/// Dos prendas se consideran «parecidas» si comparten:
/// - Misma categoría (o subcategoría cercana), y
/// - Color principal parecido (o secundario coincidente), y
/// - Estilo compatible o idéntico.
///
/// El resultado excluye la propia prenda de referencia y está ordenado por
/// puntuación de similitud descendente. Todo se ejecuta en el dispositivo
/// con datos ya guardados: sin red, sin clave, sin coste.
library;

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';

/// Calcula prendas similares a una prenda de referencia.
class PrendasSimilares {
  /// Devuelve hasta [limite] prendas parecidas a [referencia] de entre
  /// [candidatas].
  ///
  /// [umbral] es la puntuación mínima (0-100) para considerar una prenda
  /// como «parecida».
  static List<PrendaPuntuada> calcular({
    required Prenda referencia,
    required List<Prenda> candidatas,
    int limite = 8,
    int umbral = 50,
  }) {
    final puntuadas = <PrendaPuntuada>[];

    for (final c in candidatas) {
      if (c.id == referencia.id) continue;

      var puntos = 0;

      // Categoría igual: puntuación base, pero por sí sola no basta para
      // considerarse "similar" (una camiseta negra y una camiseta blanca no
      // son similares).
      if (c.categoria == referencia.categoria) {
        puntos += 30;
      }
      // Subcategoría igual: puntuación adicional.
      else if (c.subcategoria.isNotEmpty &&
          referencia.subcategoria.isNotEmpty &&
          c.subcategoria.toLowerCase() == referencia.subcategoria.toLowerCase()) {
        puntos += 20;
      }

      // Color principal parecido: fuerte indicador de similitud visual.
      final colorReferencia = colorDeHex(referencia.colorPrincipal);
      final colorCandidato = colorDeHex(c.colorPrincipal);
      if (coloresParecidos(colorReferencia, colorCandidato)) {
        puntos += 30;
      } else {
        // Comprobar si algún secundario del candidato coincide con el
        // principal de la referencia.
        final secundarios = coloresSecundariosDe(c.coloresSecundarios);
        if (secundarios.any((s) => coloresParecidos(colorReferencia, s))) {
          puntos += 15;
        }
      }

      // Estilo igual o compatible.
      if (c.estilo == referencia.estilo) {
        puntos += 20;
      } else if (_estilosCompatibles(c.estilo, referencia.estilo)) {
        puntos += 8;
      }

      // Temperatura compatible (ambas aptas para rangos similares).
      if (_temperaturasCompatibles(c, referencia)) {
        puntos += 5;
      }

      if (puntos >= umbral) {
        puntuadas.add(PrendaPuntuada(c, puntos));
      }
    }

    puntuadas.sort((a, b) => b.puntos.compareTo(a.puntos));
    return puntuadas.take(limite).toList();
  }

  static bool _estilosCompatibles(Estilo a, Estilo b) {
    final compatibles = <(Estilo, Estilo)>{
      (Estilo.casual, Estilo.deportivo),
      (Estilo.deportivo, Estilo.casual),
      (Estilo.clasico, Estilo.formal),
      (Estilo.formal, Estilo.clasico),
      (Estilo.casual, Estilo.clasico),
      (Estilo.clasico, Estilo.casual),
    };
    return compatibles.contains((a, b)) || compatibles.contains((b, a));
  }

  static bool _temperaturasCompatibles(Prenda a, Prenda b) {
    final ra = a.tempMax ?? 45;
    final rb = b.tempMax ?? 45;
    return (ra - rb).abs() <= 12;
  }
}

/// Prenda candidata con su puntuación de similitud.
class PrendaPuntuada {
  const PrendaPuntuada(this.prenda, this.puntos);

  final Prenda prenda;
  final int puntos;
}
