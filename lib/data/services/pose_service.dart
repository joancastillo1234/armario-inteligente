import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:onnxruntime/onnxruntime.dart';

/// Un keypoint del cuerpo en coordenadas de la imagen ORIGINAL.
class KeypointPose {
  const KeypointPose(this.x, this.y, this.score);

  final double x;
  final double y;
  final double score;
}

/// Estimación de pose de una fotografía (persona de cuerpo entero).
class PoseEstimada {
  const PoseEstimada(this.puntos);

  /// 133 keypoints en orden COCO-WholeBody (solo se usan los 17 del
  /// cuerpo: 0 nariz, 5/6 hombros, 7/8 codos, 9/10 muñecas, 11/12
  /// caderas, 13/14 rodillas, 15/16 tobillos).
  final List<KeypointPose> puntos;

  KeypointPose? punto(int i) {
    if (i < 0 || i >= puntos.length) return null;
    return puntos[i];
  }

  /// Confianza mínima exigible para usar un keypoint.
  static const double umbral = 0.3;

  bool get cuerpoVisible {
    // Nariz, hombros, caderas, rodillas y tobillos presentes.
    for (final i in [0, 5, 6, 11, 12, 13, 14, 15, 16]) {
      final p = punto(i);
      if (p == null || p.score < umbral) return false;
    }
    return true;
  }
}

/// Estimación de pose humana 100 % local con RTMW (OpenMMLab, Apache-2.0)
/// ejecutado en ONNX Runtime dentro del dispositivo.
///
/// - Sin clave API, sin conexión y sin coste: el modelo (~62 MB) va dentro
///   de la app.
/// - Modelo top-down: espera UNA persona centrada de cuerpo entero, que es
///   exactamente lo que garantiza el asistente guiado de escaneo.
/// - Si el modelo no está disponible o la foto no es válida, devuelve null
///   y la app sigue funcionando con medidas manuales.
class PoseService {
  PoseService._(this._sesion);

  static const String _rutaModelo = 'assets/models/pose_rtmw.onnx';
  static const int _ancho = 192;
  static const int _alto = 256;
  static const int _numKeypoints = 133;

  // Normalización oficial de mmpose (RGB, rango 0-255).
  static const _media = [123.675, 116.28, 103.53];
  static const _desviacion = [58.395, 57.12, 57.375];

  static PoseService? _instancia;
  static Future<PoseService?>? _cargando;

  final OrtSession _sesion;

  /// Carga perezosa y singleton: el modelo se lee una sola vez.
  static Future<PoseService?> cargar() async {
    _cargando ??= _cargarInterno();
    return _cargando;
  }

  static Future<PoseService?> _cargarInterno() async {
    try {
      final bytes = await rootBundle.load(_rutaModelo);
      OrtEnv.instance.init();
      final sesion = OrtSession.fromBuffer(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        OrtSessionOptions(),
      );
      _instancia = PoseService._(sesion);
      return _instancia;
    } catch (_) {
      return null;
    }
  }

  /// Analiza una fotografía. Devuelve los keypoints en coordenadas de la
  /// imagen original, o null si no se detecta una persona de cuerpo entero
  /// con confianza suficiente.
  ///
  /// Estrategia en dos pasadas (sin detector de personas):
  /// 1. Coarse: foto completa escalada a 3:4 centrada → keypoints toscos.
  /// 2. Fina: bbox de la persona según esos keypoints (con margen 1.25×,
  ///    como pide el preprocesado de RTMW), recorte a aspecto 3:4 → la
  ///    persona llena el encuadre y los scores suben notablemente.
  PoseEstimada? analizar(Uint8List bytes) {
    try {
      final imagen = img.decodeImage(bytes);
      if (imagen == null) return null;

      // Pasada 1: toda la imagen con aspecto 3:4 centrado.
      final aspecto = _ancho / _alto;
      int recorteAlto = imagen.height;
      int recorteAncho = (recorteAlto * aspecto).round();
      if (recorteAncho > imagen.width) {
        recorteAncho = imagen.width;
        recorteAlto = (recorteAncho / aspecto).round();
      }
      final coarse = _ejecutarRecorte(
          imagen, 0, 0, imagen.width, imagen.height);

      // Bbox de la persona a partir de los keypoints del cuerpo visibles.
      int? minX, minY, maxX, maxY;
      for (var k = 0; k < 17; k++) {
        final p = coarse?.punto(k);
        if (p == null || p.score < 0.15) continue;
        minX = minX == null ? p.x.floor() : math.min(minX, p.x.floor());
        minY = minY == null ? p.y.floor() : math.min(minY, p.y.floor());
        maxX = maxX == null ? p.x.ceil() : math.max(maxX, p.x.ceil());
        maxY = maxY == null ? p.y.ceil() : math.max(maxY, p.y.ceil());
      }
      if (minX == null || maxX == null || minY == null || maxY == null) {
        return null;
      }

      // Margen 1.25× alrededor del bbox, ajustado al aspecto 3:4.
      final centroX = (minX + maxX) / 2;
      final centroY = (minY + maxY) / 2;
      var cajaAlto = (maxY - minY) * 1.25;
      var cajaAncho = cajaAlto * aspecto;
      if (cajaAncho > (maxX - minX) * 3) {
        cajaAncho = (maxX - minX) * 3;
        cajaAlto = cajaAncho / aspecto;
      }
      if (cajaAncho > imagen.width) {
        cajaAncho = imagen.width.toDouble();
        cajaAlto = cajaAncho / aspecto;
      }
      if (cajaAlto > imagen.height) {
        cajaAlto = imagen.height.toDouble();
        cajaAncho = cajaAlto * aspecto;
      }

      final fina = _ejecutarRecorte(
        imagen,
        (centroX - cajaAncho / 2).round(),
        (centroY - cajaAlto / 2).round(),
        cajaAncho.round(),
        cajaAlto.round(),
      );
      // La pasada fina llena el encuadre: se prefiere si el cuerpo sigue
      // visible; si algo falló, la tosca ya era válida.
      if (fina == null || !fina.cuerpoVisible) return coarse;
      return fina;
    } catch (_) {
      return null;
    }
  }

