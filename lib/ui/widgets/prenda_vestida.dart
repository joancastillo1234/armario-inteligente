import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../data/services/image_service.dart';
import '../../domain/models/enums.dart';

/// Capas de visualización del probador: la misma prenda recortada se puede
/// ver tal cual, teñida con su color principal, con una trama de tejido
/// según el material o coloreada por nivel de capa.
enum ModoVistaPrenda {
  prenda,
  color,
  textura,
  capas;

  String get etiqueta => switch (this) {
        ModoVistaPrenda.prenda => 'Prenda',
        ModoVistaPrenda.color => 'Color',
        ModoVistaPrenda.textura => 'Textura',
        ModoVistaPrenda.capas => 'Capas',
      };

  IconData get icono => switch (this) {
        ModoVistaPrenda.prenda => Icons.checkroom,
        ModoVistaPrenda.color => Icons.palette_outlined,
        ModoVistaPrenda.textura => Icons.grid_on,
        ModoVistaPrenda.capas => Icons.layers_outlined,
      };
}

/// Caché local de recortes con transparencia.
///
/// Los recortes se calculan una vez en un isolate (para no congelar la UI),
/// se guardan en la carpeta temporal de la app y se reutilizan mientras la
/// foto no cambie.
class RecortePrendaCache {
  RecortePrendaCache._();

  static final Map<String, Uint8List> _memoria = {};
  static bool _sinDirectorio = false;

  /// Solo para pruebas o para precargar un recorte ya calculado.
  static void guardarEnMemoria(String clave, Uint8List bytes) {
    _memoria[clave] = bytes;
  }

  static void limpiarMemoria() => _memoria.clear();

  static String _clave(String ruta) {
    final f = File(ruta);
    var sello = '';
    try {
      final st = f.statSync();
      sello = '${st.size}_${st.modified.millisecondsSinceEpoch}';
    } catch (_) {
      sello = '0';
    }
    final hash = sha1.convert('$ruta|$sello'.codeUnits).toString();
    return hash;
  }

  static Future<Uint8List?> obtener(String ruta) async {
    final clave = _clave(ruta);
    final enMemoria = _memoria[clave];
    if (enMemoria != null) return enMemoria;
    try {
      final f = File(ruta);
      if (!await f.exists()) return null;
      final cache = await _carpetaCache();
      if (cache != null) {
        final archivo = File(p.join(cache.path, '$clave.png'));
        if (await archivo.exists()) {
          final bytes = await archivo.readAsBytes();
          if (bytes.isNotEmpty) {
            _memoria[clave] = bytes;
            return bytes;
          }
        }
      }
      final originales = await f.readAsBytes();
      final recorte = await Isolate.run(
        () => ImageService().recortarPrenda(originales),
      );
      _memoria[clave] = recorte;
      if (cache != null) {
        try {
          await File(p.join(cache.path, '$clave.png')).writeAsBytes(recorte);
        } catch (_) {}
      }
      return recorte;
    } catch (_) {
      return null;
    }
  }

  static Future<Directory?> _carpetaCache() async {
    if (_sinDirectorio) return null;
    try {
      final base = await getTemporaryDirectory();
      final carpeta = Directory(p.join(base.path, 'recortes_prenda'));
      if (!await carpeta.exists()) await carpeta.create(recursive: true);
      return carpeta;
    } catch (_) {
      _sinDirectorio = true;
      return null;
    }
  }
}

/// Prenda recortada y compuesta sobre el cuerpo, sin tarjetas ni etiquetas
/// flotantes. Si todavía no hay recorte (o la foto falla), dibuja una
/// silueta discreta del tipo de prenda con su color, nunca una burbuja.
class PrendaVestida extends StatefulWidget {
  const PrendaVestida({
    super.key,
    required this.ruta,
    required this.categoria,
    required this.colorHex,
    this.material,
    this.nivelCapa = 1,
    this.modo = ModoVistaPrenda.prenda,
    this.opacidad = 1,
    this.bytesPrecargados,
    this.claveMemoria,
  });

