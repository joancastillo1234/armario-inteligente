import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:onnxruntime/onnxruntime.dart';

import '../../domain/models/enums.dart';
import 'reconocimiento_service.dart';

/// Identidad y estado del modelo local.
///
/// Los datos se obtuvieron inspeccionando el propio archivo ONNX (no el
/// nombre del archivo): arquitectura, entradas, salidas, tamaño y hash.
class InfoModeloLocal {
  const InfoModeloLocal({
    required this.id,
    required this.nombre,
    required this.arquitectura,
    required this.licencia,
    required this.origen,
    required this.bytes,
    required this.sha256,
    required this.entrada,
    required this.salida,
    required this.cuantizacion,
  });

  final String id;
  final String nombre;
  final String arquitectura;
  final String licencia;
  final String origen;
  final int bytes;
  final String sha256;
  final String entrada;
  final String salida;
  final String cuantizacion;

  String get tamanoLegible {
    final mb = bytes / (1024 * 1024);
    return '${mb.toStringAsFixed(1)} MB';
  }
}

/// Estados posibles del motor de visión local.
enum EstadoMotorLocal { noIniciado, cargando, listo, error }

/// Diagnóstico real del motor: ejecuta una inferencia sintética y comprueba
/// que el grafo produce un vector del tamaño y norma esperados.
class DiagnosticoMotorLocal {
  const DiagnosticoMotorLocal({
    required this.ok,
    required this.mensaje,
    required this.latencia,
    required this.dimensionSalida,
    required this.norma,
    required this.momento,
  });

  final bool ok;
  final String mensaje;
  final Duration latencia;
  final int dimensionSalida;
  final double norma;
  final DateTime momento;
}

/// Resumen del último análisis ejecutado, para mostrarlo en Ajustes.
class UltimoAnalisisLocal {
  const UltimoAnalisisLocal({
    required this.momento,
    required this.resultado,
    required this.confianza,
    required this.latencia,
  });

  final DateTime momento;
  final String resultado;
  final double? confianza;
  final Duration latencia;
}

/// Tipos de fallo del análisis local. No se ocultan: la interfaz los muestra
/// y permite reintentar cuando tiene sentido.
enum TipoErrorAnalisis {
  modeloNoDisponible,
  modeloNoInicializado,
  imagenIlegible,
  inferenciaFallida,
}

/// Resultado tipado del análisis. Nunca se devuelve `null` para "algo falló".
sealed class ResultadoAnalisisLocal {
  const ResultadoAnalisisLocal();
}

/// Coincidencia visual con confianza suficiente.
class AnalisisLocalOk extends ResultadoAnalisisLocal {
  const AnalisisLocalOk({
    required this.categoria,
    required this.subcategoria,
    required this.nombre,
    required this.confianza,
    required this.alternativas,
    required this.latencia,
    this.margen = 1,
    this.refinada = false,
  });

  final Categoria categoria;
  final String subcategoria;
  final String nombre;
  final double confianza;

  /// Diferencia de probabilidad con la segunda hipótesis. Una probabilidad
  /// alta pero empatada con otra etiqueta no es una detección fiable.
  final double margen;
  final List<HipotesisPrenda> alternativas;
  final Duration latencia;

  /// Verdadero cuando la segunda pasada (recorte reforzado) cambió o
  /// confirmó la hipótesis: la interfaz puede explicar que el análisis
  /// dedicó más esfuerzo a esta imagen.
  final bool refinada;

  /// La sugerencia es una detección visual del modelo (origen A).
  bool get esDeteccionVisual => true;

  /// Dos hipótesis casi empatadas: la interfaz debe presentarlas como
  /// alternativas y nunca como certeza.
  bool get ambiguo => margen < 0.12;

  /// Verdadero cuando hay confianza y además ventaja clara sobre la
  /// alternativa; solo entonces la interfaz la presenta como «detectado».
  bool get fiable =>
      confianza >= ClasificadorLocal.umbralFiable && margen >= 0.12;
}

