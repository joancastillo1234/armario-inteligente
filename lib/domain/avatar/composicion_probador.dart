import '../../domain/models/enums.dart';
import 'pose_foto.dart';

/// Zona del cuerpo donde se superpone una prenda en el probador 2D.
enum ZonaCuerpo { cabeza, cuello, torso, piernas, pies, mano }

/// Rectángulo normalizado (0-1) donde se coloca una prenda sobre la foto.
///
/// Está en coordenadas relativas a la FOTO del avatar, por lo que sirve
/// igual para cualquier resolución de imagen.
class RegionProbador {
  const RegionProbador({
    required this.izquierda,
    required this.arriba,
    required this.ancho,
    required this.alto,
    required this.zona,
    this.colocacionAproximada = false,
  });

  final double izquierda;
  final double arriba;
  final double ancho;
  final double alto;
  final ZonaCuerpo zona;

  /// Verdadero cuando la pose no se pudo detectar y se usaron
  /// proporciones estándar en lugar del cuerpo real.
  final bool colocacionAproximada;
}

/// Convierte una categoría de prenda en su zona del cuerpo y calcula la
/// región de superposición usando la pose detectada en la foto (o las
/// proporciones estándar si no hay pose).
class ComposicionProbador {
  const ComposicionProbador();

  static ZonaCuerpo zonaDe(Categoria categoria) => switch (categoria) {
        Categoria.sombreros ||
        Categoria.gorras =>
          ZonaCuerpo.cabeza,
        Categoria.bufandas => ZonaCuerpo.cuello,
        Categoria.gafas => ZonaCuerpo.cabeza,
        Categoria.pantalones ||
        Categoria.bermudas ||
        Categoria.ropaDeportiva =>
          ZonaCuerpo.piernas,
        Categoria.calzado => ZonaCuerpo.pies,
        Categoria.guantes => ZonaCuerpo.mano,
        _ => ZonaCuerpo.torso,
      };

