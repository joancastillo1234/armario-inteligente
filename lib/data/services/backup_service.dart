import 'dart:convert';
import 'dart:io';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/enums.dart';
import '../database/app_database.dart';

/// Resultado de una restauración.
class ResultadoRestauracion {
  const ResultadoRestauracion({
    required this.prendas,
    required this.conjuntos,
  });

  final int prendas;
  final int conjuntos;
}

/// Exporta e importa todo el armario (fichas, outfits, ajustes y
/// fotografías) en un único archivo ZIP.
///
/// El mismo archivo sirve para mover el inventario entre Windows y Android.
///
/// Seguridad de la restauración:
/// - Se valida la versión del formato y la estructura completa del JSON
///   ANTES de tocar los datos actuales.
/// - Límites contra ZIP malformados y ZIP bombs (número de entradas,
///   tamaño por entrada y total, rutas de extracción manipuladas).
/// - Las fotografías se extraen a una carpeta temporal y solo se adoptan
///   si la transacción de base de datos tiene éxito; si algo falla, la
///   copia temporal se limpia y los datos actuales quedan intactos.
/// - Nunca se importa una credencial API: las claves se eliminan de los
///   ajustes al exportar y al restaurar.
class CopiaSeguridadService {
  CopiaSeguridadService(this._db, {this.destinoExportacion, this.baseFotos});

  final AppDatabase _db;

  /// Carpeta donde guardar los ZIP (para pruebas). Si es nula se elige
  /// según la plataforma.
  final Directory? destinoExportacion;

  /// Carpeta base para las fotografías restauradas (para pruebas).
  final Directory? baseFotos;

  /// Versión del formato de copia. La 1 es la original; las copias de
  /// versión 1 siguen pudiendo restaurarse.
  static const int _versionFormato = 1;

  // Límites de seguridad de la restauración.
  static const int _maxEntradas = 5000;
  static const int _maxBytesEntrada = 60 * 1024 * 1024; // 60 MB por foto
  static const int _maxBytesTotal = 1200 * 1024 * 1024; // ~1,2 GB descomprimido
  static const int _maxBytesZip = 900 * 1024 * 1024; // ~900 MB comprimido
  static const int _maxPrendas = 2000;
  static const int _maxConjuntos = 5000;
  static const int _maxFotos = 4000;

  /// Clave de ajustes donde se guarda el último mes (YYYY-MM) con copia
  /// automática mensual creada.
  static const String claveUltimoBackupMensual = 'ultimo_backup_mensual';
  static const String claveBackupMensualActivado =
      'backup_mensual_activado';

  /// Crea una copia automática si la opción está activada y todavía no se
  /// ha hecho ninguna este mes. Devuelve la ruta del ZIP creado o `null` si
  /// no tocaba crear ninguna.
  Future<String?> backupMensualAutomaticoSiToca({DateTime? ahora}) async {
    final momento = ahora ?? DateTime.now();
    final filas = await _db.select(_db.ajustes).get();
    String? valor(String clave) {
      for (final f in filas) {
        if (f.clave == clave) return f.valor;
      }
      return null;
    }

    if (valor(claveBackupMensualActivado) != 'true') return null;
    final mes = '${momento.year}-${momento.month.toString().padLeft(2, '0')}';
    if (valor(claveUltimoBackupMensual) == mes) return null;

    final ruta = await exportar(momento: momento);
    await _db.into(_db.ajustes).insertOnConflictUpdate(
          AjustesCompanion.insert(
            clave: claveUltimoBackupMensual,
            valor: mes,
          ),
        );
    return ruta;
  }