/// El modelo ejecutó correctamente pero ninguna clase supera el umbral.
class AnalisisLocalSinCoincidencia extends ResultadoAnalisisLocal {
  const AnalisisLocalSinCoincidencia({
    required this.confianzaMaxima,
    required this.alternativas,
    required this.latencia,
  });

  final double confianzaMaxima;
  final List<HipotesisPrenda> alternativas;
  final Duration latencia;
}

/// Fallo real y explicable del análisis.
class AnalisisLocalError extends ResultadoAnalisisLocal {
  const AnalisisLocalError({
    required this.tipo,
    required this.mensaje,
    this.detalle,
    this.reintentable = true,
  });

  final TipoErrorAnalisis tipo;
  final String mensaje;
  final String? detalle;
  final bool reintentable;
}

/// Clasificador de prendas 100% local (CLIP ViT-B/32, ONNX int8).
///
/// El codificador de texto NO se ejecuta en el móvil: las incrustaciones de
/// las 25 etiquetas de prenda se calcularon al empaquetar la app y viajan en
/// `clip_prendas_etiquetas.json`. En el dispositivo solo se ejecuta el
/// codificador de imagen y un producto escalar.
///
/// Licencia: OpenAI CLIP (MIT). Pesos originales `openai/clip-vit-base-patch32`.
class ClasificadorLocal {
  ClasificadorLocal._(this._sesion, this._etiquetas);

  static const String _rutaModelo = 'assets/models/clip_prendas.onnx';
  static const String _rutaEtiquetas = 'assets/models/clip_prendas_etiquetas.json';
  static const int _lado = 224;
  static const double _escalaLogits = 100.0;

  /// Umbral para aceptar una sugerencia como fiable. Por debajo se ofrece
  /// como hipótesis y, si es muy baja, se pide confirmación manual.
  static const double umbralFiable = 0.35;
  static const double umbralMinimo = 0.15;

  static const InfoModeloLocal info = InfoModeloLocal(
    id: 'openai/clip-vit-base-patch32',
    nombre: 'CLIP ViT-B/32 · prendas',
    arquitectura: 'Vision Transformer B/32 + proyección 512',
    licencia: 'MIT (OpenAI CLIP)',
    origen: 'https://huggingface.co/openai/clip-vit-base-patch32',
    bytes: 88548867,
    sha256: '003af4cd4ccddb99d9bf382a93a72b70aae8b23ca78d3a53d9ec1e4dc4f97888',
    entrada: 'pixel_values [1, 3, 224, 224] float32 (NCHW)',
    salida: 'embedding [1, 512] float32 (L2-normalizado)',
    cuantizacion: 'int8 dinámica (QUInt8, sin per-channel)',
  );

  static ClasificadorLocal? _instancia;
  static Future<ClasificadorLocal?>? _cargando;
  static EstadoMotorLocal _estado = EstadoMotorLocal.noIniciado;
  static String? _mensajeEstado;
  static DateTime? _ultimaInicializacion;
  static DiagnosticoMotorLocal? _diagnostico;
  static UltimoAnalisisLocal? _ultimoAnalisis;
  static int _analisisTotales = 0;
  static int _msAcumulados = 0;

  final OrtSession _sesion;
  final List<EtiquetaPrenda> _etiquetas;

  static EstadoMotorLocal get estado => _estado;
  static String? get mensajeEstado => _mensajeEstado;
  static DateTime? get ultimaInicializacion => _ultimaInicializacion;
  static DiagnosticoMotorLocal? get diagnostico => _diagnostico;
  static UltimoAnalisisLocal? get ultimoAnalisis => _ultimoAnalisis;
  static int get analisisTotales => _analisisTotales;
  static Duration? get latenciaMedia => _analisisTotales == 0
      ? null
      : Duration(milliseconds: _msAcumulados ~/ _analisisTotales);
  static bool get listo => _estado == EstadoMotorLocal.listo && _instancia != null;

