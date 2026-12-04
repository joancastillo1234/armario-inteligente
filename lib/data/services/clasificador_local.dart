import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:image/image.dart' as img;
import 'package:onnxruntime/onnxruntime.dart';

import '../../domain/models/enums.dart';
import 'reconocimiento_service.dart';

/// Sugerencia producida por el clasificador local (sin conexión).
///
/// Reutiliza la estructura de la sugerencia de IA con [esLocal] activado
/// para que la interfaz la presente como «análisis local».
typedef SugerenciaLocal = SugerenciaReconocimiento;

/// Clasificador de prendas 100% local mediante un modelo abierto
/// (MobileNet v2, ONNX) ejecutado en el propio dispositivo.
///
/// - Sin clave API, sin conexión y sin coste: el modelo va dentro de la
///   app.
/// - Identifica el TIPO de prenda (camiseta, pantalón, calzado…) a partir
///   de las 1000 clases estándar de ImageNet; los COLORES los aporta el
///   detector local de [ImageService] y las temperaturas/estaciones, los
///   valores por defecto de cada categoría.
/// - Si el usuario configura además su propia IA, esa sigue ofreciendo el
///   análisis rico; el clasificador local es el punto de partida
///   automático para todo el mundo.
class ClasificadorLocal {
  ClasificadorLocal._(this._sesion, this._nombres);

  static const String _rutaModelo = 'assets/models/clasificador_prendas.onnx';
  static const String _rutaEtiquetas = 'assets/models/etiquetas_imagenet.json';
  static const int _lado = 224;

  static ClasificadorLocal? _instancia;
  static Future<ClasificadorLocal?>? _cargando;

  final OrtSession _sesion;
  final List<String> _nombres;

  /// Mapa índice ImageNet → categoría TEVISTO, construido una vez
  /// buscando palabras clave en los nombres de clase.
  late final Map<int, (Categoria, String)> _mapaRopa =
      construirMapaRopa(_nombres);

  /// Carga perezosa y singleton: el modelo (~14 MB) se lee una sola vez.
  static Future<ClasificadorLocal?> cargar() async {
    _cargando ??= _cargarInterno();
    return _cargando;
  }

  static Future<ClasificadorLocal?> _cargarInterno() async {
    try {
      final bytes = await rootBundle.load(_rutaModelo);
      final etiquetasBrutas =
          await rootBundle.loadString(_rutaEtiquetas);
      final decodificado = jsonDecode(etiquetasBrutas) as Map<String, dynamic>;
      final nombres = List<String>.filled(decodificado.length, '');
      decodificado.forEach((clave, valor) {
        final i = int.tryParse(clave);
        if (i != null &&
            i >= 0 &&
            i < nombres.length &&
            valor is List &&
            valor.length > 1) {
          nombres[i] = '${valor[1]}';
        }
      });

      OrtEnv.instance.init();
      final sesion = OrtSession.fromBuffer(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
        OrtSessionOptions(),
      );
      _instancia = ClasificadorLocal._(sesion, nombres);
      return _instancia;
    } catch (_) {
      // Sin el modelo disponible (p. ej. en pruebas unitarias) el
      // clasificador se desactiva con elegancia: la app sigue funcionando.
      return null;
    }
  }

  /// Analiza una fotografía y devuelve una sugerencia parcial o null si
  /// no reconoce ninguna prenda con confianza suficiente.
  Future<SugerenciaLocal?> analizar(Uint8List bytes) async {
    try {
      final puntuaciones = _puntuar(bytes);
      if (puntuaciones == null) return null;
      return _interpretar(puntuaciones);
    } catch (_) {
      return null;
    }
  }