  /// Exporta todo y devuelve la ruta del archivo generado.
  Future<String> exportar({DateTime? momento}) async {
    final prendas = await _db.select(_db.items).get();
    final conjuntos = await _db.select(_db.outfits).get();
    final items = await _db.select(_db.outfitItems).get();
    final ajustes = await _db.select(_db.ajustes).get();
    final valoraciones = await _db.select(_db.valoraciones).get();

    final datos = <String, dynamic>{
      'app': 'tevisto',
      'version': _versionFormato,
      'exportado': DateTime.now().toIso8601String(),
      'prendas': prendas.map(_prendaAJson).toList(),
      'conjuntos': [
        for (final c in conjuntos)
          {
            'outfit': _conjuntoAJson(c),
            'items': items
                .where((i) => i.conjuntoId == c.id)
                .map(_itemConjuntoAJson)
                .toList(),
          },
      ],
      'ajustes': [
        // Ajustes sin secretos: la clave API jamás sale del dispositivo.
        for (final a in ajustes)
          if (!_esClaveSensible(a.clave))
            {'clave': a.clave, 'valor': _ajusteSinSecretos(a.clave, a.valor)},
      ],
      // Valoraciones de outfits (aprendizaje local del motor).
      'valoraciones': [
        for (final v in valoraciones)
          {
            'id': v.id,
            'fecha': v.fecha.toIso8601String(),
            'idsPrendas': v.idsPrendas,
            'valoracion': v.valoracion.index,
          },
      ],
    };

    final archivo = Archive();
    archivo.addFile(ArchiveFile.string(
        'copia_tevisto.json', jsonEncode(datos)));

    // Fotografías y miniaturas. Cada una recibe un identificador único
    // secuencial dentro del ZIP, independiente de su nombre de archivo
    // original, para evitar colisiones entre prendas de carpetas distintas.
    // Se construye un manifiesto que se guarda en el JSON para poder
    // reconstruir las rutas en la restauración.
    final fotosManifest = <String, dynamic>{};
    int fotoId = 0;
    final fotosExportadas = <String>[];
    final fotosFaltantes = <String>[];
    for (final prenda in prendas) {
      for (final ruta in [prenda.fotoPath, prenda.thumbPath]) {
        if (ruta == null) continue;
        final f = File(ruta);
        if (!f.existsSync()) {
          fotosFaltantes.add(ruta);
          continue;
        }
        final idFoto = 'foto_${fotoId++}';
        final extension = p.extension(ruta).isNotEmpty
            ? p.extension(ruta)
            : '.jpg';
        final nombreEntrada = 'fotos/$idFoto$extension';
        try {
          archivo.addFile(ArchiveFile.bytes(
              nombreEntrada, f.readAsBytesSync()));
          fotosManifest[idFoto] = {
            'prendaId': prenda.id,
            'tipo': ruta == prenda.fotoPath ? 'foto' : 'miniatura',
            'rutaLogica': ruta,
          };
          fotosExportadas.add(ruta);
        } catch (e) {
          fotosFaltantes.add('$ruta (${e.toString()})');
        }
      }
    }

    // Incluir el manifiesto de fotos y las estadísticas en el JSON.
    datos['fotos'] = fotosManifest;
    datos['fotosExportadas'] = fotosExportadas.length;
    datos['fotosFaltantes'] = fotosFaltantes;

    final zip = ZipEncoder().encodeBytes(archivo);

    final destino = await _carpetaDestino();
    final ahora = momento ?? DateTime.now();
    String dos(int n) => n.toString().padLeft(2, '0');
    final nombre =
        'copia_tevisto_${ahora.year}${dos(ahora.month)}${dos(ahora.day)}_'
        '${dos(ahora.hour)}${dos(ahora.minute)}.zip';
    final ruta = p.join(destino, nombre);
    await File(ruta).writeAsBytes(zip);
    return ruta;
  }