  /// Región para una categoría concreta sobre la pose de la foto.
  ///
  /// [escala] amplía o reduce la prenda (p. ej. una talla XL probada por
  /// alguien de S se dibuja más ancha; una S sobre un cuerpo XL, más
  /// estrecha) para que el ajuste se VEA.
  RegionProbador regionPara(
    Categoria categoria,
    PoseFoto? pose, {
    double escala = 1,
  }) {
    final efectiva = pose ?? PoseFoto.estandarEncajada();
    final aproximada = pose == null;

    double? xDe(PuntoPose? p) => p?.x;
    double? yDe(PuntoPose? p) => p?.y;

    final hombroIzq = efectiva.hombroIzq;
    final hombroDer = efectiva.hombroDer;
    final caderaIzq = efectiva.caderaIzq;
    final caderaDer = efectiva.caderaDer;
    final tobillo = efectiva.mejorDe(efectiva.tobilloIzq, efectiva.tobilloDer);
    final rodilla = efectiva.mejorDe(efectiva.rodillaIzq, efectiva.rodillaDer);
    final nariz = efectiva.nariz;

    final xHombroIzq = xDe(hombroIzq) ?? 0.44;
    final xHombroDer = xDe(hombroDer) ?? 0.56;
    final yHombros = (yDe(hombroIzq) ?? yDe(hombroDer) ?? 0.22);
    final xCaderaIzq = xDe(caderaIzq) ?? 0.47;
    final xCaderaDer = xDe(caderaDer) ?? 0.53;
    final yCadera = (yDe(caderaIzq) ?? yDe(caderaDer) ?? 0.42);
    final yTobillo = yDe(tobillo) ?? 0.85;
    final yRodilla = yDe(rodilla) ?? (yCadera + yTobillo) / 2;
    final yNariz = yDe(nariz) ?? 0.12;

    final centroTorsoX = (xHombroIzq + xHombroDer) / 2;
    final anchoHombros = (xHombroDer - xHombroIzq).abs();
    final anchoCaderas = (xCaderaDer - xCaderaIzq).abs();

    switch (zonaDe(categoria)) {
      case ZonaCuerpo.torso:
        // La prenda cubre de hombros (un poco por encima) a cadera, y es
        // algo más ancha que la estructura: la ropa no se pega al hueso.
        final ancho =
            ((anchoHombros * 1.7).clamp(0.30, 0.98) * escala).clamp(0.15, 0.98);
        final alto = ((yCadera - yHombros).abs() * 1.55).clamp(0.22, 0.62);
        return RegionProbador(
          izquierda: (centroTorsoX - ancho / 2).clamp(0.0, 1 - ancho),
          arriba: (yHombros - alto * 0.16).clamp(0.0, 1 - alto),
          ancho: ancho,
          alto: alto,
          zona: ZonaCuerpo.torso,
          colocacionAproximada: aproximada,
        );
      case ZonaCuerpo.piernas:
        final ancho =
            ((anchoCaderas * 2.1).clamp(0.28, 0.95) * escala).clamp(0.15, 0.98);
        final alto =
            ((yTobillo - yCadera).abs() * 1.02).clamp(0.25, 0.70);
        return RegionProbador(
          izquierda: (centroTorsoX - ancho / 2).clamp(0.0, 1 - ancho),
          arriba: (yCadera - alto * 0.06).clamp(0.0, 1 - alto),
          ancho: ancho,
          alto: alto,
          zona: ZonaCuerpo.piernas,
          colocacionAproximada: aproximada,
        );
      case ZonaCuerpo.pies:
        final ancho =
            ((anchoHombros * 0.8).clamp(0.18, 0.55) * escala).clamp(0.10, 0.98);
        final alto = ((yTobillo - yRodilla).abs() * 0.55)
            .clamp(0.07, 0.18);
        return RegionProbador(
          izquierda: (centroTorsoX - ancho / 2).clamp(0.0, 1 - ancho),
          arriba: (yTobillo - alto * 0.55).clamp(0.0, 1 - alto),
          ancho: ancho,
          alto: alto,
          zona: ZonaCuerpo.pies,
          colocacionAproximada: aproximada,
        );
      case ZonaCuerpo.cabeza:
        final ancho =
            ((anchoHombros * 0.72).clamp(0.14, 0.45) * escala).clamp(0.08, 0.90);
        final alto = ancho * 0.62;
        final xNariz = xDe(nariz) ?? centroTorsoX;
        return RegionProbador(
          izquierda: (xNariz - ancho / 2).clamp(0.0, 1 - ancho),
          arriba: (yNariz - alto * 0.95).clamp(0.0, 1 - alto),
          ancho: ancho,
          alto: alto,
          zona: ZonaCuerpo.cabeza,
          colocacionAproximada: aproximada,
        );
      case ZonaCuerpo.cuello:
        final ancho =
            ((anchoHombros * 0.85).clamp(0.18, 0.55) * escala).clamp(0.10, 0.98);
        final alto = ((yHombros - yNariz).abs() * 1.9).clamp(0.08, 0.22);
        return RegionProbador(
          izquierda: (centroTorsoX - ancho / 2).clamp(0.0, 1 - ancho),
          arriba: (yNariz + alto * 0.15).clamp(0.0, 1 - alto),
          ancho: ancho,
          alto: alto,
          zona: ZonaCuerpo.cuello,
          colocacionAproximada: aproximada,
        );
      case ZonaCuerpo.mano:
        final ancho =
            ((anchoHombros * 0.42).clamp(0.10, 0.30) * escala).clamp(0.06, 0.90);
        final alto = ancho * 0.9;
        final xMuneca =
            efectiva.mejorDe(efectiva.punto(9), efectiva.punto(10))?.x ??
                centroTorsoX + anchoHombros * 0.8;
        return RegionProbador(
          izquierda: (xMuneca - ancho / 2).clamp(0.0, 1 - ancho),
          arriba: (yCadera + alto * 0.1).clamp(0.0, 1 - alto),
          ancho: ancho,
          alto: alto,
          zona: ZonaCuerpo.mano,
          colocacionAproximada: aproximada,
        );
    }
  }
}
