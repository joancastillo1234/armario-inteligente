import 'dart:math' as math;

import '../../data/services/pose_service.dart' show PoseEstimada;
import 'medidas.dart';

/// Resultado de estimar medidas desde una foto frontal.
class EstimacionDesdePose {
  const EstimacionDesdePose(this.medidas, this.origenes, this.notas);

  final MedidasCorporales medidas;
  final Map<String, OrigenMedida> origenes;

  /// Explicaciones legibles de cómo se estimó cada dato.
  final List<String> notas;
}

/// Calcula medidas corporales orientativas desde los keypoints de UNA
/// fotografía frontal de cuerpo entero.
///
/// Método (explicable, sin magia):
/// 1. La escala px→cm se fija con la distancia hombros→tobillos, que
///    corresponde a ~77,9 % de la estatura en la población adulta
///    (hombro ~81,8 % del suelo, tobillo ~3,9 %).
/// 2. Anchuras directas: hombros (biacromial), cadera (entre articulaciones),
///    largo de pierna (cintura→tobillo) y largo de brazo (hombro→muñeca).
/// 3. Perímetros (pecho, cintura, cadera): NO se miden de frente; se
///    INFIEREN con razones antropométricas medias (perímetro ≈ 2,2×ancho
///    de hombros en pecho; 2,75×ancho en cadera). Por eso su origen es
///    «inferida» y la interfaz deja corregirlos.
/// 4. Plausibilidad: si alguna proporción queda fuera del rango humano
///    razonable, la estimación se rechaza y se pide repetir la foto.
class MedidasDesdePose {
  /// Proporciones de validación (fracciones de la estatura).
  static const double _hombroNivel = 0.818;
  static const double _tobilloNivel = 0.039;
  static const double _cinturaNivel = 0.60;

  static EstimacionDesdePose? calcular(
      PoseEstimada pose, double alturaCm) {
    if (alturaCm < 100 || alturaCm > 250) return null;

    double? dist(int a, int b) {
      final pa = pose.punto(a);
      final pb = pose.punto(b);
      if (pa == null || pb == null) return null;
      return math.sqrt(math.pow(pa.x - pb.x, 2) + math.pow(pa.y - pb.y, 2));
    }

    // Punto medio vertical de dos keypoints.
    double? medioY(int a, int b) {
      final pa = pose.punto(a);
      final pb = pose.punto(b);
      if (pa == null || pb == null) return null;
      return (pa.y + pb.y) / 2;
    }

    final dHombrosPx = dist(5, 6);
    final dTobillosHombrosPx = _distVerticalHombrosTobillos(pose);
    final dCaderaPx = dist(11, 12);
    final yCadera = medioY(11, 12);
    final yHombros = medioY(5, 6);
    if (dHombrosPx == null ||
        dTobillosHombrosPx == null ||
        dCaderaPx == null ||
        yCadera == null ||
        yHombros == null) {
      return null;
    }

    // Escala px → cm: hombros→tobillos ≈ 77,9 % de la estatura.
    final fraccion = _hombroNivel - _tobilloNivel;
    final pxPorCm = dTobillosHombrosPx / (fraccion * alturaCm);
    if (pxPorCm <= 0) return null;

    final hombrosCm = dHombrosPx / pxPorCm;
    final caderaAnchoCm = dCaderaPx / pxPorCm;

    // Validación de plausibilidad. El límite inferior es permisivo para
    // aceptar giros moderados del torso (3/4) que estrechan la proyección.
    if (hombrosCm < alturaCm * 0.13 || hombrosCm > alturaCm * 0.35) return null;
    if (caderaAnchoCm < alturaCm * 0.09 || caderaAnchoCm > alturaCm * 0.28) {
      return null;
    }

    // Largo de pierna: cintura (~60 % de la estatura) → tobillos.
    final yTobillos = (medioY(15, 16) ?? yCadera + (yCadera - yHombros));
    final nivelCinturaPx =
        yHombros + (yCadera - yHombros) * ((_hombroNivel - _cinturaNivel) / 0.22);
    final piernaCm = (yTobillos - nivelCinturaPx).abs() / pxPorCm;

    // Manga: media de los dos brazos (hombro → muñeca).
    double? mangaIzq;
    double? mangaDer;
    final mi = dist(5, 9);
    final md = dist(6, 10);
    if (mi != null) mangaIzq = mi / pxPorCm;
    if (md != null) mangaDer = md / pxPorCm;
    final mangaCm = (mangaIzq != null && mangaDer != null)
        ? (mangaIzq + mangaDer) / 2
        : (mangaIzq ?? mangaDer);

    // Perímetros inferidos con razones antropométricas medias. El ancho
    // de cadera medido es entre ARTICULACIONES (no el contorno), por lo
    // que la razón perímetro/ancho es mayor que la del contorno.
    final pechoCm = hombrosCm * 2.2;
    final caderaCm = caderaAnchoCm * 3.1;
    final cinturaCm = caderaCm * 0.85;

    final notas = <String>[
      'Escala fijada con hombros→tobillos (77,9 % de tu estatura '
          'conocida): $alturaCm cm.',
      'Hombros y ancho de cadera: medidos directamente en la foto.',
      'Pierna y manga: largos directos desde las articulaciones.',
      'Pecho, cintura y cadera: inferidos con razones medias del cuerpo '
          'humano. Corrígelos si conoces tus medidas reales.',
    ];

    final medidas = MedidasCorporales(
      altura: alturaCm,
      hombros: _redondear(hombrosCm),
      cadera: _redondear(caderaCm),
      cintura: _redondear(cinturaCm),
      pecho: _redondear(pechoCm),
      pierna: _redondear(piernaCm),
      manga: mangaCm == null ? null : _redondear(mangaCm),
    );

    final origenes = <String, OrigenMedida>{
      'altura': OrigenMedida.usuario,
      'hombros': OrigenMedida.estimada,
      'pierna': OrigenMedida.estimada,
      'manga': OrigenMedida.estimada,
      'pecho': OrigenMedida.inferida,
      'cintura': OrigenMedida.inferida,
      'cadera': OrigenMedida.inferida,
    };

    return EstimacionDesdePose(medidas, origenes, notas);
  }

  static double _redondear(double v) => (v * 10).roundToDouble() / 10;

  /// Distancia vertical media entre hombros y tobillos (px).
  static double? _distVerticalHombrosTobillos(PoseEstimada pose) {
    final p5 = pose.punto(5);
    final p6 = pose.punto(6);
    final p15 = pose.punto(15);
    final p16 = pose.punto(16);
    if (p5 == null || p6 == null || p15 == null || p16 == null) return null;
    final yHombros = (p5.y + p6.y) / 2;
    final yTobillos = (p15.y + p16.y) / 2;
    final d = (yTobillos - yHombros).abs();
    if (d < 10) return null; // foto absurda (persona no visible)
    return d;
  }
}