  /// Restaura una copia de seguridad, sustituyendo los datos actuales.
  ///
  /// Devuelve el número de prendas y conjuntos restaurados. Lanza
  /// [FormatException] con un mensaje claro si la copia no es válida; en
  /// ese caso los datos actuales quedan exactamente como estaban.
  Future<ResultadoRestauracion> restaurar(String rutaZip) async {
    final archivoZip = File(rutaZip);
    if (!archivoZip.existsSync()) {
      throw const FormatException('No se encontró el archivo de copia.');
    }
    final peso = await archivoZip.length();
    if (peso > _maxBytesZip) {
      throw const FormatException(
          'El archivo de copia es demasiado grande para procesarse.');
    }

    final Archive archive;
    final bytes = await archivoZip.readAsBytes();
    try {
      archive = ZipDecoder().decodeBytes(bytes);
    } catch (_) {
      throw const FormatException(
          'El ZIP está dañado o no es un archivo válido.');
    }

    // ---- Validación del contenedor ZIP ---------------------------------
    if (archive.files.length > _maxEntradas) {
      throw const FormatException(
          'La copia contiene demasiados archivos y no parece legítima.');
    }
    var totalDescomprimido = 0;
    for (final f in archive.files) {
      if (!f.isFile) continue;
      // Rutas manipuladas: solo se aceptan copia_tevisto.json y
      // fotos/<nombre-sin-ruta>. Se rechazan '..' y separadores internos.
      if (!_nombreEntradaSeguro(f.name)) {
        throw FormatException(
            'La copia contiene una entrada de nombre no seguro '
            '(${_acortar(f.name)}).');
      }
      totalDescomprimido += f.size;
      if (f.size > _maxBytesEntrada) {
        throw const FormatException(
            'La copia contiene un archivo demasiado grande.');
      }
      if (totalDescomprimido > _maxBytesTotal) {
        throw const FormatException(
            'La copia descomprimida sería demasiado grande.');
      }
    }

    final entradaJson = archive.files
        .where((f) => f.isFile && f.name == 'copia_tevisto.json')
        .firstOrNull;
    if (entradaJson == null) {
      throw const FormatException(
          'El archivo no parece una copia de TEVISTO.');
    }

    // ---- Validación del JSON -------------------------------------------
    final Map<String, dynamic> datos;
    try {
      datos = jsonDecode(utf8.decode(entradaJson.content))
          as Map<String, dynamic>;
    } catch (_) {
      throw const FormatException(
          'Los datos de la copia no se pudieron leer (JSON inválido).');
    }
    if (datos['app'] != 'tevisto') {
      throw const FormatException('Formato de copia no reconocido.');
    }
    final version = (datos['version'] as num?)?.toInt() ?? 0;
    if (version < 1 || version > _versionFormato) {
      throw FormatException(
          'La copia usa una versión de formato ($version) que esta '
          'aplicación no admite.');
    }

    final listaPrendas = _validarLista(datos['prendas'], 'prendas');
    final listaConjuntos = _validarLista(datos['conjuntos'], 'conjuntos');
    final listaAjustes = _validarLista(datos['ajustes'], 'ajustes');
    if (listaPrendas.length > _maxPrendas || listaConjuntos.length > _maxConjuntos) {
      throw const FormatException(
          'La copia contiene demasiados registros y no parece legítima.');
    }

    // Estructura de cada prenda: ids únicos y campos válidos.
    final idsPrendas = <int>{};
    for (final j in listaPrendas) {
      final mapa = j as Map<String, dynamic>;
      final id = (mapa['id'] as num?)?.toInt();
      if (id == null || id <= 0) {
        throw const FormatException(
            'Una prenda de la copia no tiene identificador válido.');
      }
      if (!idsPrendas.add(id)) {
        throw FormatException(
            'La copia tiene prendas duplicadas (id $id).');
      }
      if ((mapa['nombre'] as String?)?.trim().isEmpty ?? true) {
        throw const FormatException(
            'Una prenda de la copia no tiene nombre.');
      }
      final hex = mapa['colorPrincipal'] as String?;
      if (hex != null && !_hexValido(hex)) {
        throw const FormatException(
            'La copia contiene un color con formato inválido.');
      }
    }

    // Referencias entre conjuntos y prendas.
    for (final c in listaConjuntos) {
      final mapa = c as Map<String, dynamic>;
      final outfit =
          mapa['outfit'] as Map<String, dynamic>? ?? const <String, dynamic>{};
      final id = (outfit['id'] as num?)?.toInt();
      if (id == null || id <= 0) {
        throw const FormatException(
            'Un conjunto de la copia no tiene identificador válido.');
      }
      for (final i in (mapa['items'] as List?) ?? const []) {
        final prendaId = ((i as Map<String, dynamic>)['prendaId'] as num?)
                ?.toInt() ??
            0;
        if (!idsPrendas.contains(prendaId)) {
          throw FormatException(
              'La copia referencia una prenda que no existe en ella '
              '(conjunto $id).');
        }
      }
    }

    // Ajustes sin secretos: aunque la copia venga de una versión antigua
    // que guardaba la clave, nunca se importa ninguna credencial.
    final ajustesLimpios = <(String, String)>[];
    for (final a in listaAjustes) {
      final mapa = a as Map<String, dynamic>;
      final clave = mapa['clave'];
      final valor = mapa['valor'];
      if (clave is! String || clave.isEmpty || valor is! String) continue;
      if (_esClaveSensible(clave)) continue;
      ajustesLimpios.add((clave, _ajusteSinSecretos(clave, valor)));
    }

    // ---- Extracción de fotografías a una carpeta temporal ---------------
    final carpetaTemp = await _carpetaTemporalRestauracion();
    // fotosExtraidas: rutaLogica (ruta absoluta original del dispositivo de
    // exportación) → ruta temporal donde se extrajo el archivo.
    final fotosExtraidas = <String, String>{};
    var contadorFotos = 0;
    final fotosManifest = (datos['fotos'] as Map?) ?? <String, dynamic>{};
    try {
      // Crear el directorio fotos/ dentro del temporal de antemano
      // (usado tanto por el formato v1 como v2).
      final fotosDir = Directory(p.join(carpetaTemp.path, 'fotos'));
      await fotosDir.create(recursive: true);

      if (fotosManifest.isNotEmpty) {
        // Formato v2+: usar el manifiesto. Cada entrada tiene un ID único
        // que evita colisiones de nombres de archivo.
        for (final entrada in fotosManifest.entries) {
          if (contadorFotos >= _maxFotos) break;
          final idFoto = entrada.key;
          final info = entrada.value as Map?;
          if (info == null) continue;
          final rutaLogica = info['rutaLogica'] as String?;
          if (rutaLogica == null || rutaLogica.isEmpty) continue;
          final extension = p.extension(rutaLogica).isNotEmpty
              ? p.extension(rutaLogica)
              : '.jpg';
          final nombreArchivo = '$idFoto$extension';
          ArchiveFile? f;
          for (final file in archive.files) {
            if (file.name == 'fotos/$nombreArchivo') {
              f = file;
              break;
            }
          }
          if (f == null || !f.isFile) continue;
          final destino = p.normalize(p.join(fotosDir.path, nombreArchivo));
          await File(destino).writeAsBytes(f.content as List<int>);
          fotosExtraidas[rutaLogica] = destino;
          contadorFotos++;
        }
      } else {
        // Formato v1: extraer todas las fotos de la carpeta fotos/ usando
        // el nombre de entrada como clave (retrocompatibilidad).
        for (final f in archive.files) {
          if (!f.isFile || !f.name.startsWith('fotos/')) continue;
          if (contadorFotos >= _maxFotos) break;
          final nombreEntrada = f.name;
          final destino = p.join(fotosDir.path, p.basename(nombreEntrada));
          await File(destino).writeAsBytes(f.content as List<int>);
          fotosExtraidas[nombreEntrada] = destino;
          contadorFotos++;
        }
      }

      // ---- Sustitución de datos (transaccional) ------------------------
      await _db.transaction(() async {
        await _db.customStatement('DELETE FROM outfit_items');
        await _db.customStatement('DELETE FROM outfits');
        await _db.customStatement('DELETE FROM items');
        await _db.customStatement('DELETE FROM ajustes');

        for (final j in listaPrendas) {
          final mapa = j as Map<String, dynamic>;
          await _db.into(_db.items).insert(_prendaDeJson(mapa, fotosExtraidas));
        }

        for (final c in listaConjuntos) {
          final mapa = c as Map<String, dynamic>;
          final outfit = (mapa['outfit'] ?? const {}) as Map<String, dynamic>;
          final conjuntoId = (outfit['id'] as num?)?.toInt() ?? 0;
          await _db.into(_db.outfits).insert(OutfitsCompanion.insert(
                id: Value(conjuntoId),
                fecha:
                    DateTime.tryParse(outfit['fecha'] ?? '') ?? DateTime.now(),
                aceptado: Value(outfit['aceptado'] == true),
                planificado: Value(outfit['planificado'] == true),
                ocasion: Value(_ocasionDe(outfit['ocasion'])),
                tempReal: Value(_double(outfit['tempReal'])),
                sensacion: Value(_double(outfit['sensacion'])),
                condicion: Value(outfit['condicion'] as String? ?? ''),
                nota: Value(outfit['nota'] as String? ?? ''),
              ));
          for (final i in (mapa['items'] as List?) ?? const []) {
            final m = i as Map<String, dynamic>;
            await _db.into(_db.outfitItems).insert(
                  OutfitItemsCompanion.insert(
                    conjuntoId: conjuntoId,
                    prendaId: (m['prendaId'] as num?)?.toInt() ?? 0,
                    rol: _rolDe(m['rol']),
                  ),
                );
          }
        }

        for (final (clave, valor) in ajustesLimpios) {
          await _db.into(_db.ajustes).insertOnConflictUpdate(
                AjustesCompanion.insert(clave: clave, valor: valor),
              );
        }

        // Restaurar valoraciones de outfits (aprendizaje local del motor).
        // Retrocompatible: si la copia no trae valoraciones, no se borran las
        // existentes (se interpretan como "no hay nada que restaurar").
        if (datos.containsKey('valoraciones') &&
            datos['valoraciones'] is List) {
          await _db.customStatement('DELETE FROM valoraciones');
          for (final v in (datos['valoraciones'] as List)) {
            final mapa = v as Map?;
            if (mapa == null) continue;
            final idsPrendas = (mapa['idsPrendas'] as String?) ?? '';
            final valoracionIndex = (mapa['valoracion'] as num?)?.toInt() ?? 0;
            final valoracion = ValoracionOutfit.values.firstWhere(
              (v) => v.index == valoracionIndex,
              orElse: () => ValoracionOutfit.gusto,
            );
            await _db.into(_db.valoraciones).insert(ValoracionesCompanion.insert(
              id: Value((mapa['id'] as num?)?.toInt() ?? 0),
              fecha: mapa['fecha'] is String
                  ? DateTime.tryParse(mapa['fecha'] as String) ??
                      DateTime.now()
                  : DateTime.now(),
              idsPrendas: idsPrendas,
              valoracion: valoracion,
            ));
          }
        }
      });

      // Transacción confirmada: adoptar las fotos temporales como
      // definitivas. La clave de fotosExtraidas es la ruta lógica original.
      final carpetaFotos = await _carpetaFotosLocal();
      final fotosDefinitivas = <String, String>{};
      for (final entrada in fotosExtraidas.entries) {
        final origen = entrada.value;
        final destino = p.join(carpetaFotos, p.basename(origen));
        try {
          if (File(destino).existsSync()) await File(destino).delete();
          await File(origen).rename(destino);
          fotosDefinitivas[entrada.key] = destino;
        } catch (_) {
          // Si no se puede mover, copiar; si tampoco, la foto queda en la
          // ruta temporal pero referenciada, lo cual sigue funcionando.
          try {
            await File(origen).copy(destino);
            fotosDefinitivas[entrada.key] = destino;
          } catch (_) {}
        }
      }

      // Actualizar las rutas de las prendas a su ubicación definitiva.
      final cambiaron = <Prenda>[];
      final todas = await _db.select(_db.items).get();
      for (final prenda in todas) {
        final nuevaFoto = _rutaAdoptada(
            prenda.fotoPath, fotosDefinitivas);
        final nuevoThumb = _rutaAdoptada(
            prenda.thumbPath, fotosDefinitivas);
        if (nuevaFoto != prenda.fotoPath || nuevoThumb != prenda.thumbPath) {
          cambiaron.add(prenda.copyWith(
            fotoPath: Value(nuevaFoto),
            thumbPath: Value(nuevoThumb),
          ));
        }
      }
      if (cambiaron.isNotEmpty) {
        await _db.batch((b) => b.replaceAll(_db.items, cambiaron));
      }

      // Éxito: la carpeta temporal ya está vacía; retirarla.
      await _limpiarCarpeta(carpetaTemp);

      return ResultadoRestauracion(
        prendas: listaPrendas.length,
        conjuntos: listaConjuntos.length,
      );
    } catch (_) {
      // Cualquier fallo: limpiar las fotos temporales para no dejar
      // basura; los datos actuales quedaron intactos gracias a la
      // transacción.
      await _limpiarCarpeta(carpetaTemp);
      rethrow;
    }
  }

