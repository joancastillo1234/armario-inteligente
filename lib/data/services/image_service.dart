import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/colores.dart';

/// Una muestra de color de la paleta de una prenda.
///
/// [porcentaje] es la proporción de píxeles de la prenda que representa
/// (0-1) y [confianza] baja cuando la muestra es pequeña o el fondo no se
/// pudo separar. [nombre] es el nombre humano del tono.
class MuestraColor {
  const MuestraColor({
    required this.hex,
    required this.nombre,
    required this.porcentaje,
    required this.confianza,
  });

  final String hex;
  final String nombre;
  final double porcentaje;
  final double confianza;

  Color get color => colorDeHex(hex);

  Map<String, Object> aJson() => {
        'hex': hex,
        'nombre': nombre,
        'porcentaje': double.parse(porcentaje.toStringAsFixed(3)),
        'confianza': double.parse(confianza.toStringAsFixed(2)),
      };
}

/// Resultado del análisis de colores de una fotografía.
///
/// - [principal] y [secundarios] son '#RRGGBB'.
/// - [paleta] añade nombre, presencia y confianza de cada tono, en orden de
///   importancia. Es lo que muestra la interfaz.
/// - [fondoSeparado] indica si se pudo aislar la prenda del fondo; si es
///   falso el análisis usó la imagen entera (conviene revisar a mano).
/// - [cubrimiento] es la proporción de píxeles que se consideraron prenda.
/// - [recto] es el recuadro normalizado (0-1) que enmarca la prenda, o
///   null si no se pudo separar; sirve para clasificar solo la prenda.
typedef AnalisisColores = (
  String principal,
  List<String> secundarios, {
  bool fondoSeparado,
  double cubrimiento,
  (double, double, double, double)? recto,
  List<MuestraColor> paleta,
});

/// Optimiza, guarda y analiza las fotografías del armario.
///
/// - Redimensiona a un máximo de 1024 px y guarda en JPEG de calidad 85,
///   de modo que 1.000 fotografías no ocupen demasiado espacio.
/// - Genera una miniatura de 256 px para las cuadrículas.
/// - Analiza los colores dominantes localmente, sin enviar nada a
///   Internet, intentando separar la prenda del fondo (estimación del
///   fondo con los bordes + relleno desde los bordes + agrupación
///   k-means de los píxeles de la prenda).
class ImageService {
  ImageService({this.directorioBase});

  /// Directorio base opcional (para pruebas). Si es nulo se resuelve con
  /// path_provider.
  final Directory? directorioBase;

  static const int _maxLado = 1024;
  static const int _maxLadoMiniatura = 256;
  static const int _muestraAnalisis = 72;

  Future<Directory> _carpetaFotos() async {
    final base =
        directorioBase ?? await getApplicationSupportDirectory();
    final carpeta = Directory(p.join(base.path, 'fotos'));
    if (!carpeta.existsSync()) {
      await carpeta.create(recursive: true);
    }
    return carpeta;
  }

  /// Prepara una fotografía: la optimiza, crea su miniatura y devuelve las
  /// rutas resultantes.
  ///
  /// El decodificado, redimensionado y codificado se ejecutan en un
  /// isolate aparte para que la interfaz no se congele con fotos grandes.
  Future<({String foto, String miniatura})> preparar(
    String origen, {
    String? nombre,
  }) async {
    final carpeta = await _carpetaFotos();
    final marca = DateTime.now().microsecondsSinceEpoch;
    final prefijo = (nombre == null || nombre.trim().isEmpty)
        ? 'prenda'
        : _nombreSeguro(nombre);

    final bytes = await File(origen).readAsBytes();
    final carpetaRuta = carpeta.path;

    final rutas = await Isolate.run(() async {
      final imagen = img.decodeImage(bytes);
      if (imagen == null) {
        throw const FormatException('No se pudo leer la imagen.');
      }

      final optimizada = _redimensionarIsolate(imagen, _maxLado);
      final miniatura = _redimensionarIsolate(imagen, _maxLadoMiniatura);

      final rutaFoto = p.join(carpetaRuta, '${prefijo}_$marca.jpg');
      final rutaMini = p.join(carpetaRuta, '${prefijo}_$marca thumb.jpg');

      await File(rutaFoto)
          .writeAsBytes(img.encodeJpg(optimizada, quality: 85));
      await File(rutaMini)
          .writeAsBytes(img.encodeJpg(miniatura, quality: 80));

      return (foto: rutaFoto, miniatura: rutaMini);
    });

    return rutas;
  }

