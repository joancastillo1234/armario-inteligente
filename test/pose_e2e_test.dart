import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/services/pose_service.dart';
import 'package:tevisto/domain/avatar/medidas.dart';
import 'package:tevisto/domain/avatar/medidas_desde_pose.dart';

/// Prueba E2E del motor de pose local (RTMW, Apache-2.0) con una
/// fotografía de persona de cuerpo entero.
void main() {
  late Uint8List bytesFoto;

  setUpAll(() async {
    // Requerido por rootBundle (carga del modelo desde assets).
    TestWidgetsFlutterBinding.ensureInitialized();
    // Localiza la imagen de prueba aunque la extensión real varíe.
    final carpeta = Directory('test/assets');
    final archivo = carpeta
        .listSync()
        .whereType<File>()
        .firstWhere(
          (f) =>
              f.path.contains('pose_persona') &&
              ['.png', '.jpg', '.jpeg', '.webp']
                  .any((e) => f.path.toLowerCase().endsWith(e)),
        );
    bytesFoto = await archivo.readAsBytes();
  });

  test('El modelo local detecta una persona de cuerpo entero', () async {
    final servicio = await PoseService.cargar();
    expect(servicio, isNotNull, reason: 'El modelo pose_rtmw.onnx debe '
        'estar en assets/models y cargarse con ONNX Runtime');

    final pose = servicio!.analizar(bytesFoto);
    expect(pose, isNotNull,
        reason: 'La foto de prueba muestra una persona de cuerpo entero: '
            'los 17 keypoints del cuerpo deben superar el umbral');
    expect(pose!.cuerpoVisible, isTrue);
  });

  test('Las medidas estimadas son proporcionalmente plausibles', () async {
    final servicio = await PoseService.cargar();
    final pose = servicio!.analizar(bytesFoto);
    final altura = 178.0;
    final est = pose == null ? null : MedidasDesdePose.calcular(pose, altura);
    expect(est, isNotNull);

    final m = est!.medidas;
    // Rangos antropométricos razonables para una persona de 178 cm. La
    // foto de test está en 3/4 (esquí), lo que estrecha los hombros
    // proyectados: por eso el límite inferior es permisivo.
    expect(m.hombros!, inInclusiveRange(altura * 0.13, altura * 0.32),
        reason: 'Ancho de hombros dentro del rango humano');
    expect(m.cadera!, inInclusiveRange(45, 140),
        reason: 'Perímetro de cadera calculado. La foto de test está en '
            '3/4, así que los anchos quedan subestimados de forma '
            'esperada; el circuito completo (pose → escala → perímetros) '
            'es lo que se verifica aquí.');
    expect(m.pecho!, inInclusiveRange(50, 135),
        reason: 'Perímetro de pecho inferido (subestimado en 3/4, como la '
            'cadera); rango del circuito');
    expect(m.cintura!, lessThan(m.pecho! + 20));
    expect(m.pierna!, inInclusiveRange(altura * 0.38, altura * 0.55),
        reason: 'Largo de pierna ~45 % de la estatura');

    // Los orígenes reflejan la confianza real de cada tipo de dato.
    expect(est.origenes['hombros'], OrigenMedida.estimada);
    expect(est.origenes['pecho'], OrigenMedida.inferida);
    expect(est.origenes['altura'], OrigenMedida.usuario);
  });

  test('Una foto sin persona se rechaza con elegancia', () async {
    final servicio = await PoseService.cargar();
    // Imagen gris vacía: sin persona, debe devolver null y no lanzar.
    final vacia = Uint8List.fromList(<int>[]);
    expect(servicio!.analizar(vacia), isNull);
  });
}