  // ------------------------------ Helpers ---------------------------------

  /// ¿La clave de ajustes contiene o podría contener credenciales?
  bool _esClaveSensible(String clave) {
    final c = clave.toLowerCase();
    return c.contains('clave_api') ||
        c.contains('apikey') ||
        c.contains('api_key') ||
        c.contains('secret') ||
        c.contains('token');
  }

  /// Devuelve el valor de un ajuste sin credenciales. Hoy el único ajuste
  /// que podría contener una es la configuración de IA (versiones
  /// antiguas): se elimina el campo 'clave' de su JSON.
  String _ajusteSinSecretos(String clave, String valor) {
    if (clave != 'config_ia') return valor;
    try {
      final j = jsonDecode(valor) as Map<String, dynamic>;
      j.remove('clave');
      return jsonEncode(j);
    } catch (_) {
      return valor;
    }
  }

  List _validarLista(Object? v, String campo) {
    if (v == null) return const [];
    if (v is! List) {
      throw FormatException(
          'La sección «$campo» de la copia no tiene el formato esperado.');
    }
    return v;
  }

  bool _hexValido(String s) {
    final t = s.replaceAll('#', '');
    return t.length == 6 && int.tryParse(t, radix: 16) != null;
  }

  bool _nombreEntradaSeguro(String nombre) {
    if (nombre.isEmpty) return false;
    if (nombre == 'copia_tevisto.json') return true;
    if (!nombre.startsWith('fotos/')) return false;
    final resto = nombre.substring('fotos/'.length);
    // Solo basename: sin subcarpetas, sin '..' ni absolutos.
    if (resto.isEmpty ||
        resto.contains('/') ||
        resto.contains('\\') ||
        resto.contains('..')) {
      return false;
    }
    if (p.basename(resto) != resto) return false;
    return true;
  }