  /// Igual que [_redimensionar] pero utilizable dentro del isolate.
  static img.Image _redimensionarIsolate(img.Image imagen, int maxLado) {
    final mayor = math.max(imagen.width, imagen.height);
    if (mayor <= maxLado) return imagen;
    final factor = maxLado / mayor;
    return img.copyResize(
      imagen,
      width: (imagen.width * factor).round(),
      height: (imagen.height * factor).round(),
      interpolation: img.Interpolation.average,
    );
  }

  /// Analiza los colores dominantes de una imagen, centrándose en la
  /// prenda y no en el fondo.
  ///
  /// Estrategia local (sin IA, sin Internet):
  /// 1. Se reduce la imagen a una muestra pequeña.
  /// 2. Se estima el color del fondo a partir de los píxeles del borde.
  /// 3. Se marcan como fondo los píxeles conectados a los bordes con color
  ///    parecido al fondo estimado (relleno desde los bordes).
  /// 4. Los píxeles restantes (la prenda) se agrupan con k-means; se fusionan
  ///    tonos casi idénticos y se descartan sombras, brillos y ruido.
  /// 5. Se devuelve una paleta adaptativa con presencia y confianza por tono.
  AnalisisColores analizarColores(Uint8List bytes) {
    final imagen = img.decodeImage(bytes);
    if (imagen == null) {
      return (
        '#9E9E9E',
        const <String>[],
        fondoSeparado: false,
        recto: null,
        cubrimiento: 0,
        paleta: const [],
      );
    }
    final muestra = img.copyResize(
      imagen,
      width: _muestraAnalisis,
      height: _muestraAnalisis,
      interpolation: img.Interpolation.average,
    );

    // 1. Muestra de píxeles accesibles.
    final w = muestra.width;
    final h = muestra.height;
    final rgb = List<Uint8List>.generate(
      h,
      (y) {
        final fila = Uint8List(w * 3);
        for (int x = 0; x < w; x++) {
          final px = muestra.getPixel(x, y);
          fila[x * 3] = px.r.toInt();
          fila[x * 3 + 1] = px.g.toInt();
          fila[x * 3 + 2] = px.b.toInt();
        }
        return fila;
      },
    );

    // 2. Fondo estimado: hasta tres colores dominantes del borde.
    final borde = <(int, int, int)>[];
    for (int x = 0; x < w; x++) {
      for (final y in [0, h - 1]) {
        borde.add((rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2]));
      }
    }
    for (int y = 0; y < h; y++) {
      for (final x in [0, w - 1]) {
        borde.add((rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2]));
      }
    }
    final coloresFondo = _agrupar(borde, 3, 4);

    // 3. Relleno desde los bordes: todo píxel conectado al borde y
    //    parecido a un color de fondo es fondo.
    final esFondo = List.generate(h, (_) => List.filled(w, false));
    final cola = <(int, int)>[];
    void probar(int x, int y) {
      if (esFondo[y][x]) return;
      final r = rgb[y][x * 3];
      final g = rgb[y][x * 3 + 1];
      final b = rgb[y][x * 3 + 2];
      for (final f in coloresFondo) {
        if (_distancia(r, g, b, f.$1, f.$2, f.$3) < 0.11) {
          esFondo[y][x] = true;
          cola.add((x, y));
          return;
        }
      }
    }

    for (int x = 0; x < w; x++) {
      probar(x, 0);
      probar(x, h - 1);
    }
    for (int y = 0; y < h; y++) {
      probar(0, y);
      probar(w - 1, y);
    }
    while (cola.isNotEmpty) {
      final (x, y) = cola.removeLast();
      for (final (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = x + dx;
        final ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        if (esFondo[ny][nx]) continue;
        final r = rgb[ny][nx * 3];
        final g = rgb[ny][nx * 3 + 1];
        final b = rgb[ny][nx * 3 + 2];
        // Tolerancia algo mayor que en el borde para seguir gradaciones
        // suaves de iluminación del fondo (sombras incluidas).
        final parecidoFondo = coloresFondo
            .any((f) => _distancia(r, g, b, f.$1, f.$2, f.$3) < 0.13);
        if (parecidoFondo) {
          esFondo[ny][nx] = true;
          cola.add((nx, ny));
        }
      }
    }

    // 4. Píxeles de la prenda. Si la separación no es plausible, usar todo.
    final prenda = <(int, int, int)>[];
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        if (!esFondo[y][x]) {
          prenda.add((rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2]));
        }
      }
    }
    final cubrimiento = prenda.length / (w * h);
    final separable = cubrimiento >= 0.06 && cubrimiento <= 0.95;
    final muestraFinal = separable ? prenda : bordeParaTodo(rgb, w, h);

    // Recuadro de la prenda (normalizado) para el clasificador.
    (double, double, double, double)? recto;
    if (separable) {
      var minX = w, minY = h, maxX = -1, maxY = -1;
      for (int y = 0; y < h; y++) {
        for (int x = 0; x < w; x++) {
          if (!esFondo[y][x]) {
            if (x < minX) minX = x;
            if (x > maxX) maxX = x;
            if (y < minY) minY = y;
            if (y > maxY) maxY = y;
          }
        }
      }
      if (maxX > minX && maxY > minY) {
        recto = (
          minX / w,
          minY / h,
          (maxX + 1) / w,
          (maxY + 1) / h,
        );
      }
    }

    // 5. Agrupación k-means sobre la prenda. Se descartan SOLO los brillos
    //    especulares extremos: los píxeles oscuros se quedan (una prenda
    //    negra no es una sombra).
    final utiles = muestraFinal
        .where((c) {
          final v = math.max(c.$1, math.max(c.$2, c.$3)) / 255;
          return v > 0.015 && v < 0.985;
        })
        .toList();
    final base = utiles.isEmpty ? muestraFinal : utiles;

    var grupos = _agruparConPeso(base, 6, 12);
    grupos = _fusionarParecidos(grupos);
    grupos = _quitarSombrasYBrillos(grupos);
    if (grupos.isEmpty) {
      return (
        '#9E9E9E',
        const <String>[],
        fondoSeparado: false,
        recto: null,
        cubrimiento: cubrimiento,
        paleta: const [],
      );
    }

    final total = grupos.fold<int>(0, (suma, g) => suma + g.$4);
    final paleta = <MuestraColor>[];
    for (final g in grupos.take(6)) {
      final presencia = g.$4 / total;
      // Menos del 4 % es ruido de borde o un detalle irrelevante.
      if (presencia < 0.04 && paleta.length >= 2) continue;
      final color = Color.fromARGB(255, g.$1, g.$2, g.$3);
      final confianza = separable
          ? (0.35 + 0.65 * math.min(1, presencia / 0.28)).clamp(0.0, 1.0)
          : 0.3;
      paleta.add(MuestraColor(
        hex: hexDeColor(color),
        nombre: nombreHumanoDeColor(color),
        porcentaje: presencia,
        confianza: confianza,
      ));
      if (paleta.length >= 4) break;
    }
    if (paleta.isEmpty) {
      final g = grupos.first;
      paleta.add(MuestraColor(
        hex: hexDeColor(Color.fromARGB(255, g.$1, g.$2, g.$3)),
        nombre: nombreHumanoDeColor(Color.fromARGB(255, g.$1, g.$2, g.$3)),
        porcentaje: 1,
        confianza: separable ? 0.4 : 0.25,
      ));
    }

    final principal = paleta.first.hex;
    final secundarios = <String>[];
    for (final m in paleta.skip(1)) {
      final distancia = distanciaPerceptual(
        colorDeHex(m.hex),
        colorDeHex(principal),
      );
      if (distancia < 12) continue;
      if (!secundarios.contains(m.hex)) secundarios.add(m.hex);
      if (secundarios.length >= 3) break;
    }

    return (
      principal,
      secundarios,
      fondoSeparado: separable,
      cubrimiento: cubrimiento,
      recto: recto,
      paleta: paleta,
    );
  }

  /// Igual que [analizarColores] pero fuera del hilo de interfaz.
  Future<AnalisisColores> analizarColoresEnAislado(Uint8List bytes) {
    return Isolate.run(() => ImageService().analizarColores(bytes));
  }

  List<(int, int, int)> bordeParaTodo(List<Uint8List> rgb, int w, int h) {
    final todo = <(int, int, int)>[];
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        todo.add((rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2]));
      }
    }
    return todo;
  }

  Future<Uint8List> leerBytes(String ruta) async {
    return File(ruta).readAsBytes();
  }

  Future<AnalisisColores?> analizarColoresArchivo(String ruta) async {
    try {
      final bytes = await File(ruta).readAsBytes();
      return await analizarColoresEnAislado(bytes);
    } catch (_) {
      return null;
    }
  }

  /// Recorta la imagen según un recuadro normalizado (0-1) con un margen
  /// del 6 % por lado. Sirve para clasificar SOLO la prenda que detectó
  /// el análisis de colores, sin el fondo que confunde al modelo.
  Future<Uint8List> recortarSegunRecto(
    Uint8List bytes,
    (double, double, double, double) recto,
  ) async {
    final imagen = img.decodeImage(bytes);
    if (imagen == null) return bytes;
    const margen = 0.06;
    final x0 = ((recto.$1 - margen).clamp(0.0, 1.0) * imagen.width).round();
    final y0 = ((recto.$2 - margen).clamp(0.0, 1.0) * imagen.height).round();
    final x1 = ((recto.$3 + margen).clamp(0.0, 1.0) * imagen.width).round();
    final y1 = ((recto.$4 + margen).clamp(0.0, 1.0) * imagen.height).round();
    final ancho = (x1 - x0).clamp(1, imagen.width - x0);
    final alto = (y1 - y0).clamp(1, imagen.height - y0);
    final recortada = img.copyCrop(imagen, x: x0, y: y0, width: ancho, height: alto);
    return Uint8List.fromList(img.encodePng(recortada));
  }

  /// Recorta la prenda de su fondo y devuelve un PNG con transparencia real.
  ///
  /// Estrategia local y determinista (sin modelos de segmentación):
  /// 1. Estima hasta tres colores de fondo a partir de los bordes.
  /// 2. Rellena desde los bordes todo píxel conectado parecido al fondo.
  /// 3. Suaviza el borde de la máscara (alfa parcial en el contorno) y
  ///    recorta al rectángulo mínimo de la prenda.
  ///
  /// Si no se distingue un fondo claro (la prenda ocupa casi todo o el
  /// fondo es demasiado heterogéneo), devuelve la imagen recortada sin
  /// transparencia en lugar de borrar zonas de la prenda por error. Es una
  /// segmentación aproximada, no una varita mágica: se indica como tal en
  /// la interfaz.
  Uint8List recortarPrenda(Uint8List bytes, {int maxLado = 560}) {
    final original = img.decodeImage(bytes);
    if (original == null) return bytes;
    final imagen = _redimensionarIsolate(original, maxLado);
    final w = imagen.width;
    final h = imagen.height;
    final rgb = List<Uint8List>.generate(h, (y) {
      final fila = Uint8List(w * 3);
      for (int x = 0; x < w; x++) {
        final px = imagen.getPixel(x, y);
        fila[x * 3] = px.r.toInt();
        fila[x * 3 + 1] = px.g.toInt();
        fila[x * 3 + 2] = px.b.toInt();
      }
      return fila;
    });

    final borde = <(int, int, int)>[];
    for (int x = 0; x < w; x++) {
      for (final y in [0, h - 1]) {
        borde.add((rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2]));
      }
    }
    for (int y = 0; y < h; y++) {
      for (final x in [0, w - 1]) {
        borde.add((rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2]));
      }
    }
    final coloresFondo = _agrupar(borde, 3, 4);
    final esFondo = List.generate(h, (_) => List.filled(w, false));
    final cola = <(int, int)>[];
    bool parecidoAlFondo(int r, int g, int b) {
      for (final f in coloresFondo) {
        if (_distancia(r, g, b, f.$1, f.$2, f.$3) < 0.12) return true;
      }
      return false;
    }

    void probar(int x, int y) {
      if (esFondo[y][x]) return;
      if (parecidoAlFondo(
          rgb[y][x * 3], rgb[y][x * 3 + 1], rgb[y][x * 3 + 2])) {
        esFondo[y][x] = true;
        cola.add((x, y));
      }
    }

    for (int x = 0; x < w; x++) {
      probar(x, 0);
      probar(x, h - 1);
    }
    for (int y = 0; y < h; y++) {
      probar(0, y);
      probar(w - 1, y);
    }
    while (cola.isNotEmpty) {
      final (x, y) = cola.removeLast();
      for (final (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
        final nx = x + dx;
        final ny = y + dy;
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        if (esFondo[ny][nx]) continue;
        if (parecidoAlFondo(
            rgb[ny][nx * 3], rgb[ny][nx * 3 + 1], rgb[ny][nx * 3 + 2])) {
          esFondo[ny][nx] = true;
          cola.add((nx, ny));
        }
      }
    }

    var fondo = 0;
    var x0 = w, y0 = h, x1 = -1, y1 = -1;
    for (int y = 0; y < h; y++) {
      for (int x = 0; x < w; x++) {
        if (esFondo[y][x]) {
          fondo++;
        } else {
          if (x < x0) x0 = x;
          if (x > x1) x1 = x;
          if (y < y0) y0 = y;
          if (y > y1) y1 = y;
        }
      }
    }
    final proporcionFondo = fondo / (w * h);
    final hayFondoClaro = proporcionFondo >= 0.04 && proporcionFondo <= 0.96;
    if (!hayFondoClaro || x1 < x0 || y1 < y0) {
      final png = img.encodePng(imagen);
      return Uint8List.fromList(png);
    }

    final bw = x1 - x0 + 1;
    final bh = y1 - y0 + 1;
    final salida = img.Image(width: bw, height: bh, numChannels: 4);
    for (int y = y0; y <= y1; y++) {
      for (int x = x0; x <= x1; x++) {
        final r = rgb[y][x * 3];
        final g = rgb[y][x * 3 + 1];
        final b = rgb[y][x * 3 + 2];
        if (esFondo[y][x]) {
          salida.setPixelRgba(x - x0, y - y0, r, g, b, 0);
          continue;
        }
        // Borde suavizado: si algún vecino es fondo, alfa parcial.
        var tocaFondo = false;
        for (final (dx, dy) in [(1, 0), (-1, 0), (0, 1), (0, -1)]) {
          final nx = x + dx;
          final ny = y + dy;
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
          if (esFondo[ny][nx]) {
            tocaFondo = true;
            break;
          }
        }
        salida.setPixelRgba(
            x - x0, y - y0, r, g, b, tocaFondo ? 165 : 255);
      }
    }
    return Uint8List.fromList(img.encodePng(salida));
  }

  /// Borra la fotografía y la miniatura si existen.
  Future<void> borrar(String? foto, String? miniatura) async {
    for (final ruta in [foto, miniatura]) {
      if (ruta == null) continue;
      try {
        final f = File(ruta);
        if (f.existsSync()) await f.delete();
      } catch (_) {
        // Ignorar: no es crítico si no se puede borrar.
      }
    }
  }

  /// Elimina archivos huérfanos de la carpeta de fotos: archivos que no
  /// están referenciados por ninguna ficha y que llevan más tiempo de la
  /// cuenta indicado en disco (para no borrar fotos recién creadas por
  /// otra pantalla en curso).
  ///
  /// Cubre los restos de ediciones interrumpidas por un cierre inesperado.
  Future<int> limpiarHuerfanos(
    Set<String> rutasReferidas, {
    Duration antiguedadMinima = const Duration(hours: 2),
  }) async {
    var borrados = 0;
    try {
      final carpeta = await _carpetaFotos();
      final limite = DateTime.now().subtract(antiguedadMinima);
      await for (final f in carpeta.list()) {
        if (f is! File) continue;
        if (rutasReferidas.contains(f.path)) continue;
        try {
          final modificado = await f.lastModified();
          if (modificado.isBefore(limite)) {
            await f.delete();
            borrados++;
          }
        } catch (_) {}
      }
    } catch (_) {}
    return borrados;
  }

  // --------------------------- Agrupación ---------------------------------

  /// Punto de inicialización k-means: reparte los semillas por la lista
  /// ordenada por luminancia para resultados estables.
  static (double, double, double) _puntoInicial(
    List<(int, int, int)> lista,
    int k,
    int i,
  ) {
    final idx = ((i + 0.5) / k * (lista.length - 1)).round();
    return (
      lista[idx].$1.toDouble(),
      lista[idx].$2.toDouble(),
      lista[idx].$3.toDouble(),
    );
  }

  /// Igual que [_agrupar] pero conserva cuántos píxeles hay en cada grupo,
  /// necesario para calcular la presencia de cada tono en la paleta.
  List<(int, int, int, int)> _agruparConPeso(
    List<(int, int, int)> pixeles,
    int k,
    int iteraciones,
  ) {
    if (pixeles.isEmpty) return const [];
    final ordenados = pixeles.toList()
      ..sort((a, b) => (a.$1 + a.$2 + a.$3).compareTo(b.$1 + b.$2 + b.$3));
    final centros = <(double, double, double)>[
      for (int i = 0; i < k; i++) _puntoInicial(ordenados, k, i),
    ];
    final asignaciones = List.filled(pixeles.length, 0);
    for (int it = 0; it < iteraciones; it++) {
      for (int i = 0; i < pixeles.length; i++) {
        final px = pixeles[i];
        var mejor = 0;
        var mejorD = double.infinity;
        for (int c = 0; c < centros.length; c++) {
          final d = _distancia(px.$1, px.$2, px.$3,
              centros[c].$1.toInt(), centros[c].$2.toInt(), centros[c].$3.toInt());
          if (d < mejorD) {
            mejorD = d;
            mejor = c;
          }
        }
        asignaciones[i] = mejor;
      }
      final suma = List.generate(k, (_) => <double>[0, 0, 0]);
      final conteo = List.filled(k, 0);
      for (int i = 0; i < pixeles.length; i++) {
        final px = pixeles[i];
        final s = suma[asignaciones[i]];
        s[0] += px.$1;
        s[1] += px.$2;
        s[2] += px.$3;
        conteo[asignaciones[i]]++;
      }
      for (int c = 0; c < k; c++) {
        if (conteo[c] == 0) continue;
        centros[c] = (
          suma[c][0] / conteo[c],
          suma[c][1] / conteo[c],
          suma[c][2] / conteo[c],
        );
      }
    }
    final conteo = List.filled(k, 0);
    for (final a in asignaciones) {
      conteo[a]++;
    }
    final resultado = <(int, int, int, int)>[];
    for (int c = 0; c < k; c++) {
      if (conteo[c] == 0) continue;
      resultado.add((
        centros[c].$1.round().clamp(0, 255),
        centros[c].$2.round().clamp(0, 255),
        centros[c].$3.round().clamp(0, 255),
        conteo[c],
      ));
    }
    resultado.sort((a, b) => b.$4.compareTo(a.$4));
    return resultado;
  }

  /// Fusiona grupos que el ojo no distingue (ΔE < 12), sumando su peso.
  List<(int, int, int, int)> _fusionarParecidos(
    List<(int, int, int, int)> grupos,
  ) {
    final salida = <(int, int, int, int)>[];
    for (final g in grupos) {
      var fusionado = false;
      for (var i = 0; i < salida.length; i++) {
        final s = salida[i];
        if (_distancia(g.$1, g.$2, g.$3, s.$1, s.$2, s.$3) < 0.055) {
          final peso = s.$4 + g.$4;
          salida[i] = (
            ((s.$1 * s.$4 + g.$1 * g.$4) / peso).round(),
            ((s.$2 * s.$4 + g.$2 * g.$4) / peso).round(),
            ((s.$3 * s.$4 + g.$3 * g.$4) / peso).round(),
            peso,
          );
          fusionado = true;
          break;
        }
      }
      if (!fusionado) salida.add(g);
    }
    salida.sort((a, b) => b.$4.compareTo(a.$4));
    return salida;
  }

  /// Descarta sombras y brillos especulares que no son color de la prenda.
  ///
  /// Solo se elimina un grupo oscuro si es pequeño y claramente más oscuro
  /// que el color dominante (una prenda negra tiene el grupo oscuro como
  /// principal y por tanto se conserva).
  List<(int, int, int, int)> _quitarSombrasYBrillos(
    List<(int, int, int, int)> grupos,
  ) {
    if (grupos.length <= 1) return grupos;
    final total = grupos.fold<int>(0, (s, g) => s + g.$4);
    final dominante = grupos.first;
    final lDominante = _luminancia(dominante.$1, dominante.$2, dominante.$3);
    final salida = <(int, int, int, int)>[];
    for (final g in grupos) {
      final presencia = g.$4 / total;
      final l = _luminancia(g.$1, g.$2, g.$3);
      final sombra = l < 16 && presencia < 0.14 && lDominante > 48;
      final brillo = l > 93 && presencia < 0.10 && lDominante < 72;
      if (sombra || brillo) continue;
      salida.add(g);
    }
    return salida.isEmpty ? [dominante] : salida;
  }

  double _luminancia(int r, int g, int b) =>
      (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255 * 100;

  /// k-means simple en RGB normalizado. Devuelve los centroides ordenados
  /// por tamaño de grupo (mayor primero).
  List<(int, int, int)> _agrupar(
    List<(int, int, int)> pixeles,
    int k,
    int iteraciones,
  ) {
    if (pixeles.isEmpty) return const [];
    // Inicialización: k puntos repartidos por la lista ordenada por
    // luminancia (mejor que al azar para resultados estables).
    final ordenados = pixeles.toList()
      ..sort((a, b) => (a.$1 + a.$2 + a.$3).compareTo(b.$1 + b.$2 + b.$3));
    final centros = <(double, double, double)>[
      for (int i = 0; i < k; i++) _puntoInicial(ordenados, k, i),
    ];

    var asignaciones = List.filled(pixeles.length, 0);
    for (int it = 0; it < iteraciones; it++) {
      // Asignar.
      for (int i = 0; i < pixeles.length; i++) {
        final px = pixeles[i];
        var mejor = 0;
        var mejorD = double.infinity;
        for (int c = 0; c < centros.length; c++) {
          final d = _distancia(px.$1, px.$2, px.$3, centros[c].$1.toInt(),
              centros[c].$2.toInt(), centros[c].$3.toInt());
          if (d < mejorD) {
            mejorD = d;
            mejor = c;
          }
        }
        asignaciones[i] = mejor;
      }
      // Recalcular centroides.
      final suma = List.generate(
          k, (_) => <double>[0, 0, 0]);
      final conteo = List.filled(k, 0);
      for (int i = 0; i < pixeles.length; i++) {
        final px = pixeles[i];
        final s = suma[asignaciones[i]];
        s[0] += px.$1;
        s[1] += px.$2;
        s[2] += px.$3;
        conteo[asignaciones[i]]++;
      }
      for (int c = 0; c < k; c++) {
        if (conteo[c] == 0) continue;
        centros[c] = (
          suma[c][0] / conteo[c],
          suma[c][1] / conteo[c],
          suma[c][2] / conteo[c],
        );
      }
    }

    // Consolidar por conteo.
    final conteo = List.filled(k, 0);
    for (final a in asignaciones) {
      conteo[a]++;
    }
    final resultado = <(int, int, int, int)>[];
    for (int c = 0; c < k; c++) {
      if (conteo[c] == 0) continue;
      resultado.add((
        centros[c].$1.round().clamp(0, 255),
        centros[c].$2.round().clamp(0, 255),
        centros[c].$3.round().clamp(0, 255),
        conteo[c],
      ));
    }
    resultado.sort((a, b) => b.$4.compareTo(a.$4));

    // Quitar grupos casi idénticos al principal.
    final limpio = <(int, int, int)>[];
    for (final r in resultado) {
      final duplicado = limpio.any((l) =>
          _distancia(r.$1, r.$2, r.$3, l.$1, l.$2, l.$3) < 0.08);
      if (!duplicado) limpio.add((r.$1, r.$2, r.$3));
    }
    return limpio;
  }

  /// Distancia euclídea entre dos colores RGB, normalizada a 0-1.
  double _distancia(int r1, int g1, int b1, int r2, int g2, int b2) {
    final dr = (r1 - r2) / 255;
    final dg = (g1 - g2) / 255;
    final db = (b1 - b2) / 255;
    return math.sqrt(dr * dr + dg * dg + db * db) / math.sqrt(3);
  }

  String _nombreSeguro(String nombre) {
    final limpio = nombre
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_');
    return limpio.length > 40 ? limpio.substring(0, 40) : limpio;
  }
}