  final String? ruta;
  final Categoria categoria;
  final String colorHex;
  final String? material;
  final int nivelCapa;
  final ModoVistaPrenda modo;
  final double opacidad;
  final Uint8List? bytesPrecargados;
  final String? claveMemoria;

  @override
  State<PrendaVestida> createState() => _PrendaVestidaState();
}

class _PrendaVestidaState extends State<PrendaVestida> {
  Future<Uint8List?>? _futuro;

  @override
  void initState() {
    super.initState();
    _calcular();
  }

  @override
  void didUpdateWidget(covariant PrendaVestida oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ruta != widget.ruta ||
        oldWidget.bytesPrecargados != widget.bytesPrecargados) {
      _calcular();
    }
  }

  void _calcular() {
    if (widget.bytesPrecargados != null) {
      _futuro = Future.value(widget.bytesPrecargados);
      return;
    }
    final clave = widget.claveMemoria;
    if (clave != null && RecortePrendaCache._memoria[clave] != null) {
      _futuro = Future.value(RecortePrendaCache._memoria[clave]);
      return;
    }
    final ruta = widget.ruta;
    _futuro = ruta == null ? Future.value(null) : RecortePrendaCache.obtener(ruta);
  }

  @override
  Widget build(BuildContext context) {
    final color = colorDeHex(widget.colorHex);
    return FutureBuilder<Uint8List?>(
      future: _futuro,
      builder: (context, snapshot) {
        final bytes = snapshot.data;
        if (bytes == null) {
          return Opacity(
            opacity: widget.opacidad,
            child: CustomPaint(
              painter: _SiluetaPrendaPainter(
                categoria: widget.categoria,
                color: _colorDeVista(color, widget.modo, widget.nivelCapa),
                textura: widget.modo == ModoVistaPrenda.textura,
              ),
              child: const SizedBox.expand(),
            ),
          );
        }
        final imagen = Image.memory(
          bytes,
          fit: BoxFit.contain,
          filterQuality: FilterQuality.medium,
          gaplessPlayback: true,
        );
        final Widget vestida = switch (widget.modo) {
          ModoVistaPrenda.prenda => imagen,
          ModoVistaPrenda.color => ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.lerp(color, Colors.white, 0.18)!,
                  color,
                  Color.lerp(color, Colors.black, 0.22)!,
                ],
                stops: const [0, 0.55, 1],
              ).createShader(rect),
              child: imagen,
            ),
          ModoVistaPrenda.textura => ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => _shaderTextura(
                rect,
                color,
                widget.material,
              ),
              child: imagen,
            ),
          ModoVistaPrenda.capas => ShaderMask(
              blendMode: BlendMode.srcIn,
              shaderCallback: (rect) => LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(
                      _colorPorNivel(widget.nivelCapa), Colors.white, 0.15)!,
                  _colorPorNivel(widget.nivelCapa),
                  Color.lerp(
                      _colorPorNivel(widget.nivelCapa), Colors.black, 0.18)!,
                ],
              ).createShader(rect),
              child: imagen,
            ),
        };
        return Opacity(opacity: widget.opacidad, child: vestida);
      },
    );
  }

  static Color _colorDeVista(Color base, ModoVistaPrenda modo, int nivel) =>
      switch (modo) {
        ModoVistaPrenda.capas => _colorPorNivel(nivel),
        ModoVistaPrenda.textura =>
          Color.lerp(base, Colors.grey, 0.15) ?? base,
        _ => base,
      };

  static Color _colorPorNivel(int nivel) => switch (nivel.clamp(1, 4)) {
        1 => const Color(0xFF2DD4BF),
        2 => const Color(0xFFF4B860),
        3 => const Color(0xFFF07A6A),
        _ => const Color(0xFF9B8AFB),
      };

  static Shader _shaderTextura(Rect rect, Color base, String? material) {
    final m = (material ?? '').toLowerCase();
    final claro = Color.lerp(base, Colors.white, 0.22)!;
    final oscuro = Color.lerp(base, Colors.black, 0.26)!;
    final esPunto = m.contains('punto') ||
        m.contains('lana') ||
        m.contains('jersey') ||
        m.contains('punto');
    final esDenim = m.contains('denim') ||
        m.contains('vaquero') ||
        m.contains('mezclilla');
    final esLino = m.contains('lino');
    if (esDenim) {
      // Sarga diagonal.
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [base, oscuro, base, claro, base],
        stops: const [0, 0.3, 0.5, 0.7, 1],
        tileMode: TileMode.repeated,
      ).createShader(rect);
    }
    if (esLino) {
      // Trama horizontal/vertical fina.
      return LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [base, claro, base, oscuro, base],
        stops: const [0, 0.2, 0.5, 0.8, 1],
        tileMode: TileMode.repeated,
      ).createShader(rect);
    }
    if (esPunto) {
      // Relieve de punto: franjas gruesas con contraste suave.
      return LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [oscuro, base, claro, base, oscuro],
        stops: const [0, 0.25, 0.5, 0.75, 1],
        tileMode: TileMode.repeated,
      ).createShader(rect);
    }
    // Tejido técnico/algodón: micro-trama repetida.
    return LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: [base, claro, base, oscuro, base],
      stops: const [0, 0.18, 0.5, 0.82, 1],
      tileMode: TileMode.repeated,
    ).createShader(rect);
  }
}