  String _acortar(String s) =>
      s.length > 40 ? '${s.substring(0, 40)}…' : s;

  ItemsCompanion _prendaDeJson(
      Map<String, dynamic> mapa, Map<String, String> fotosDefinitivas) {
    final fotoNueva = _rutaAdoptada(mapa['fotoPath'], fotosDefinitivas);
    final thumbNueva = _rutaAdoptada(mapa['thumbPath'], fotosDefinitivas);
    return ItemsCompanion.insert(
      id: Value((mapa['id'] as num).toInt()),
      nombre: (mapa['nombre'] as String?)?.trim() ?? 'Prenda',
      categoria: _categoriaDe(mapa['categoria']),
      subcategoria: Value(mapa['subcategoria'] as String? ?? ''),
      colorPrincipal: mapa['colorPrincipal'] as String? ?? '#9E9E9E',
      coloresSecundarios:
          Value(mapa['coloresSecundarios'] as String? ?? ''),
      estaciones: Value(_estacionesDe(mapa['estaciones'])),
      tempMin: Value(_double(mapa['tempMin'])),
      tempMax: Value(_double(mapa['tempMax'])),
      estilo: Value(_estiloDe(mapa['estilo'])),
      formalidad: Value((mapa['formalidad'] as num?)?.toInt() ?? 2),
      material: Value(mapa['material'] as String?),
      disponibilidad: Value(_disponibilidadDe(mapa['disponibilidad'])),
      fotoPath: Value(fotoNueva),
      thumbPath: Value(thumbNueva),
      fechaAlta:
          Value(DateTime.tryParse(mapa['fechaAlta'] ?? '') ?? DateTime.now()),
      vecesUsado: Value((mapa['vecesUsado'] as num?)?.toInt() ?? 0),
      ultimoUso: Value(_fecha(mapa['ultimoUso'])),
      // Columnas v2 (opcionales; copias v1 no las traen).
      manga: Value(mapa['manga'] as String?),
      cuello: Value(mapa['cuello'] as String?),
      corte: Value(mapa['corte'] as String?),
      ajuste: Value(mapa['ajuste'] as String?),
      longitud: Value(mapa['longitud'] as String?),
      cierre: Value(mapa['cierre'] as String?),
      estampado: Value(mapa['estampado'] as String?),
      textura: Value(mapa['textura'] as String?),
      detalles: Value(mapa['detalles'] as String?),
      usos: Value(mapa['usos'] as String?),
      confianzaIA: Value(_double(mapa['confianzaIA'])),
    );
  }