  /// Preprocesa y ejecuta el modelo (EfficientNet-Lite4). Devuelve las
  /// probabilidades de las 1000 clases, o null si algo falla.
  ///
  /// Preprocesamiento oficial del modelo: reescalado con aspecto a 256 px
  /// (escala 87,5), recorte central a 224 px y normalización
  /// (x − 127) / 128 en formato NHWC float32.
  List<double>? _puntuar(Uint8List bytes) {
    final imagen = img.decodeImage(bytes);
    if (imagen == null) return null;

    // 1. Reescalado conservando el aspecto: el lado menor pasa a 256.
    const previo = 256;
    final alto = imagen.height;
    final ancho = imagen.width;
    int nuevoAlto;
    int nuevoAncho;
    if (alto > ancho) {
      nuevoAncho = previo;
      nuevoAlto = (previo * alto / ancho).round();
    } else {
      nuevoAlto = previo;
      nuevoAncho = (previo * ancho / alto).round();
    }
    final reescalada = img.copyResize(
      imagen,
      width: nuevoAncho,
      height: nuevoAlto,
      interpolation: img.Interpolation.linear,
    );

    // 2. Recorte central a 224.
    final x0 = (nuevoAncho - _lado) ~/ 2;
    final y0 = (nuevoAlto - _lado) ~/ 2;
    final recortada = img.copyCrop(
      reescalada,
      x: x0,
      y: y0,
      width: _lado,
      height: _lado,
    );

    // 3. NHWC float32 con normalización (x − 127) / 128.
    final datos = Float32List(_lado * _lado * 3);
    var plano = 0;
    for (int y = 0; y < _lado; y++) {
      for (int x = 0; x < _lado; x++) {
        final px = recortada.getPixel(x, y);
        datos[plano++] = (px.r - 127.0) / 128.0;
        datos[plano++] = (px.g - 127.0) / 128.0;
        datos[plano++] = (px.b - 127.0) / 128.0;
      }
    }

    final entrada = OrtValueTensor.createTensorWithDataList(
        datos, [1, _lado, _lado, 3]);
    final nombreEntrada = _sesion.inputNames.isNotEmpty
        ? _sesion.inputNames.first
        : 'images:0';
    final resultados = _sesion.run(OrtRunOptions(), {nombreEntrada: entrada});
    if (resultados.isEmpty || resultados.first == null) return null;
    final salida = resultados.first!;
    final bruto = salida.value;
    salida.release();
    entrada.release();

    final valores = _aplanar(bruto);
    if (valores == null || valores.isEmpty) return null;

    // Algunas variantes entregan logits y otras probabilidades ya
    // normalizadas (suma ≈ 1). Se distingue de forma fiable.
    final suma = valores.fold(0.0, (a, b) => a + b);
    if ((suma - 1.0).abs() < 0.05) return valores;
    return _softmax(valores);
  }

  /// Extrae la lista de logits del tensor de salida (formas 1x1000 o
  /// 1x1001 según la variante del modelo).
  List<double>? _aplanar(Object? bruto) {
    if (bruto is List && bruto.isNotEmpty) {
      final primero = bruto.first;
      if (primero is List) {
        return primero.map((v) => (v as num).toDouble()).toList();
      }
    }
    if (bruto is List) {
      return bruto.map((v) => (v as num).toDouble()).toList();
    }
    return null;
  }

  List<double> _softmax(List<double> logits) {
    final maximo = logits.reduce((a, b) => a > b ? a : b);
    final exp = logits.map((l) => math.exp(l - maximo)).toList();
    final suma = exp.fold(0.0, (a, b) => a + b);
    return exp.map((e) => e / suma).toList();
  }

  /// Convierte las probabilidades en sugerencia: reúne las clases de
  /// prenda del top-25 y devuelve la mejor como principal, con hasta 3
  /// hipótesis alternativas (por si la principal no acierta).
  SugerenciaLocal? _interpretar(List<double> probs) {
    final orden = List<int>.generate(probs.length, (i) => i)
      ..sort((a, b) => probs[b].compareTo(probs[a]));

    final hipotesis = <HipotesisPrenda>[];
    final categoriasUsadas = <Categoria>{};
    for (final i in orden.take(25)) {
      final p = probs[i];
      if (p < 0.01) break;
      final ropa = _mapaRopa[i];
      if (ropa == null) continue;
      final (categoria, subcategoria) = ropa;
      // Una hipótesis por categoría: la clase más probable de cada una.
      if (categoriasUsadas.contains(categoria)) continue;
      categoriasUsadas.add(categoria);
      hipotesis.add(HipotesisPrenda(categoria, subcategoria, p));
      if (hipotesis.length >= 3) break;
    }

    if (hipotesis.isEmpty) return null;
    final mejor = hipotesis.first;
    return SugerenciaReconocimiento()
      ..esLocal = true
      ..categoria = mejor.categoria
      ..subcategoria = mejor.subcategoria
      ..nombre = mejor.subcategoria.isNotEmpty
          ? _capitalizar(mejor.subcategoria)
          : _capitalizar(mejor.categoria.etiqueta.toLowerCase())
      ..confianza = mejor.probabilidad
      ..alternativas = hipotesis;
  }