/// Silueta vectorial mínima de respaldo: se usa solo mientras se calcula el
/// recorte o si la foto no está disponible. Sin fondo, sin borde, sin texto.
class _SiluetaPrendaPainter extends CustomPainter {
  _SiluetaPrendaPainter({
    required this.categoria,
    required this.color,
    this.textura = false,
  });

  final Categoria categoria;
  final Color color;
  final bool textura;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.82)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final w = size.width;
    final h = size.height;
    final path = Path();

    switch (categoria) {
      case Categoria.pantalones:
      case Categoria.bermudas:
        final cintura = h * (categoria == Categoria.bermudas ? 0.5 : 0.94);
        path.moveTo(w * 0.2, 0);
        path.lineTo(w * 0.8, 0);
        path.lineTo(w * 0.9, cintura);
        path.lineTo(w * 0.6, cintura);
        path.lineTo(w * 0.5, h * 0.16);
        path.lineTo(w * 0.4, cintura);
        path.lineTo(w * 0.1, cintura);
        path.close();
        canvas.drawPath(path, paint);
        return;
      case Categoria.calzado:
        path.moveTo(w * 0.1, h * 0.2);
        path.lineTo(w * 0.42, h * 0.2);
        path.quadraticBezierTo(w * 0.55, h * 0.55, w * 0.9, h * 0.7);
        path.lineTo(w * 0.9, h * 0.95);
        path.lineTo(w * 0.1, h * 0.95);
        path.close();
        canvas.drawPath(path, paint);
        return;
      case Categoria.sombreros:
      case Categoria.gorras:
        canvas.drawOval(
            Rect.fromCenter(
                center: Offset(w / 2, h * 0.72), width: w, height: h * 0.4),
            paint);
        path.addRRect(RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.22, h * 0.12, w * 0.56, h * 0.58),
          Radius.circular(w * 0.2),
        ));
        canvas.drawPath(path, paint);
        return;
      default:
        // Camiseta / camisa / jersey / abrigo / vestido.
        final manga = w * 0.2;
        path.moveTo(w * 0.32, 0);
        path.lineTo(w * 0.68, 0);
        path.lineTo(w, h * 0.24);
        path.lineTo(w - manga * 0.45, h * 0.42);
        path.lineTo(w * 0.84, h * 0.3);
        path.lineTo(w * 0.86, h);
        path.lineTo(w * 0.14, h);
        path.lineTo(w * 0.16, h * 0.3);
        path.lineTo(manga * 0.45, h * 0.42);
        path.lineTo(0, h * 0.24);
        path.close();
        canvas.drawPath(path, paint);
        // Cuello en V suave.
        final cuello = Paint()
          ..color = Colors.black.withValues(alpha: 0.16)
          ..style = PaintingStyle.fill;
        final v = Path()
          ..moveTo(w * 0.32, 0)
          ..lineTo(w * 0.5, h * 0.18)
          ..lineTo(w * 0.68, 0)
          ..close();
        canvas.drawPath(v, cuello);
    }
    if (textura) {
      final linea = Paint()
        ..color = Colors.white.withValues(alpha: 0.12)
        ..strokeWidth = 1;
      for (var i = 1; i < 8; i++) {
        final y = h * i / 8;
        canvas.drawLine(Offset(0, y), Offset(w, y), linea);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SiluetaPrendaPainter old) =>
      old.categoria != categoria || old.color != color || old.textura != textura;
}

