import 'dart:convert';

/// Pose del cuerpo normalizada a las dimensiones de UNA fotografía del
/// avatar (coordenadas 0-1 relativas al ancho y alto de la imagen).
///
/// Se guarda junto a cada foto para poder:
/// - dibujar guías de medidas sobre el cuerpo real,
/// - superponer prendas del probador en su zona (torso, piernas, pies…)
///   sin volver a ejecutar el modelo de pose.
///
/// Solo se conservan los 17 puntos del cuerpo (COCO); la cara y las manos
/// del modelo no se guardan.
class PoseFoto {
  const PoseFoto(this.puntos);

  /// Lista de 17 puntos con `x`, `y` y `score`. El orden es COCO:
  /// 0 nariz, 5/6 hombros, 7/8 codos, 9/10 muñecas, 11/12 caderas,
  /// 13/14 rodillas, 15/16 tobillos.
  final List<PuntoPose> puntos;

  static PuntoPose? _punto(List<PuntoPose> puntos, int i) =>
      i >= 0 && i < puntos.length ? puntos[i] : null;

  PuntoPose? punto(int i) => _punto(puntos, i);

  PuntoPose? get nariz => _punto(puntos, 0);
  PuntoPose? get hombroIzq => _punto(puntos, 5);
  PuntoPose? get hombroDer => _punto(puntos, 6);
  PuntoPose? get caderaIzq => _punto(puntos, 11);
  PuntoPose? get caderaDer => _punto(puntos, 12);
  PuntoPose? get rodillaIzq => _punto(puntos, 13);
  PuntoPose? get rodillaDer => _punto(puntos, 14);
  PuntoPose? get tobilloIzq => _punto(puntos, 15);
  PuntoPose? get tobilloDer => _punto(puntos, 16);

  /// Seria usable aunque falte un lado: devuelve el punto con mejor score
  /// de la pareja, o null si ninguno supera [minScore].
  PuntoPose? mejorDe(PuntoPose? a, PuntoPose? b, {double minScore = 0.3}) {
    final validos = [a, b].whereType<PuntoPose>().toList()
      ..sort((x, y) => y.score.compareTo(x.score));
    return validos.isEmpty || validos.first.score < minScore
        ? null
        : validos.first;
  }

  /// Pose por defecto: una persona de pie, centrada, proporciones medias.
  /// Permite superponer prendas cuando el modelo de pose no estuvo
  /// disponible; la interfaz lo etiqueta como «colocación aproximada».
  factory PoseFoto.estandar() => PoseFoto(const [
        PuntoPose(0.5, 0.055, 1), // nariz
        PuntoPose(0.485, 0.075, 1),
        PuntoPose(0.515, 0.075, 1),
        PuntoPose(0.46, 0.135, 1),
        PuntoPose(0.54, 0.135, 1),
        PuntoPose(0.445, 0.085, 1), // hombro izq
        PuntoPose(0.555, 0.085, 1), // hombro der
        PuntoPose(0.425, 0.19, 1),
        PuntoPose(0.575, 0.19, 1),
        PuntoPose(0.41, 0.285, 1),
        PuntoPose(0.59, 0.285, 1),
        PuntoPose(0.475, 0.30, 1), // cadera izq
        PuntoPose(0.525, 0.30, 1), // cadera der
        PuntoPose(0.465, 0.52, 1),
        PuntoPose(0.535, 0.52, 1),
        PuntoPose(0.455, 0.73, 1), // tobillo izq
        PuntoPose(0.545, 0.73, 1), // tobillo der
      ]);

  /// Pose por defecto con el cuerpo enmarcado dentro de [altoUtil],
  /// para no dejar la prenda diminuta en fotos con mucho fondo.
  factory PoseFoto.estandarEncajada({
    double margenSuperior = 0.06,
    double margenInferior = 0.06,
    double ancho = 0.34,
  }) {
    final base = PoseFoto.estandar();
    final altoUtil = 1 - margenSuperior - margenInferior;
    final centroX = 0.5;
    PuntoPose mapea(PuntoPose p) {
      // En la pose estándar el cuerpo va de y≈0.055 (nariz) a y≈0.73
      // (tobillos) y el ancho de hombros es 0.11. Se reescala para que
      // tobillos lleguen al borde inferior útil y los hombros midan
      // [ancho].
      const yNariz = 0.055;
      const yTobillo = 0.73;
      const hombros = 0.11;
      final escalaY = altoUtil / (yTobillo - yNariz);
      final escalaX = ancho / hombros;
      return PuntoPose(
        centroX + (p.x - 0.5) * escalaX,
        margenSuperior + (p.y - yNariz) * escalaY,
        p.score,
      );
    }

    return PoseFoto([for (final p in base.puntos) mapea(p)]);
  }

  Map<String, Object> aJson() => {
        'version': 1,
        'puntos': [
          for (final p in puntos)
            {'x': p.x, 'y': p.y, 's': p.score},
        ],
      };

  String codificar() => jsonEncode(aJson());

  /// Decodifica el JSON guardado. Devuelve null si está corrupto o vacío.
  static PoseFoto? decodificar(String? json) {
    if (json == null || json.isEmpty) return null;
    try {
      final datos = jsonDecode(json);
      if (datos is! Map || datos['puntos'] is! List) return null;
      final puntos = <PuntoPose>[];
      for (final p in datos['puntos'] as List) {
        if (p is! Map) continue;
        final x = (p['x'] as num?)?.toDouble();
        final y = (p['y'] as num?)?.toDouble();
        if (x == null || y == null) continue;
        puntos.add(PuntoPose(
          x.clamp(0.0, 1.0).toDouble(),
          y.clamp(0.0, 1.0).toDouble(),
          ((p['s'] as num?)?.toDouble() ?? 0),
        ));
      }
      if (puntos.length < 17) return null;
      return PoseFoto(puntos);
    } catch (_) {
      return null;
    }
  }
}

/// Un punto normalizado (0-1) con su confianza de detección (0-1).
class PuntoPose {
  const PuntoPose(this.x, this.y, this.score);

  final double x;
  final double y;
  final double score;
}