  /// Carga perezosa y singleton. Devuelve `null` si el modelo no pudo
  /// cargarse; en ese caso [estado] y [mensajeEstado] explican el motivo.
  static Future<ClasificadorLocal?> cargar() async {
    _cargando ??= _cargarInterno();
    return _cargando;
  }

  static Future<ClasificadorLocal?> _cargarInterno() async {
    _estado = EstadoMotorLocal.cargando;
    _mensajeEstado = 'Cargando modelo local…';
    try {
      final bytes = await rootBundle.load(_rutaModelo);
      final etiquetasBrutas = await rootBundle.loadString(_rutaEtiquetas);
      final json = jsonDecode(etiquetasBrutas) as Map<String, dynamic>;
      final etiquetas = (json['etiquetas'] as List)
          .map((e) => EtiquetaPrenda.desdeJson(e as Map<String, dynamic>))
          .toList(growable: false);

      OrtEnv.instance.init();
      final sesion = OrtSession.fromBuffer(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        OrtSessionOptions(),
      );

      // Verificación real: una inferencia de calentamiento demuestra que el
      // grafo se ejecuta y produce un vector del tamaño esperado. No basta
      // con registrar la ruta del archivo.
      final instancia = ClasificadorLocal._(sesion, etiquetas);
      final diagnostico = await instancia._diagnosticar();
      if (!diagnostico.ok) {
        sesion.release();
        throw StateError(diagnostico.mensaje);
      }

      _instancia = instancia;
      _diagnostico = diagnostico;
      _estado = EstadoMotorLocal.listo;
      _mensajeEstado = 'Modelo cargado y verificado';
      _ultimaInicializacion = DateTime.now();
      return instancia;
    } catch (e) {
      _estado = EstadoMotorLocal.error;
      _mensajeEstado = 'No se pudo cargar el modelo: $e';
      _diagnostico = DiagnosticoMotorLocal(
        ok: false,
        mensaje: '$e',
        latencia: Duration.zero,
        dimensionSalida: 0,
        norma: 0,
        momento: DateTime.now(),
      );
      _cargando = null;
      return null;
    }
  }

  /// Reejecuta el diagnóstico sobre el motor ya cargado (o lo carga si aún
  /// no estaba). Devuelve siempre un resultado, nunca `null` silencioso.
  static Future<DiagnosticoMotorLocal> verificar() async {
    if (_instancia == null) {
      await cargar();
    }
    final instancia = _instancia;
    if (instancia == null) {
      final fallo = DiagnosticoMotorLocal(
        ok: false,
        mensaje: _mensajeEstado ?? 'El motor no está disponible.',
        latencia: Duration.zero,
        dimensionSalida: 0,
        norma: 0,
        momento: DateTime.now(),
      );
      _diagnostico = fallo;
      return fallo;
    }
    final resultado = await instancia._diagnosticar();
    _diagnostico = resultado;
    _estado = resultado.ok ? EstadoMotorLocal.listo : EstadoMotorLocal.error;
    _mensajeEstado =
        resultado.ok ? 'Modelo verificado' : resultado.mensaje;
    return resultado;
  }