/// Nivel de capa para la vista «Capas»: usa el metadato guardado si existe o
/// lo deduce de la categoría con la misma regla que el probador.
int nivelVisualDePrenda(Prenda p) {
  final guardado = p.nivelCapa;
  if (guardado != null && guardado >= 1 && guardado <= 4) return guardado;
  if (p.categoria == Categoria.abrigos) return 4;
  if (p.categoria == Categoria.chaquetas) {
    final texto = '${p.nombre} ${p.subcategoria}'.toLowerCase();
    return (texto.contains('blazer') ||
            texto.contains('americana') ||
            p.formalidad >= 4)
        ? 3
        : 3;
  }
  if (p.categoria == Categoria.jerseys || p.categoria == Categoria.sudaderas) {
    return 2;
  }
  if (p.categoria == Categoria.camisas) return 2;
  return 1;
}

/// Orden de pintado sobre el cuerpo: de dentro hacia fuera, para que las
/// capas exteriores tapen a las interiores y los accesorios queden encima.
List<Prenda> ordenPintadoPrendas(Map<Rol, List<Prenda>> porRol) {
  final superiores = <Prenda>[
    ...?porRol[Rol.parteSuperior],
  ]..sort((a, b) {
      final na = nivelVisualDePrenda(a);
      final nb = nivelVisualDePrenda(b);
      final d = na.compareTo(nb);
      return d != 0 ? d : a.id.compareTo(b.id);
    });
  final cabeza = <Prenda>[
    ...?porRol[Rol.complemento]?.where((p) =>
        p.categoria == Categoria.sombreros ||
        p.categoria == Categoria.gorras ||
        p.categoria == Categoria.gafas),
  ];
  final otrosComplementos = <Prenda>[
    ...?porRol[Rol.complemento]?.where((p) =>
        p.categoria != Categoria.sombreros &&
        p.categoria != Categoria.gorras &&
        p.categoria != Categoria.gafas),
  ];
  return <Prenda>[
    ...?porRol[Rol.calzado],
    ...?porRol[Rol.parteInferior],
    ...superiores,
    ...?porRol[Rol.abrigo],
    ...?porRol[Rol.cinturon],
    ...?porRol[Rol.reloj],
    ...otrosComplementos,
    ...cabeza,
  ];
}

/// Etiqueta de rango del nivel de capa (para leyendas y pruebas).
String etiquetaNivelCapa(int nivel) => switch (nivel.clamp(1, 4)) {
      1 => 'Nivel 1 · base',
      2 => 'Nivel 2 · intermedia',
      3 => 'Nivel 3 · exterior ligera',
      _ => 'Nivel 4 · abrigo',
    };

/// Mezcla determinista para sombrear el color de una capa (útil en tests).
Color sombrearColor(Color base, double factor) {
  final h = hslDeColor(base);
  return colorDeHsl(h.$1, h.$2, (h.$3 * factor).clamp(0.05, 0.95));
}