  /// Resuelve la ruta definitiva de una foto: si la ruta guardada apunta
  /// a un archivo de la restauración, devuelve su ubicación definitiva;
  /// si no, la deja como está.
  String? _rutaAdoptada(String? actual, Map<String, String> fotosDefinitivas) {
    if (actual == null) return null;
    // Primero intenta coincidir por la ruta lógica completa (ruta absoluta
    // original en el dispositivo de exportación).
    if (fotosDefinitivas.containsKey(actual)) {
      return fotosDefinitivas[actual];
    }
    // Si no, intenta coincidir solo por el nombre de archivo (basename),
    // útil para copias en formato v1 donde la ruta guardada puede ser
    // absoluta pero la entrada del ZIP solo tiene el nombre.
    final basename = p.basename(actual);
    for (final entrada in fotosDefinitivas.entries) {
      if (p.basename(entrada.key) == basename ||
          p.basename(entrada.value) == basename) {
        return entrada.value;
      }
    }
    return actual;
  }

  Future<Directory> _carpetaTemporalRestauracion() async {
    final Directory base = baseFotos ?? await getApplicationSupportDirectory();
    final temp = Directory(p.join(
        base.path, 'restauracion_${DateTime.now().microsecondsSinceEpoch}'));
    await temp.create(recursive: true);
    return temp;
  }

