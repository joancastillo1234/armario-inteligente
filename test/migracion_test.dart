import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/domain/models/enums.dart';

/// El esquema EXACTO de la versión 1 de la aplicación (el que tienen las
/// bases de datos reales de las instalaciones existentes). Cualquier
/// cambio en la migración debe conservar estos datos.
const _sqlV1 = '''
CREATE TABLE IF NOT EXISTS "outfits" (
  "id" INTEGER PRIMARY KEY AUTOINCREMENT,
  "fecha" INTEGER NOT NULL,
  "aceptado" INTEGER NOT NULL DEFAULT 0,
  "planificado" INTEGER NOT NULL DEFAULT 0,
  "ocasion" INTEGER NOT NULL DEFAULT 0,
  "temp_real" REAL NULL,
  "sensacion" REAL NULL,
  "condicion" TEXT NOT NULL DEFAULT '',
  "nota" TEXT NOT NULL DEFAULT ''
);
CREATE TABLE IF NOT EXISTS "items" (
  "id" INTEGER PRIMARY KEY AUTOINCREMENT,
  "nombre" TEXT NOT NULL,
  "categoria" INTEGER NOT NULL,
  "subcategoria" TEXT NOT NULL DEFAULT '',
  "color_principal" TEXT NOT NULL,
  "colores_secundarios" TEXT NOT NULL DEFAULT '',
  "estaciones" INTEGER NOT NULL DEFAULT 15,
  "temp_min" REAL NULL,
  "temp_max" REAL NULL,
  "estilo" INTEGER NOT NULL DEFAULT 0,
  "formalidad" INTEGER NOT NULL DEFAULT 2,
  "material" TEXT NULL,
  "disponibilidad" INTEGER NOT NULL DEFAULT 0,
  "foto_path" TEXT NULL,
  "thumb_path" TEXT NULL,
  "fecha_alta" INTEGER NOT NULL DEFAULT (strftime('%s','now')),
  "veces_usado" INTEGER NOT NULL DEFAULT 0,
  "ultimo_uso" INTEGER NULL
);
CREATE TABLE IF NOT EXISTS "outfit_items" (
  "id" INTEGER PRIMARY KEY AUTOINCREMENT,
  "conjunto_id" INTEGER NOT NULL REFERENCES outfits (id),
  "prenda_id" INTEGER NOT NULL REFERENCES items (id),
  "rol" INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS "ajustes" (
  "clave" TEXT NOT NULL PRIMARY KEY,
  "valor" TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS "meteo_cache" (
  "clave" TEXT NOT NULL PRIMARY KEY,
  "datos" TEXT NOT NULL,
  "actualizado" INTEGER NOT NULL,
  "latitud" REAL NOT NULL,
  "longitud" REAL NOT NULL,
  "lugar" TEXT NOT NULL
);
''';

