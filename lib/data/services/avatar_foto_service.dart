import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Guarda las fotografías del CUERPO del usuario que sirven de avatar 2D.
///
/// - Carpeta dedicada `avatar/` (fuera de `fotos/`) para que la limpieza de
///   huérfanos del armario no las borre nunca.
/// - Redimensiona a 1600 px máx. y guarda JPEG 90: calidad suficiente para
///   verse bien en pantalla sin ocupar demasiado.
/// - Todo local, con consentimiento explícito; el borrado del avatar borra
///   también estos archivos.
class AvatarFotoService {
  AvatarFotoService({this.directorioBase});

  /// Directorio base opcional (para pruebas).
  final Directory? directorioBase;

  static const int _maxLado = 1600;

  /// Ángulos admitidos, en el orden en que se muestran.
  static const List<String> angulos = ['frontal', 'lateral', 'espalda'];

  Future<Directory> _carpeta() async {
    final base = directorioBase ?? await getApplicationSupportDirectory();
    final carpeta = Directory(p.join(base.path, 'avatar'));
    if (!carpeta.existsSync()) {
      await carpeta.create(recursive: true);
    }
    return carpeta;
  }

  /// Copia y optimiza la foto original a la carpeta del avatar y devuelve
  /// la ruta resultante, junto a las dimensiones finales de la imagen
  /// (necesarias para normalizar la pose detectada sobre la ORIGINAL).
  Future<({String ruta, int ancho, int alto})> guardar(
    String origen, {
    required String angulo,
  }) async {
    final carpeta = await _carpeta();
    final bytes = await File(origen).readAsBytes();
    final marca = DateTime.now().microsecondsSinceEpoch;
    final destino = p.join(carpeta.path, 'cuerpo_${angulo}_$marca.jpg');

    final resultado = await Isolate.run(() async {
      final imagen = img.decodeImage(bytes);
      if (imagen == null) {
        throw const FormatException('No se pudo leer la imagen.');
      }
      final mayor = math.max(imagen.width, imagen.height);
      var optimizada = imagen;
      if (mayor > _maxLado) {
        final factor = _maxLado / mayor;
        optimizada = img.copyResize(
          imagen,
          width: (imagen.width * factor).round(),
          height: (imagen.height * factor).round(),
          interpolation: img.Interpolation.average,
        );
      }
      await File(destino)
          .writeAsBytes(img.encodeJpg(optimizada, quality: 90));
      return (ancho: optimizada.width, alto: optimizada.height);
    });

    return (ruta: destino, ancho: resultado.ancho, alto: resultado.alto);
  }

  Future<void> borrar(String? ruta) async {
    if (ruta == null || ruta.isEmpty) return;
    final archivo = File(ruta);
    if (await archivo.exists()) {
      try {
        await archivo.delete();
      } catch (_) {
        // Si el sistema lo tiene bloqueado, se limpia al borrar el avatar.
      }
    }
  }

  /// Borra TODAS las fotos del avatar (al eliminar el avatar completo).
  Future<int> borrarTodo() async {
    final carpeta = await _carpeta();
    if (!carpeta.existsSync()) return 0;
    var borradas = 0;
    await for (final archivo
        in carpeta.list(recursive: false, followLinks: false)) {
      if (archivo is File) {
        try {
          await archivo.delete();
          borradas++;
        } catch (_) {}
      }
    }
    return borradas;
  }

  /// Detecta si la imagen necesita rotación EXIF aplicada (devuelve los
  /// bytes tal cual: la app de Android guarda JPG ya orientado con
  /// image_picker; aquí solo se decodifica para pose y dimensiones).
  Future<Uint8List?> leerBytes(String ruta) async {
    final archivo = File(ruta);
    if (!await archivo.exists()) return null;
    return archivo.readAsBytes();
  }
}