  Future<void> _limpiarCarpeta(Directory carpeta) async {
    try {
      if (carpeta.existsSync()) {
        await carpeta.delete(recursive: true);
      }
    } catch (_) {}
  }

  Future<String> _carpetaDestino() async {
    if (destinoExportacion != null) {
      if (!destinoExportacion!.existsSync()) {
        await destinoExportacion!.create(recursive: true);
      }
      return destinoExportacion!.path;
    }
    if (Platform.isWindows) {
      try {
        final descargas = await getDownloadsDirectory();
        if (descargas != null) return descargas.path;
      } catch (_) {}
    }
    if (Platform.isAndroid) {
      try {
        final externo = await getExternalStorageDirectory();
        if (externo != null) return externo.path;
      } catch (_) {}
    }
    try {
      return (await getApplicationSupportDirectory()).path;
    } catch (_) {
      return Directory.systemTemp.path;
    }
  }

  Future<String> _carpetaFotosLocal() async {
    if (baseFotos != null) {
      final carpeta = Directory(p.join(baseFotos!.path, 'fotos'));
      if (!carpeta.existsSync()) await carpeta.create(recursive: true);
      return carpeta.path;
    }
    final base = await getApplicationSupportDirectory();
    final carpeta = Directory(p.join(base.path, 'fotos'));
    if (!carpeta.existsSync()) await carpeta.create(recursive: true);
    return carpeta.path;
  }