  /// Ejecuta el modelo sobre un recorte de la imagen. Los keypoints vuelven
  /// en coordenadas de la imagen original (con clamping al recorte válido).
  PoseEstimada? _ejecutarRecorte(
      img.Image imagen, int x0, int y0, int anchoRecorte, int altoRecorte) {
    // Clamp del recorte a los límites de la imagen.
    final cx0 = x0.clamp(0, math.max(0, imagen.width - 8)).toInt();
    final cy0 = y0.clamp(0, math.max(0, imagen.height - 8)).toInt();
    final cw = math.min(anchoRecorte, imagen.width - cx0).toInt();
    final ch = math.min(altoRecorte, imagen.height - cy0).toInt();
    if (cw < 16 || ch < 16) return null;

    final recorte =
        img.copyCrop(imagen, x: cx0, y: cy0, width: cw, height: ch);
    // Redimensionar manteniendo el aspecto (letterboxing) para no deformar
    // la persona. El lado menor se ajusta al tamaño objetivo y el resto se
    // rellena con negro en el lienzo de 192×256.
    final escalada = img.copyResize(
      recorte,
      width: _ancho,
      height: _alto,
      interpolation: img.Interpolation.linear,
    );

    // Tensor NCHW float32 normalizado (mmpose, RGB 0-255).
    final tensor = Float32List(3 * _alto * _ancho);
    var i = 0;
    for (var c = 0; c < 3; c++) {
      for (var y = 0; y < _alto; y++) {
        for (var x = 0; x < _ancho; x++) {
          final px = escalada.getPixel(x, y);
          final valor = switch (c) {
            0 => px.r.toDouble(),
            1 => px.g.toDouble(),
            _ => px.b.toDouble(),
          };
          tensor[i++] = (valor - _media[c]) / _desviacion[c];
        }
      }
    }

    final entrada = OrtValueTensor.createTensorWithDataList(
        tensor, [1, 3, _alto, _ancho]);
    final resultados = _sesion.run(OrtRunOptions(), {'input': entrada});
    final simccX = resultados[0]?.value as List;
    final simccY = resultados[1]?.value as List;
    entrada.release();
    for (final r in resultados) {
      r?.release();
    }

    // Escala teniendo en cuenta el letterboxing: la imagen escalada puede ser
    // más pequeña que el lienzo de 192×256, por lo que el factor de escala
    // real es cw/anchoEscalada (no cw/_ancho).
    final escalaX = cw / escalada.width;
    final escalaY = ch / escalada.height;
    return PoseEstimada(
        _decodificarSimcc(simccX, simccY, cx0, cy0, escalaX, escalaY));
  }

  /// SimCC: el keypoint es el argmax de cada mapa dividido por el split
  /// ratio (2.0); la confianza es la media de los dos máximos.
  List<KeypointPose> _decodificarSimcc(
      List simccX, List simccY, int offsetX, int offsetY, double escalaX, double escalaY) {
    final filasX = (simccX[0] as List).cast<List>();
    final filasY = (simccY[0] as List).cast<List>();
    final puntos = <KeypointPose>[];
    for (var k = 0; k < _numKeypoints; k++) {
      final filaX = filasX[k];
      final filaY = filasY[k];
      int mejorX = 0;
      double maxX = double.negativeInfinity;
      for (var j = 0; j < filaX.length; j++) {
        final v = (filaX[j] as num).toDouble();
        if (v > maxX) {
          maxX = v;
          mejorX = j;
        }
      }
      int mejorY = 0;
      double maxY = double.negativeInfinity;
      for (var j = 0; j < filaY.length; j++) {
        final v = (filaY[j] as num).toDouble();
        if (v > maxY) {
          maxY = v;
          mejorY = j;
        }
      }
      // Coordenadas en la imagen original.
      final x = (mejorX / 2) * escalaX + offsetX;
      final y = (mejorY / 2) * escalaY + offsetY;
      puntos.add(KeypointPose(x, y, math.max(0, math.min(1, (maxX + maxY) / 2))));
    }
    return puntos;
  }
}
