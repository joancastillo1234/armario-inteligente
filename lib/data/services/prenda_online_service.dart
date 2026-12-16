import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Descarga los datos mínimos de una prenda de una tienda online para el
/// PROBADOR: imagen del producto y título.
///
/// - Solo se ejecuta cuando el usuario lo pide (pega un enlace).
/// - Lee las metaetiquetas Open Graph estándar (`og:image`, `og:title`).
///   Si la tienda no las publica, se avisa y el usuario puede subir una
///   captura o foto de la prenda.
/// - No guarda nada permanente: la imagen vive en el caché temporal y se
///   puede borrar desde Ajustes.
class PrendaOnline {
  const PrendaOnline({
    required this.url,
    required this.titulo,
    required this.imagenUrl,
    this.imagenBytes,
  });

  final String url;
  final String titulo;
  final String? imagenUrl;
  final Uint8List? imagenBytes;
}

class PrendaOnlineService {
  PrendaOnlineService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  static const Duration _timeout = Duration(seconds: 12);

  Future<PrendaOnline> cargar(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null ||
        !(uri.scheme == 'http' || uri.scheme == 'https') ||
        uri.host.isEmpty) {
      throw const FormatException(
          'Ese texto no parece un enlace web (http o https).');
    }

    final respuesta = await _cliente
        .get(uri, headers: {
          'User-Agent':
              'Mozilla/5.0 (compatible; TEVISTO/1.0; probador de prendas)',
          'Accept': 'text/html,application/xhtml+xml',
        })
        .timeout(_timeout);
    if (respuesta.statusCode < 200 || respuesta.statusCode >= 400) {
      throw FormatException(
          'La tienda respondió ${respuesta.statusCode}; no pude leer la '
          'página del producto.');
    }

    final titulo = _meta(respuesta.body, 'og:title') ??
        _tituloTag(respuesta.body) ??
        uri.host;
    final imagenUrl = _meta(respuesta.body, 'og:image') ??
        _meta(respuesta.body, 'twitter:image');

    Uint8List? bytes;
    if (imagenUrl != null) {
      bytes = await _descargarImagen(imagenUrl, base: uri);
    }

    return PrendaOnline(
      url: url.trim(),
      titulo: _limpiar(titulo),
      imagenUrl: imagenUrl,
      imagenBytes: bytes,
    );
  }

  Future<Uint8List?> _descargarImagen(String url, {Uri? base}) async {
    final uri = Uri.tryParse(url);
    final finalUri = uri == null
        ? null
        : (uri.scheme.isEmpty && base != null
            ? base.resolve(url)
            : uri);
    if (finalUri == null ||
        !(finalUri.scheme == 'http' || finalUri.scheme == 'https')) {
      return null;
    }
    try {
      final r = await _cliente
          .get(finalUri, headers: {'User-Agent': 'Mozilla/5.0 (compatible; TEVISTO/1.0)'})
          .timeout(_timeout);
      if (r.statusCode >= 200 && r.statusCode < 400 && r.bodyBytes.isNotEmpty) {
        return r.bodyBytes;
      }
    } catch (_) {
      return null;
    }
    return null;
  }

  /// Guarda la imagen descargada en el caché temporal y devuelve la ruta
  /// (para reutilizar el mismo flujo de superposición que las fotos).
  Future<String> guardarEnCache(PrendaOnline prenda) async {
    final bytes = prenda.imagenBytes;
    if (bytes == null) {
      throw const FormatException('No hay imagen descargada que guardar.');
    }
    return guardarBytesEnCache(bytes);
  }

  /// Guarda unos bytes de imagen en el caché temporal del probador
  /// (sirve tanto para la imagen descargada del enlace como para una
  /// foto o captura elegida por el usuario).
  Future<String> guardarBytesEnCache(
    Uint8List bytes, {
    String prefijo = 'prenda_online',
  }) async {
    if (bytes.isEmpty) {
      throw const FormatException('La imagen está vacía.');
    }
    final temp = await getTemporaryDirectory();
    final carpeta = Directory(p.join(temp.path, 'probador'));
    if (!carpeta.existsSync()) await carpeta.create(recursive: true);
    final marca = DateTime.now().microsecondsSinceEpoch;
    final ruta = p.join(carpeta.path, '${prefijo}_$marca.jpg');
    await File(ruta).writeAsBytes(bytes);
    return ruta;
  }

  String? _meta(String html, String propiedad) {
    final patrones = [
      RegExp(
        '<meta[^>]+property=["\']$propiedad["\'][^>]+content=["\']([^"\']+)["\']',
        caseSensitive: false,
      ),
      RegExp(
        '<meta[^>]+content=["\']([^"\']+)["\'][^>]+property=["\']$propiedad["\']',
        caseSensitive: false,
      ),
      RegExp(
        '<meta[^>]+name=["\']$propiedad["\'][^>]+content=["\']([^"\']+)["\']',
        caseSensitive: false,
      ),
    ];
    for (final patron in patrones) {
      final m = patron.firstMatch(html);
      if (m != null) return m.group(1);
    }
    return null;
  }

  String? _tituloTag(String html) {
    final m = RegExp(
      '<title[^>]*>([^<]+)</title>',
      caseSensitive: false,
    ).firstMatch(html);
    return m?.group(1);
  }

  String _limpiar(String s) {
    var texto = s
        .replaceAll(RegExp(r'&amp;'), '&')
        .replaceAll(RegExp(r'&quot;'), '"')
        .replaceAll(RegExp(r'&#39;|&apos;'), "'")
        .replaceAll(RegExp(r'&lt;'), '<')
        .replaceAll(RegExp(r'&gt;'), '>')
        .trim();
    if (texto.length > 120) texto = '${texto.substring(0, 117)}…';
    return texto;
  }

  void liberar() {
    _cliente.close();
  }
}