  /// Ejecuta una inferencia sintética determinista y valida la salida.
  /// Se ejecuta en un isolate para no bloquear la interfaz.
  Future<DiagnosticoMotorLocal> _diagnosticar() async {
    final reloj = Stopwatch()..start();
    try {
      final datos = Float32List(3 * _lado * _lado);
      // Patrón determinista (no ceros) para ejercitar el grafo con valores
      // dentro del rango normalizado de CLIP.
      for (var i = 0; i < datos.length; i++) {
        datos[i] = ((i * 37) % 101 - 50) / 50.0 * 2.0;
      }
      final vector = await _ejecutarEnAislado(datos);
      if (vector.length != 512) {
        return _diagnosticoFallo(
            'Salida inesperada: ${vector.length} valores (se esperaban 512)',
            reloj);
      }
      var suma = 0.0;
      for (final v in vector) {
        if (!v.isFinite) {
          return _diagnosticoFallo('La salida contiene valores no finitos',
              reloj);
        }
        suma += v * v;
      }
      final norma = math.sqrt(suma);
      if (norma <= 0) {
        return _diagnosticoFallo('El vector de salida está vacío', reloj);
      }
      reloj.stop();
      return DiagnosticoMotorLocal(
        ok: true,
        mensaje: 'Inferencia correcta: 512 dimensiones, '
            'norma ${norma.toStringAsFixed(3)}',
        latencia: reloj.elapsed,
        dimensionSalida: vector.length,
        norma: norma,
        momento: DateTime.now(),
      );
    } catch (e) {
      return _diagnosticoFallo('$e', reloj);
    }
  }

  /// Ejecuta el grafo en un isolate de un solo uso para no bloquear la
  /// interfaz durante la inferencia. El puntero de la sesión es válido en
  /// cualquier isolate del mismo proceso; los datos se copian.
  Future<Float32List> _ejecutarEnAislado(Float32List datos) {
    final direccion = _sesion.address;
    final nombreEntrada = _sesion.inputNames.first;
    const lado = _lado;
    return Isolate.run(() {
      final sesion = OrtSession.fromAddress(direccion);
      final opciones = OrtRunOptions();
      final entrada =
          OrtValueTensor.createTensorWithDataList(datos, [1, 3, lado, lado]);
      final resultados = sesion.run(
        opciones,
        {nombreEntrada: entrada},
      );
      try {
        if (resultados.isEmpty || resultados.first == null) {
          throw StateError('El modelo no devolvió ninguna salida');
        }
        final plano = _aplanarSalida(resultados.first!.value);
        if (plano == null) {
          throw StateError('La salida del modelo no es numérica');
        }
        return Float32List.fromList(plano);
      } finally {
        opciones.release();
        entrada.release();
        for (final r in resultados) {
          r?.release();
        }
      }
    });
  }

  DiagnosticoMotorLocal _diagnosticoFallo(String mensaje, Stopwatch reloj) {
    reloj.stop();
    return DiagnosticoMotorLocal(
      ok: false,
      mensaje: mensaje,
      latencia: reloj.elapsed,
      dimensionSalida: 0,
      norma: 0,
      momento: DateTime.now(),
    );
  }

  /// Analiza una fotografía. Devuelve siempre un resultado tipado y registra
  /// el resumen para los diagnósticos de Ajustes.
  Future<ResultadoAnalisisLocal> analizar(Uint8List bytes) async {
    final reloj = Stopwatch()..start();
    final resultado = await _analizarInterno(bytes);
    reloj.stop();
    _analisisTotales++;
    _msAcumulados += reloj.elapsedMilliseconds;
    _ultimoAnalisis = switch (resultado) {
      AnalisisLocalOk ok => UltimoAnalisisLocal(
          momento: DateTime.now(),
          resultado: ok.subcategoria,
          confianza: ok.confianza,
          latencia: ok.latencia,
        ),
      AnalisisLocalSinCoincidencia sin => UltimoAnalisisLocal(
          momento: DateTime.now(),
          resultado: 'sin coincidencia',
          confianza: sin.confianzaMaxima,
          latencia: sin.latencia,
        ),
      AnalisisLocalError error => UltimoAnalisisLocal(
          momento: DateTime.now(),
          resultado: 'error: ${error.tipo.name}',
          confianza: null,
          latencia: reloj.elapsed,
        ),
    };
    return resultado;
  }

