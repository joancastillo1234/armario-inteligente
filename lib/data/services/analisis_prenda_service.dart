import 'package:flutter/foundation.dart';

import '../../domain/models/enums.dart';
import 'atributos_locales.dart';
import 'clasificador_local.dart';
import 'image_service.dart';
import 'origen_atributo.dart';

export 'origen_atributo.dart';

/// Resultado completo del pipeline único de análisis de una fotografía.
///
/// Se construye una sola vez por fotografía y lo comparten la ficha y la
/// pantalla de importación: no hay dos pasadas de análisis duplicadas.
class ResultadoAnalisisPrenda {
  const ResultadoAnalisisPrenda({
    required this.colores,
    this.recorte,
    this.reconocimiento,
    this.nombreSugerido,
    this.atributos = const {},
    this.origenesAtributos = const {},
    this.confianzasAtributos = const {},
    this.tiempoAnalisis,
  });

  final AnalisisColores colores;

  /// Recorte de la prenda (píxeles ya recortados) sobre el que se ejecutó
  /// el clasificador; null si no se pudo separar del fondo.
  final Uint8List? recorte;

  final ResultadoAnalisisLocal? reconocimiento;

  /// Nombre compuesto SOLO con atributos de alta confianza, o null si no
  /// hay base suficiente (no se inventa ni se usa el nombre del archivo).
  final String? nombreSugerido;

  /// Atributos inferidos por reglas locales, listos para la ficha.
  final Map<String, Object> atributos;

  /// Origen independiente por atributo (detectado, estimado o regla).
  final Map<String, OrigenAtributo> origenesAtributos;

  /// Confianza independiente por atributo (0..1). Un atributo puede ser muy
  /// fiable y otro dudoso dentro del mismo análisis.
  final Map<String, double> confianzasAtributos;

  /// Medición de tiempos, para los diagnósticos de Ajustes.
  final Map<String, Duration>? tiempoAnalisis;

  /// La categoría detectada con mayor confianza, si la hay.
  Categoria? get categoria => switch (reconocimiento) {
        AnalisisLocalOk(:final categoria) => categoria,
        _ => null,
      };

  /// La subcategoría detectada, si el reconocimiento fue suficientemente
  /// fiable como para usarla en el nombre y en la ficha.
  String? get subcategoria => switch (reconocimiento) {
        AnalisisLocalOk(:final subcategoria, :final fiable) =>
          fiable ? subcategoria : null,
        _ => null,
      };

  /// Verdadero cuando el reconocimiento es una detección visual fiable.
  bool get deteccionFiable => switch (reconocimiento) {
        AnalisisLocalOk(:final fiable) => fiable,
        _ => false,
      };

  /// Confianza de la detección principal (0 si no hay detección).
  double get confianza => switch (reconocimiento) {
        AnalisisLocalOk(:final confianza) => confianza,
        _ => 0,
      };
}

/// Ejecuta el pipeline único de análisis de una fotografía de prenda.
///
/// Orden, siempre igual:
/// 1. Lectura de la imagen.
/// 2. Segmentación de la prenda frente al fondo + paleta (una sola pasada).
/// 3. Recorte de la prenda si se pudo separar.
/// 4. Clasificación CLIP local SOLO sobre el recorte.
/// 5. Atributos por reglas y nombre combinado (solo atributos fiables).
/// El trabajo pesado (segmentación, preprocesado, inferencia) se ejecuta en
/// aislados para no bloquear la interfaz.
class AnalisisPrendaService {
  AnalisisPrendaService(this.imageService);

  final ImageService imageService;

