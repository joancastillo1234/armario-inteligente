import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/services/backup_service.dart';
import 'package:tevisto/domain/models/enums.dart';

void main() {
  late AppDatabase db;
  late CopiaSeguridadService servicio;
  late Directory temporal;

  setUp(() async {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
    temporal = await Directory.systemTemp.createTemp('tevisto_backup');
    servicio = CopiaSeguridadService(
      db,
      destinoExportacion: temporal,
      baseFotos: temporal,
    );
  });

  tearDown(() async {
    await db.close();
    if (temporal.existsSync()) await temporal.delete(recursive: true);
  });

  test('Exporta y restaura una copia completa con prendas y outfits',
      () async {
    // 1. Datos originales: dos prendas y un outfit aceptado.
    final camiseta = await db.into(db.items).insert(
          ItemsCompanion.insert(
            nombre: 'Camiseta azul',
            categoria: Categoria.camisetas,
            colorPrincipal: '#1565C0',
            fotoPath: const Value(null),
            thumbPath: const Value(null),
          ),
        );
    final pantalon = await db.into(db.items).insert(
          ItemsCompanion.insert(
            nombre: 'Pantalón beige',
            categoria: Categoria.pantalones,
            colorPrincipal: '#E6D5B8',
            fotoPath: const Value(null),
            thumbPath: const Value(null),
          ),
        );
    final conjuntoId = await db.into(db.outfits).insert(
          OutfitsCompanion.insert(
            fecha: DateTime(2026, 11, 29, 10),
            aceptado: const Value(true),
            ocasion: const Value(Ocasion.normal),
            tempReal: const Value(14.5),
            condicion: const Value('Parcialmente nublado'),
          ),
        );
    await db.into(db.outfitItems).insert(OutfitItemsCompanion.insert(
          conjuntoId: conjuntoId,
          prendaId: camiseta,
          rol: Rol.parteSuperior,
        ));
    await db.into(db.outfitItems).insert(OutfitItemsCompanion.insert(
          conjuntoId: conjuntoId,
          prendaId: pantalon,
          rol: Rol.parteInferior,
        ));
    await db.into(db.ajustes).insertOnConflictUpdate(
          AjustesCompanion.insert(clave: 'dias_sin_repetir', valor: '45'),
        );

    // 2. Exportar.
    final rutaZip = await servicio.exportar();
    expect(File(rutaZip).existsSync(), isTrue);
    expect(rutaZip.startsWith(temporal.path), isTrue);

    // 3. Vaciar la base de datos (simula otro dispositivo).
    await db.customStatement('DELETE FROM outfit_items');
    await db.customStatement('DELETE FROM outfits');
    await db.customStatement('DELETE FROM items');
    await db.customStatement('DELETE FROM ajustes');
    expect(await db.select(db.items).get(), isEmpty);

    // 4. Restaurar.
    final resultado = await servicio.restaurar(rutaZip);
    expect(resultado.prendas, 2);
    expect(resultado.conjuntos, 1);

    final prendas = await db.select(db.items).get();
    expect(prendas.length, 2);
    expect(prendas.map((p) => p.nombre), contains('Camiseta azul'));
    expect(prendas.first.categoria, isA<Categoria>());

    final conjuntos = await db.select(db.outfits).get();
    expect(conjuntos.length, 1);
    expect(conjuntos.first.tempReal, 14.5);
    expect(conjuntos.first.condicion, 'Parcialmente nublado');

    final items = await db.select(db.outfitItems).get();
    expect(items.length, 2);

    final ajustes = await db.select(db.ajustes).get();
    expect(ajustes.any((a) => a.clave == 'dias_sin_repetir'), isTrue);
  });

  test('Rechaza un ZIP que no es una copia de TEVISTO', () async {
    final falso = File('${temporal.path}${Platform.pathSeparator}falso.zip');
    await falso.writeAsBytes([1, 2, 3, 4]);

    expect(
      () => servicio.restaurar(falso.path),
      throwsA(isA<FormatException>()),
    );
  });

  test('La copia NUNCA incluye la clave API de la configuración de IA',
      () async {
    await db.into(db.ajustes).insertOnConflictUpdate(
          AjustesCompanion.insert(
            clave: 'config_ia',
            valor:
                '{"activado":true,"endpoint":"https://api.ejemplo.test",'
                '"modelo":"m","clave":"SECRETA-1234"}',
          ),
        );
    // Clave con otro nombre también protegida.
    await db.into(db.ajustes).insertOnConflictUpdate(
          AjustesCompanion.insert(clave: 'clave_api_x', valor: 'abc'),
        );

    final rutaZip = await servicio.exportar();

    // Leer el JSON real de dentro del ZIP (comprimido).
    final archive =
        ZipDecoder().decodeBytes(await File(rutaZip).readAsBytes());
    final json = utf8.decode(
        archive.files.firstWhere((f) => f.name == 'copia_tevisto.json')
            .content as List<int>);
    final datos = jsonDecode(json) as Map<String, dynamic>;

    final ajustesJson = jsonEncode(datos['ajustes']);
    expect(ajustesJson.contains('SECRETA-1234'), isFalse);
    expect(ajustesJson.contains('clave_api_x'), isFalse);
    expect(ajustesJson.contains('https://api.ejemplo.test'), isTrue);
  });

  test('Restaurar una copia antigua con clave NO la importa', () async {
    // Construir a mano un ZIP con formato v1 que aún guarda la clave.
    final datos = <String, dynamic>{
      'app': 'tevisto',
      'version': 1,
      'prendas': [
        {
          'id': 1,
          'nombre': 'Antigua',
          'categoria': 0,
          'colorPrincipal': '#123456',
        }
      ],
      'conjuntos': [],
      'ajustes': [
        {
          'clave': 'config_ia',
          'valor': '{"activado":true,"endpoint":"https://x.test",'
              '"modelo":"m","clave":"CLAVE-VIEJA"}',
        }
      ],
    };
    final zip = ZipEncoder().encodeBytes(
      Archive()..addFile(ArchiveFile.string(
          'copia_tevisto.json', jsonEncode(datos))),
    );
    final ruta = '${temporal.path}${Platform.pathSeparator}vieja.zip';
    await File(ruta).writeAsBytes(zip);

    final resultado = await servicio.restaurar(ruta);
    expect(resultado.prendas, 1);

    final config = await (db.select(db.ajustes)
          ..where((t) => t.clave.equals('config_ia')))
        .getSingle();
    expect(config.valor.contains('CLAVE-VIEJA'), isFalse);
    expect(config.valor.contains('https://x.test'), isTrue);
  });

  test('Rechaza versiones de formato futuras', () async {
    final datos = <String, dynamic>{
      'app': 'tevisto',
      'version': 99,
      'prendas': [],
      'conjuntos': [],
      'ajustes': [],
    };
    final zip = ZipEncoder().encodeBytes(
      Archive()..addFile(ArchiveFile.string(
          'copia_tevisto.json', jsonEncode(datos))),
    );
    final ruta = '${temporal.path}${Platform.pathSeparator}futuro.zip';
    await File(ruta).writeAsBytes(zip);

    expect(
      () => servicio.restaurar(ruta),
      throwsA(isA<FormatException>()),
    );
  });

  test('Rechaza entradas con ruta manipulada (path traversal)', () async {
    final datos = <String, dynamic>{
      'app': 'tevisto',
      'version': 1,
      'prendas': [],
      'conjuntos': [],
      'ajustes': [],
    };
    final archivo = Archive()
      ..addFile(ArchiveFile.string(
          'copia_tevisto.json', jsonEncode(datos)))
      ..addFile(ArchiveFile.string('fotos/../../malo.txt', 'x'));
    final zip = ZipEncoder().encodeBytes(archivo);
    final ruta = '${temporal.path}${Platform.pathSeparator}malo.zip';
    await File(ruta).writeAsBytes(zip);

    expect(
      () => servicio.restaurar(ruta),
      throwsA(isA<FormatException>()),
    );
  });

  test('Rechaza prendas duplicadas en la copia', () async {
    final prenda = {
      'id': 1,
      'nombre': 'Repetida',
      'categoria': 0,
      'colorPrincipal': '#123456',
    };
    final datos = <String, dynamic>{
      'app': 'tevisto',
      'version': 1,
      'prendas': [prenda, prenda],
      'conjuntos': [],
      'ajustes': [],
    };
    final zip = ZipEncoder().encodeBytes(
      Archive()..addFile(ArchiveFile.string(
          'copia_tevisto.json', jsonEncode(datos))),
    );
    final ruta = '${temporal.path}${Platform.pathSeparator}dup.zip';
    await File(ruta).writeAsBytes(zip);

    expect(
      () => servicio.restaurar(ruta),
      throwsA(isA<FormatException>()),
    );
  });

  test('Rechaza conjuntos que referencian prendas inexistentes', () async {
    final datos = <String, dynamic>{
      'app': 'tevisto',
      'version': 1,
      'prendas': [
        {'id': 1, 'nombre': 'A', 'categoria': 0, 'colorPrincipal': '#123456'},
      ],
      'conjuntos': [
        {
          'outfit': {'id': 1, 'fecha': '2026-12-01T10:00:00.000'},
          'items': [
            {'prendaId': 777, 'rol': 0},
          ],
        }
      ],
      'ajustes': [],
    };
    final zip = ZipEncoder().encodeBytes(
      Archive()..addFile(ArchiveFile.string(
          'copia_tevisto.json', jsonEncode(datos))),
    );
    final ruta = '${temporal.path}${Platform.pathSeparator}ref.zip';
    await File(ruta).writeAsBytes(zip);

    expect(
      () => servicio.restaurar(ruta),
      throwsA(isA<FormatException>()),
    );
  });

  test('Restauración con fotos: adopta las imágenes y limpia temporales',
      () async {
    // Crear una foto real para la prenda.
    final bytes = Uint8List.fromList(List.filled(64, 7));
    final rutaFoto = '${temporal.path}${Platform.pathSeparator}fotos'
        '${Platform.pathSeparator}a.jpg';
    Directory('${temporal.path}${Platform.pathSeparator}fotos')
        .createSync();
    await File(rutaFoto).writeAsBytes(bytes);

    await db.into(db.items).insert(
          ItemsCompanion.insert(
            nombre: 'Con foto',
            categoria: Categoria.camisetas,
            colorPrincipal: '#123456',
            fotoPath: Value(rutaFoto),
            thumbPath: const Value(null),
          ),
        );

    final rutaZip = await servicio.exportar();
    await db.customStatement('DELETE FROM items');

    final resultado = await servicio.restaurar(rutaZip);
    expect(resultado.prendas, 1);

    final p = await db.select(db.items).getSingle();
    expect(p.fotoPath, isNotNull);
    expect(File(p.fotoPath!).existsSync(), isTrue);

    // No quedan carpetas temporales de restauración.
    final restos = temporal
        .listSync()
        .whereType<Directory>()
        .where((d) => d.path.contains('restauracion_'))
        .toList();
    expect(restos, isEmpty);
  });

  group('Copia automática mensual', () {
    test('No crea nada si la opción está desactivada', () async {
      final ruta = await servicio.backupMensualAutomaticoSiToca(
        ahora: DateTime(2026, 12, 16, 9),
      );
      expect(ruta, isNull);
    });

    test('Crea una sola copia por mes y la registra en ajustes', () async {
      await db.into(db.ajustes).insertOnConflictUpdate(
            AjustesCompanion.insert(
              clave: CopiaSeguridadService.claveBackupMensualActivado,
              valor: 'true',
            ),
          );
      final diciembre = await servicio.backupMensualAutomaticoSiToca(
        ahora: DateTime(2026, 12, 16, 9),
      );
      expect(diciembre, isNotNull);
      expect(File(diciembre!).existsSync(), isTrue);
      expect(File(diciembre).path, endsWith('.zip'));

      // El mismo mes no vuelve a crear otra.
      final repetida = await servicio.backupMensualAutomaticoSiToca(
        ahora: DateTime(2026, 12, 28, 20),
      );
      expect(repetida, isNull);

      final fila = await (db.select(db.ajustes)
            ..where((t) =>
                t.clave.equals(CopiaSeguridadService.claveUltimoBackupMensual)))
          .getSingle();
      expect(fila.valor, '2026-12');

      // El mes siguiente sí crea una nueva copia.
      final enero = await servicio.backupMensualAutomaticoSiToca(
        ahora: DateTime(2027, 1, 1, 0, 5),
      );
      expect(enero, isNotNull);
      expect(enero, isNot(diciembre));
      expect(File(enero!).existsSync(), isTrue);
    });

    test('El ZIP mensual se puede restaurar en otro dispositivo', () async {
      await db.into(db.items).insert(
            ItemsCompanion.insert(
              nombre: 'Abrigo camel',
              categoria: Categoria.abrigos,
              colorPrincipal: '#C09A62',
            ),
          );
      await db.into(db.ajustes).insertOnConflictUpdate(
            AjustesCompanion.insert(
              clave: CopiaSeguridadService.claveBackupMensualActivado,
              valor: 'true',
            ),
          );
      final ruta = await servicio.backupMensualAutomaticoSiToca(
        ahora: DateTime(2026, 12, 1, 8),
      );
      expect(ruta, isNotNull);

      // Simula otro dispositivo: base de datos nueva y vacía.
      final otro = AppDatabase.paraPruebas(NativeDatabase.memory());
      addTearDown(otro.close);
      final servicioOtro = CopiaSeguridadService(
        otro,
        destinoExportacion: temporal,
        baseFotos: temporal,
      );
      final resultado = await servicioOtro.restaurar(ruta!);
      expect(resultado.prendas, 1);
      final prendas = await otro.select(otro.items).get();
      expect(prendas.single.nombre, 'Abrigo camel');
    });
  });
}