  Future<ResultadoAnalisisLocal> _analizarInterno(Uint8List bytes) async {
    final reloj = Stopwatch()..start();
    List<double>? probabilidades;
    List<double>? embedding;
    var refinada = false;
    try {
      embedding = await _incrustar(bytes);
      if (embedding == null) {
        return const AnalisisLocalError(
          tipo: TipoErrorAnalisis.imagenIlegible,
          mensaje: 'No se pudo leer la imagen.',
          reintentable: false,
        );
      }
      probabilidades = _puntuar(embedding);

      // Segunda pasada SOLO cuando la primera queda dudosa: recorte
      // central + encuadre completo + parte superior, promediados. En
      // fotos claras no gasta cómputo extra; en fotos ambiguas recupera
      // prendas que el recorte central dejaba fuera.
      final orden = List<int>.generate(probabilidades.length, (i) => i)
        ..sort((a, b) => probabilidades![b].compareTo(probabilidades[a]));
      final margen = probabilidades.length > 1
          ? probabilidades[orden[0]] - probabilidades[orden[1]]
          : 1.0;
      if (probabilidades[orden[0]] < 0.55 || margen < 0.12) {
        final reforzado = await _incrustarRefinado(bytes, embedding);
        if (reforzado != null) {
          final probabilidadesRefinadas = _puntuar(reforzado);
          final mejorOriginal = probabilidades[orden[0]];
          final ordenRefinado =
              List<int>.generate(probabilidadesRefinadas.length, (i) => i)
                ..sort((a, b) =>
                    probabilidadesRefinadas[b]
                        .compareTo(probabilidadesRefinadas[a]));
          // Se acepta el análisis reforzado si no pierde confianza de
          // forma apreciable: así evita empeorar fotos que ya estaban
          // bien identificadas.
          if (probabilidadesRefinadas[ordenRefinado[0]] >=
              mejorOriginal - 0.02) {
            probabilidades = probabilidadesRefinadas;
            embedding = reforzado;
            refinada = true;
          }
        }
      }
    } catch (e) {
      return AnalisisLocalError(
        tipo: TipoErrorAnalisis.inferenciaFallida,
        mensaje: 'El modelo local no pudo completar el análisis.',
        detalle: '$e',
      );
    } finally {
      reloj.stop();
    }

    final orden = List<int>.generate(probabilidades.length, (i) => i)
      ..sort((a, b) => probabilidades![b].compareTo(probabilidades[a]));

    final alternativas = <HipotesisPrenda>[];
    final vistos = <String>{};
    for (final i in orden.take(10)) {
      final etiqueta = _etiquetas[i];
      if (vistos.contains(etiqueta.subcategoria)) continue;
      vistos.add(etiqueta.subcategoria);
      alternativas.add(
        HipotesisPrenda(
          etiqueta.categoria,
          etiqueta.subcategoria,
          probabilidades[i],
        ),
      );
      if (alternativas.length >= 3) break;
    }

    final mejor = alternativas.isEmpty ? null : alternativas.first;
    if (mejor == null || mejor.probabilidad < umbralMinimo) {
      return AnalisisLocalSinCoincidencia(
        confianzaMaxima: mejor?.probabilidad ?? 0,
        alternativas: alternativas,
        latencia: reloj.elapsed,
      );
    }

    return AnalisisLocalOk(
      categoria: mejor.categoria,
      subcategoria: mejor.subcategoria,
      nombre: _capitalizar(mejor.subcategoria),
      confianza: mejor.probabilidad,
      margen: alternativas.length > 1
          ? mejor.probabilidad - alternativas[1].probabilidad
          : mejor.probabilidad,
      alternativas: alternativas,
      latencia: reloj.elapsed,
      refinada: refinada,
    );
  }

  /// Preprocesa la imagen como CLIP: lado corto a 224, recorte central y
  /// normalización por media/desviación de CLIP en NCHW.
  ///
  /// El decodificado y el reescalado son la parte más costosa después de la
  /// inferencia, así que se ejecutan en un isolate para no bloquear la
  /// interfaz en teléfonos modestos.
  Future<List<double>?> _incrustar(Uint8List bytes) async {
    final datos = await Isolate.run(() => _tensorClip(bytes));
    if (datos == null) return null;
    return _ejecutarEnAislado(datos);
  }