  Future<ResultadoAnalisisPrenda> analizar(Uint8List bytes) async {
    final reloj = Stopwatch()..start();
    final tiempos = <String, Duration>{};

    // 2. Segmentación + paleta, una sola vez.
    reloj.reset();
    final colores = await imageService.analizarColoresEnAislado(bytes);
    tiempos['paleta'] = reloj.elapsed;

    // 3. Recorte de la prenda.
    reloj.reset();
    Uint8List? recorte;
    if (colores.recto != null) {
      try {
        recorte = await imageService.recortarSegunRecto(bytes, colores.recto!);
      } catch (_) {
        // El recorte es opcional: si falla se clasifica la foto completa.
      }
    }
    tiempos['recorte'] = reloj.elapsed;

    // 4. Clasificación local sobre el recorte (o la foto entera).
    reloj.reset();
    ResultadoAnalisisLocal? reconocimiento;
    final clasificador = await ClasificadorLocal.cargar();
    if (clasificador != null) {
      reconocimiento = await clasificador.analizar(recorte ?? bytes);
      tiempos['clip'] = reloj.elapsed;
    }

    // 5. Nombre combinado y atributos por reglas.
    final nombreSugerido = _componerNombre(colores, reconocimiento);

    final categoria = switch (reconocimiento) {
      AnalisisLocalOk(:final categoria, :final fiable) =>
        fiable ? categoria : null,
      _ => null,
    };
    final subcategoria = switch (reconocimiento) {
      AnalisisLocalOk(:final subcategoria, :final fiable) =>
        fiable ? subcategoria : null,
      _ => null,
    };
    final atributos = categoria == null
        ? const <String, Object>{}
        : AtributosLocales.estimar(
            categoria: categoria,
            subcategoria: subcategoria ?? '',
            tieneColoresSecundarios: colores.$2.isNotEmpty,
          );

    // Origen y confianza INDEPENDIENTES por atributo: la categoría puede ser
    // una detección fiable mientras el material es solo una regla estimada.
    final origenes = <String, OrigenAtributo>{};
    final confianzas = <String, double>{};
    final ok = reconocimiento;
    if (ok is AnalisisLocalOk) {
      final origenTipo = ok.fiable
          ? OrigenAtributo.detectado
          : OrigenAtributo.estimado;
      origenes['categoria'] = origenTipo;
      confianzas['categoria'] = ok.confianza.clamp(0.0, 1.0);
      if (ok.subcategoria.trim().isNotEmpty) {
        origenes['subcategoria'] = origenTipo;
        confianzas['subcategoria'] = (ok.confianza - 0.05).clamp(0.0, 1.0);
      }
      if (nombreSugerido != null) {
        origenes['nombre'] = OrigenAtributo.detectado;
        confianzas['nombre'] = ok.confianza.clamp(0.0, 1.0);
      }
    }
    if (colores.paleta.isNotEmpty) {
      final principal = colores.paleta.first;
      final fiableColor = colores.fondoSeparado &&
          principal.confianza >= 0.5 &&
          principal.porcentaje >= 0.25;
      origenes['colorPrincipal'] =
          fiableColor ? OrigenAtributo.detectado : OrigenAtributo.estimado;
      confianzas['colorPrincipal'] = (principal.confianza *
              (0.55 + 0.45 * principal.porcentaje))
          .clamp(0.0, 1.0);
      if (colores.paleta.length > 1) {
        origenes['coloresSecundarios'] = colores.fondoSeparado
            ? OrigenAtributo.detectado
            : OrigenAtributo.estimado;
        confianzas['coloresSecundarios'] = colores.paleta[1]
            .confianza
            .clamp(0.0, 1.0);
      }
    }
    final confReglas = AtributosLocales.confianzas(
      categoria: categoria,
      subcategoria: subcategoria ?? '',
    );
    for (final clave in atributos.keys) {
      origenes[clave] = OrigenAtributo.regla;
      confianzas[clave] = confReglas[clave] ?? 0.5;
    }

    tiempos['atributos'] = reloj.elapsed;

    return ResultadoAnalisisPrenda(
      colores: colores,
      recorte: recorte,
      reconocimiento: reconocimiento,
      nombreSugerido: nombreSugerido,
      atributos: atributos,
      origenesAtributos: origenes,
      confianzasAtributos: confianzas,
      tiempoAnalisis: tiempos,
    );
  }