void main() {
  late Directory temporal;

  setUp(() async {
    temporal = await Directory.systemTemp.createTemp('tevisto_mig');
  });

  tearDown(() async {
    if (temporal.existsSync()) await temporal.delete(recursive: true);
  });

  /// Abre una base de datos con esquema v1, inserta datos de ejemplo y
  /// la cierra. Devuelve la ruta del archivo.
  Future<String> crearBaseV1ConDatos() async {
    final ruta = '${temporal.path}${Platform.pathSeparator}tevisto.db';
    final antigua = AppDatabase.paraPruebas(
      NativeDatabase(File(ruta)),
    );
    // Forzar el esquema v1: no dejamos que Drift cree la v2.
    await antigua.customStatement('DROP TABLE IF EXISTS items');
    for (final sentencia in _sqlV1.split(';')) {
      final s = sentencia.trim();
      if (s.isNotEmpty) await antigua.customStatement(s);
    }

    // Datos de ejemplo tal como dejaría la app antigua.
    // estaciones=9 es la máscara binaria 1001 → primavera + invierno.
    // estilo=1 es Estilo.formal; formalidad=4 es «Formal» en la escala 1-5.
    await antigua.customStatement(
      "INSERT INTO items (nombre, categoria, color_principal, colores_secundarios,"
      " estaciones, temp_min, temp_max, estilo, formalidad, material,"
      " disponibilidad, foto_path, thumb_path, veces_usado)"
      " VALUES ('Camisa azul', 1, '#1A2A5E', '#FAFAFA', 9, 12, 32, 1, 4,"
      " 'algodón', 0, 'fotos/camisa.jpg', 'fotos/camisa thumb.jpg', 3)",
    );
    await antigua.customStatement(
      "INSERT INTO items (nombre, categoria, color_principal, veces_usado)"
      " VALUES ('Pantalón gris', 7, '#616161', 1)",
    );
    await antigua.customStatement(
      "INSERT INTO outfits (fecha, aceptado, planificado, ocasion, condicion)"
      " VALUES (1764000000000, 1, 0, 0, 'nublado')",
    );
    await antigua.customStatement(
      "INSERT INTO outfit_items (conjunto_id, prenda_id, rol) VALUES (1, 1, 0)",
    );
    await antigua.customStatement(
      "INSERT INTO outfit_items (conjunto_id, prenda_id, rol) VALUES (1, 2, 1)",
    );
    // Referencia huérfana típica de la app antigua: prenda ya borrada.
    await antigua.customStatement(
      "INSERT INTO outfit_items (conjunto_id, prenda_id, rol) VALUES (1, 99, 6)",
    );
    await antigua.customStatement(
      "INSERT INTO ajustes (clave, valor) VALUES"
      " ('dias_sin_repetir', '45'),"
      " ('config_ia', '{\"activado\":true,\"endpoint\":\"https://api.ejemplo.test\",\"modelo\":\"m\",\"clave\":\"SECRETA\"}')",
    );
    // La base de «la app antigua» lleva marcada la versión 1 del esquema.
    await antigua.customStatement('PRAGMA user_version = 1');
    await antigua.close();
    return ruta;
  }

  test('La migración v1 → v2 conserva prendas, historial y ajustes',
      () async {
    final ruta = await crearBaseV1ConDatos();

    // Abrir con la versión actual dispara la migración.
    final db = AppDatabase.paraPruebas(NativeDatabase(File(ruta)));
    try {
      // Prendas intactas.
      final prendas = await db.select(db.items).get();
      expect(prendas.length, 2);
      final camisa = prendas.firstWhere((p) => p.nombre == 'Camisa azul');
      expect(camisa.categoria, Categoria.camisas);
      expect(camisa.colorPrincipal, '#1A2A5E');
      expect(camisa.estaciones, {Estacion.primavera, Estacion.invierno});
      expect(camisa.tempMin, 12);
      expect(camisa.tempMax, 32);
      expect(camisa.estilo, Estilo.formal);
      expect(camisa.formalidad, 4);
      expect(camisa.material, 'algodón');
      expect(camisa.vecesUsado, 3);

      // Las columnas nuevas existen y están vacías (no se inventan datos).
      expect(camisa.manga, isNull);
      expect(camisa.cuello, isNull);
      expect(camisa.confianzaIA, isNull);

      // Historial intacto (menos la referencia huérfana limpiada).
      final relaciones = await db.select(db.outfitItems).get();
      expect(relaciones.length, 2);
      expect(
        relaciones.map((r) => r.prendaId).toSet(),
        {1, 2},
      );
      final conjuntos = await db.select(db.outfits).get();
      expect(conjuntos.length, 1);
      expect(conjuntos.first.condicion, 'nublado');

      // Ajustes intactos.
      final ajustes = await db.select(db.ajustes).get();
      expect(ajustes.length, 2);
      final config = ajustes.firstWhere((a) => a.clave == 'config_ia');
      expect(config.valor, contains('https://api.ejemplo.test'));

      // v3: preferencias presentes con valores por defecto y tabla de
      // valoraciones creada vacía.
      expect(camisa.favorita, isFalse);
      expect(camisa.enDescarte, isFalse);
      expect(await db.select(db.valoraciones).get(), isEmpty);

      // Se puede escribir con el esquema nuevo.
      final id = await db.into(db.items).insert(ItemsCompanion.insert(
            nombre: 'Nueva prenda',
            categoria: Categoria.gorras,
            colorPrincipal: '#000000',
            manga: const Value('sin manga'),
          ));
      final nueva =
          await (db.select(db.items)..where((t) => t.id.equals(id)))
              .getSingle();
      expect(nueva.manga, 'sin manga');

      // v6 (aditiva): columnas de sastrería/capas vacías en datos antiguos,
      // propietario nulo (herencia local) y tablas de cuentas creadas.
      expect(camisa.propietarioId, isNull);
      expect(camisa.nivelCapa, isNull);
      expect(camisa.estructura, isNull);
      expect(camisa.origenAtributos, isNull);
      expect(camisa.confianzaAtributos, isNull);
      expect(nueva.propietarioId, isNull);
      expect(await db.select(db.usuarios).get(), isEmpty);
      expect(await db.select(db.perfiles).get(), isEmpty);
      expect(await db.select(db.sesiones).get(), isEmpty);
      expect(await db.select(db.sincronizaciones).get(), isEmpty);
      expect(
        (await db.select(db.items).get()).length,
        3,
        reason: 'La migración v6 no elimina ni duplica prendas',
      );
    } finally {
      await db.close();
    }
  });

  test('Abrir de nuevo la base migrada no vuelve a migrar (idempotente)',
      () async {
    final ruta = await crearBaseV1ConDatos();
    final primera = AppDatabase.paraPruebas(NativeDatabase(File(ruta)));
    await primera.select(primera.items).get();
    await primera.close();

    final segunda = AppDatabase.paraPruebas(NativeDatabase(File(ruta)));
    final prendas = await segunda.select(segunda.items).get();
    expect(prendas.length, 2);
    await segunda.close();
  });

  test('Una base creada de cero ya nace con el esquema v2', () async {
    final ruta = '${temporal.path}${Platform.pathSeparator}nueva.db';
    final db = AppDatabase.paraPruebas(NativeDatabase(File(ruta)));
    final id = await db.into(db.items).insert(ItemsCompanion.insert(
          nombre: 'Directo v2',
          categoria: Categoria.abrigos,
          colorPrincipal: '#111111',
          cuello: const Value('capucha'),
          confianzaIA: const Value(0.8),
        ));
    final p = await (db.select(db.items)..where((t) => t.id.equals(id)))
        .getSingle();
    expect(p.cuello, 'capucha');
    expect(p.confianzaIA, 0.8);
    await db.close();
  });
}