  String _capitalizar(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  /// Construye el mapa ImageNet → TEVISTO buscando palabras clave de
  /// ropa en los nombres de clase. El orden de las reglas resuelve
  /// solapamientos («jersey, T-shirt, tee shirt» es una camiseta).
  ///
  /// Estático y puro para poder probarlo sin cargar el modelo.
  static Map<int, (Categoria, String)> construirMapaRopa(
      List<String> nombres) {
    const reglas = <(List<String>, Categoria, String)>[
      (['t-shirt', 'tee shirt'], Categoria.camisetas, 'camiseta'),
      (['jersey'], Categoria.jerseys, 'jersey'),
      (['sweatshirt'], Categoria.sudaderas, 'sudadera'),
      (['cardigan'], Categoria.jerseys, 'cárdigan'),
      (['jean'], Categoria.pantalones, 'vaquero'),
      (['trousers'], Categoria.pantalones, 'pantalón'),
      (['miniskirt'], Categoria.otrosComplementos, 'minifalda'),
      (['running shoe'], Categoria.calzado, 'zapatilla de running'),
      (['cowboy boot'], Categoria.calzado, 'bota vaquera'),
      (['loafer'], Categoria.calzado, 'mocasín'),
      (['sandal'], Categoria.calzado, 'sandalia'),
      (['clog'], Categoria.calzado, 'zueco'),
      (['cowboy hat'], Categoria.gorras, 'sombrero vaquero'),
      (['sombrero'], Categoria.gorras, 'sombrero'),
      (['bonnet'], Categoria.gorras, 'capota'),
      (['shower cap'], Categoria.gorras, 'gorro de ducha'),
      (['crash helmet'], Categoria.gorras, 'casco'),
      (['sunglass'], Categoria.gafas, 'gafas de sol'),
      (['mitten'], Categoria.guantes, 'manopla'),
      (['sock'], Categoria.otrosComplementos, 'calcetín'),
      (['bikini'], Categoria.ropaDeportiva, 'bikini'),
      (['swimming trunks'], Categoria.ropaDeportiva, 'bañador'),
      (['parka'], Categoria.abrigos, 'parka'),
      (['trench coat'], Categoria.abrigos, 'gabardina'),
      (['fur coat'], Categoria.abrigos, 'abrigo de pelo'),
      (['poncho'], Categoria.abrigos, 'poncho'),
      (['gown'], Categoria.otrosComplementos, 'vestido largo'),
      (['abaya'], Categoria.otrosComplementos, 'abaya'),
      (['kimono'], Categoria.otrosComplementos, 'kimono'),
      (['pajama'], Categoria.otrosComplementos, 'pijama'),
      (['military uniform'], Categoria.otrosComplementos, 'uniforme'),
      (['suit'], Categoria.otrosComplementos, 'traje'),
      (['apron'], Categoria.otrosComplementos, 'delantal'),
      (['neck brace'], Categoria.otrosComplementos, 'collarín'),
      (['wing collar'], Categoria.camisas, 'cuello de camisa'),
      (['hair slide'], Categoria.otrosComplementos, 'pinza de pelo'),
      // Bolsos y mochilas: clases muy frecuentes en fotos de accesorios.
      (['backpack', 'knapsack', 'rucksack', 'haversack'],
          Categoria.otrosComplementos, 'mochila'),
      (['handbag'], Categoria.otrosComplementos, 'bolso'),
      (['purse'], Categoria.otrosComplementos, 'bolso'),
      (['briefcase'], Categoria.otrosComplementos, 'maletín'),
      (['wallet'], Categoria.otrosComplementos, 'cartera'),
      (['umbrella'], Categoria.otrosComplementos, 'paraguas'),
      (['shopping basket'], Categoria.otrosComplementos, 'cesta'),
      (['watch'], Categoria.relojes, 'reloj'),
      (['necklace'], Categoria.otrosComplementos, 'collar'),
    ];

    final resultado = <int, (Categoria, String)>{};
    for (int i = 0; i < nombres.length; i++) {
      final nombre = nombres[i].toLowerCase();
      if (nombre.isEmpty) continue;
      for (final (claves, categoria, sub) in reglas) {
        for (final clave in claves) {
          if (nombre.contains(clave)) {
            resultado[i] = (categoria, sub);
            break;
          }
        }
        if (resultado.containsKey(i)) break;
      }
    }
    return resultado;
  }

  void liberar() {
    try {
      _sesion.release();
    } catch (_) {}
    _instancia = null;
    _cargando = null;
  }
}