  /// Combina SOLO atributos de alta confianza: la subcategoría solo cuando
  /// el clasificador es fiable (confianza + margen), y el color solo cuando
  /// la paleta lo presenta con presencia y confianza razonables.
  ///
  /// Nunca usa el nombre del archivo, ni «Prenda»/«Imagen 123», ni material
  /// o marca inventados. Devuelve null cuando no hay base suficiente.
  String? _componerNombre(AnalisisColores colores, ResultadoAnalisisLocal? r) {
    final ok = r;
    if (ok is! AnalisisLocalOk) return null;
    return componerNombrePrenda(
      subcategoria: ok.subcategoria,
      confianza: ok.confianza,
      margen: ok.margen,
      paleta: colores.paleta,
    );
  }
}

/// Combina el nombre de una prenda SOLO con atributos de alta confianza.
///
/// Reglas:
/// - La subcategoría entra solo con detección fiable (confianza + margen).
/// - El color entra solo si la paleta lo presenta con presencia y
///   confianza razonables.
/// - Nunca se usa el nombre del archivo, ni «Prenda»/«Imagen 123», ni
///   material o marca inventados.
/// Devuelve null cuando no hay base suficiente.
String? componerNombrePrenda({
  required String subcategoria,
  required double confianza,
  required double margen,
  required List<MuestraColor> paleta,
}) {
  final fiable = confianza >= ClasificadorLocal.umbralFiable && margen >= 0.05;
  if (!fiable) return null;

  final base = _nombreLegiblePublico(subcategoria);
  if (base == null) return null;

  final principal = paleta.isNotEmpty ? paleta.first : null;
  final colorFiable = principal != null &&
      principal.confianza >= 0.5 &&
      principal.porcentaje >= 0.25;
  if (!colorFiable) return _capitalizarPublico(base);

  final nombreColor = principal.nombre.toLowerCase();
  if (nombreColor.isEmpty) return _capitalizarPublico(base);
  return '${_capitalizarPublico(base)} $nombreColor';
}

/// Acepta solo nombres con letras (nunca hashes, UUIDs ni basura).
String? _nombreLegiblePublico(String s) {
  final limpio = s.trim();
  if (limpio.isEmpty) return null;
  if (!RegExp(r'[a-záéíóúñ]', caseSensitive: false).hasMatch(limpio)) {
    return null;
  }
  // Nunca «Imagen 123», «img_42» ni «Prenda» como nombre compuesto.
  final normalizado = limpio.toLowerCase().replaceAll(RegExp(r'[\s_]+'), ' ');
  if (RegExp(r'^(imagen|img)\s*\d+').hasMatch(normalizado)) return null;
  if (normalizado == 'prenda' || normalizado == 'imagen') return null;
  // Hashes crudos: solo hex (8+), o «Scaled <hex>» de salidas internas.
  if (RegExp(r'^scaled\s+[0-9a-f]+(\s+[0-9a-f]+)*$',
      caseSensitive: false).hasMatch(normalizado)) {
    return null;
  }
  final soloHex = limpio.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
  if (soloHex.length >= 8 && soloHex.length == limpio.length) return null;
  return limpio;
}

String _capitalizarPublico(String s) =>
    s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

/// Carga la imagen desde una ruta y la analiza con el pipeline único.
Future<ResultadoAnalisisPrenda?> analizarPrendaDeArchivo(
  String ruta, {
  required ImageService imageService,
  bool avisarLog = true,
}) async {
  try {
    final bytes = await imageService.leerBytes(ruta);
    return await AnalisisPrendaService(imageService).analizar(bytes);
  } catch (e) {
    if (avisarLog) {
      debugPrint('AnalisisPrendaService: no se pudo analizar $ruta: $e');
    }
    return null;
  }
}