  /// Segunda pasada de refuerzo: promedia la incrustación del recorte
  /// central con la del encuadre completo y la de la franja superior de la
  /// foto (donde suele quedar la prenda cuando el recorte central la
  /// corta). Cada incrustación se normaliza antes de mezclar.
  Future<List<double>?> _incrustarRefinado(
    Uint8List bytes,
    List<double> central,
  ) async {
    final tensores = await Isolate.run(() => _tensoresClipRefuerzo(bytes));
    if (tensores == null) return null;

    final pesos = [0.5, 0.25, 0.25];
    final partes = <List<double>>[central];
    for (final tensor in tensores) {
      partes.add(await _ejecutarEnAislado(tensor));
    }

    final suma = List<double>.filled(partes.first.length, 0);
    for (var i = 0; i < partes.length && i < pesos.length; i++) {
      final norma = math.sqrt(partes[i].fold<double>(0, (a, b) => a + b * b));
      if (norma == 0) continue;
      for (var j = 0; j < suma.length; j++) {
        suma[j] += pesos[i] * partes[i][j] / norma;
      }
    }
    return suma;
  }

  /// Similitud coseno entre la imagen y las incrustaciones de texto
  /// precalculadas, convertida en probabilidades.
  List<double> _puntuar(List<double> embedding) {
    final norma = math.sqrt(
      embedding.fold<double>(0, (a, b) => a + b * b),
    );
    if (norma == 0) throw StateError('Embedding vacío');
    final normalizado = embedding.map((v) => v / norma).toList(growable: false);

    final logits = List<double>.generate(_etiquetas.length, (i) {
      final vector = _etiquetas[i].embedding;
      var punto = 0.0;
      for (var j = 0; j < vector.length; j++) {
        punto += vector[j] * normalizado[j];
      }
      return punto * _escalaLogits;
    });
    final maximo = logits.reduce(math.max);
    final exp = logits.map((l) => math.exp(l - maximo)).toList(growable: false);
    final suma = exp.fold<double>(0, (a, b) => a + b);
    return exp.map((e) => e / suma).toList(growable: false);
  }

  String _capitalizar(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  Future<void> liberar() async {
    try {
      _sesion.release();
    } catch (_) {}
    _instancia = null;
    _cargando = null;
    _estado = EstadoMotorLocal.noIniciado;
    _mensajeEstado = null;
  }
}

/// Aplana la salida anidada de ONNX a una lista de doubles. Es de nivel
/// superior para poder ejecutarse dentro del isolate de inferencia.
List<double>? _aplanarSalida(Object? bruto) {
  if (bruto is List && bruto.isNotEmpty) {
    final primero = bruto.first;
    if (primero is List) {
      final salida = <double>[];
      for (final fila in bruto) {
        if (fila is List) {
          for (final v in fila) {
            if (v is num) salida.add(v.toDouble());
          }
        }
      }
      return salida;
    }
    if (primero is num) {
      return bruto.whereType<num>().map((v) => v.toDouble()).toList();
    }
  }
  return null;
}

/// Etiqueta de prenda con su incrustación de texto precalculada.
class EtiquetaPrenda {
  const EtiquetaPrenda({
    required this.subcategoria,
    required this.categoria,
    required this.embedding,
  });

  final String subcategoria;
  final Categoria categoria;
  final List<double> embedding;