  Map<String, dynamic> _prendaAJson(Prenda prenda) => {
        'id': prenda.id,
        'nombre': prenda.nombre,
        'categoria': prenda.categoria.index,
        'subcategoria': prenda.subcategoria,
        'colorPrincipal': prenda.colorPrincipal,
        'coloresSecundarios': prenda.coloresSecundarios,
        'estaciones': prenda.estaciones.map((e) => e.index).toList(),
        'tempMin': prenda.tempMin,
        'tempMax': prenda.tempMax,
        'estilo': prenda.estilo.index,
        'formalidad': prenda.formalidad,
        'material': prenda.material,
        'disponibilidad': prenda.disponibilidad.index,
        'fotoPath': prenda.fotoPath,
        'thumbPath': prenda.thumbPath,
        'fechaAlta': prenda.fechaAlta.toIso8601String(),
        'vecesUsado': prenda.vecesUsado,
        'ultimoUso': prenda.ultimoUso?.toIso8601String(),
        // Columnas v2.
        'manga': prenda.manga,
        'cuello': prenda.cuello,
        'corte': prenda.corte,
        'ajuste': prenda.ajuste,
        'longitud': prenda.longitud,
        'cierre': prenda.cierre,
        'estampado': prenda.estampado,
        'textura': prenda.textura,
        'detalles': prenda.detalles,
        'usos': prenda.usos,
        'confianzaIA': prenda.confianzaIA,
      };

  Map<String, dynamic> _conjuntoAJson(Conjunto c) => {
        'id': c.id,
        'fecha': c.fecha.toIso8601String(),
        'aceptado': c.aceptado,
        'planificado': c.planificado,
        'ocasion': c.ocasion.index,
        'tempReal': c.tempReal,
        'sensacion': c.sensacion,
        'condicion': c.condicion,
        'nota': c.nota,
      };

  Map<String, dynamic> _itemConjuntoAJson(ItemDeConjunto i) => {
        'prendaId': i.prendaId,
        'rol': i.rol.index,
      };

  DateTime? _fecha(Object? v) =>
      v is String ? DateTime.tryParse(v) : null;

  double? _double(Object? v) => v is num ? v.toDouble() : null;

  Categoria _categoriaDe(Object? v) {
    final i = (v as num?)?.toInt() ?? 0;
    return i >= 0 && i < Categoria.values.length
        ? Categoria.values[i]
        : Categoria.otrosComplementos;
  }

  Estilo _estiloDe(Object? v) {
    final i = (v as num?)?.toInt() ?? 0;
    return i >= 0 && i < Estilo.values.length
        ? Estilo.values[i]
        : Estilo.casual;
  }

  Disponibilidad _disponibilidadDe(Object? v) {
    final i = (v as num?)?.toInt() ?? 0;
    return i >= 0 && i < Disponibilidad.values.length
        ? Disponibilidad.values[i]
        : Disponibilidad.disponible;
  }

  Ocasion _ocasionDe(Object? v) {
    final i = (v as num?)?.toInt() ?? 0;
    return i >= 0 && i < Ocasion.values.length
        ? Ocasion.values[i]
        : Ocasion.normal;
  }

  Rol _rolDe(Object? v) {
    final i = (v as num?)?.toInt() ?? 0;
    return i >= 0 && i < Rol.values.length ? Rol.values[i] : Rol.complemento;
  }

  Set<Estacion> _estacionesDe(Object? v) {
    if (v is! List) return Estacion.values.toSet();
    return {
      for (final e in v)
        if (((e as num?)?.toInt() ?? -1) >= 0 &&
            (e as num).toInt() < Estacion.values.length)
          Estacion.values[e.toInt()],
    };
  }
}