  factory EtiquetaPrenda.desdeJson(Map<String, dynamic> json) {
    final categoria = Categoria.values.firstWhere(
      (c) => c.name == json['categoria'],
      orElse: () => Categoria.otrosComplementos,
    );
    final vector = (json['embedding'] as List)
        .map((v) => (v as num).toDouble())
        .toList(growable: false);
    final norma = math.sqrt(vector.fold<double>(0, (a, b) => a + b * b));
    return EtiquetaPrenda(
      subcategoria: json['subcategoria'] as String,
      categoria: categoria,
      // Se renormaliza por si el JSON perdió precisión.
      embedding: norma == 0
          ? vector
          : vector.map((v) => v / norma).toList(growable: false),
    );
  }
}

/// Preprocesado puro de CLIP, ejecutable en un isolate.
/// Devuelve el tensor NCHW normalizado o null si la imagen no se puede leer.
Float32List? _tensorClip(Uint8List bytes) {
  const lado = 224;
  final imagen = img.decodeImage(bytes);
  if (imagen == null) return null;

  final alto = imagen.height;
  final ancho = imagen.width;
  final int nuevoAlto;
  final int nuevoAncho;
  if (alto > ancho) {
    nuevoAncho = lado;
    nuevoAlto = (nuevoAncho * alto / ancho).round();
  } else {
    nuevoAlto = lado;
    nuevoAncho = (nuevoAlto * ancho / alto).round();
  }
  final reescalada = img.copyResize(
    imagen,
    width: nuevoAncho,
    height: nuevoAlto,
    interpolation: img.Interpolation.cubic,
  );
  final recorte = img.copyCrop(
    reescalada,
    x: (nuevoAncho - lado) ~/ 2,
    y: (nuevoAlto - lado) ~/ 2,
    width: lado,
    height: lado,
  );

  const media = [0.48145466, 0.4578275, 0.40821073];
  const desviacion = [0.26862954, 0.26130258, 0.27577711];
  const plano = lado * lado;
  final datos = Float32List(3 * plano);
  for (var y = 0; y < lado; y++) {
    for (var x = 0; x < lado; x++) {
      final px = recorte.getPixel(x, y);
      final i = y * lado + x;
      datos[i] = (px.r / 255.0 - media[0]) / desviacion[0];
      datos[plano + i] = (px.g / 255.0 - media[1]) / desviacion[1];
      datos[2 * plano + i] = (px.b / 255.0 - media[2]) / desviacion[2];
    }
  }
  return datos;
}

/// Tensores adicionales para la segunda pasada: encuadre completo cuadrado
/// y franja superior (6 %–74 % de la altura, ancho completo). Devuelve null
/// si la imagen no se puede leer.
List<Float32List>? _tensoresClipRefuerzo(Uint8List bytes) {
  const lado = 224;
  final imagen = img.decodeImage(bytes);
  if (imagen == null) return null;

  Float32List de(img.Image fuente) {
    final escalada = img.copyResize(
      fuente,
      width: lado,
      height: lado,
      interpolation: img.Interpolation.cubic,
    );
    const media = [0.48145466, 0.4578275, 0.40821073];
    const desviacion = [0.26862954, 0.26130258, 0.27577711];
    const plano = lado * lado;
    final datos = Float32List(3 * plano);
    for (var y = 0; y < lado; y++) {
      for (var x = 0; x < lado; x++) {
        final px = escalada.getPixel(x, y);
        final i = y * lado + x;
        datos[i] = (px.r / 255.0 - media[0]) / desviacion[0];
        datos[plano + i] = (px.g / 255.0 - media[1]) / desviacion[1];
        datos[2 * plano + i] = (px.b / 255.0 - media[2]) / desviacion[2];
      }
    }
    return datos;
  }

  // Encuadre completo (comprime a cuadrado): conserva la silueta completa.
  final completo = de(imagen);

  // Franja superior: la prenda suele ocupar el tercio alto cuando la foto
  // es de cuerpo entero.
  final y0 = (imagen.height * 0.06).round();
  final y1 = (imagen.height * 0.74).round();
  final superior = de(
    img.copyCrop(
      imagen,
      x: 0,
      y: y0,
      width: imagen.width,
      height: math.max(8, y1 - y0),
    ),
  );

  return [completo, superior];
}

