import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../../domain/models/enums.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Base de datos local SQLite (Drift) del armario.
///
/// Funciona igual en Android y en Windows; no requiere conexión.
///
/// Historial de versiones del esquema:
/// - v1: esquema inicial (items, outfits, outfit_items, ajustes, meteo_cache).
/// - v2: columnas nuevas opcionales en `items` para los atributos del
///   reconocimiento IA (manga, cuello, corte, ajuste, longitud, cierre,
///   estampado, textura, detalles, usos, confianza_ia). Migración puramente
///   aditiva: no se modifica ni borra ninguna fila existente.
/// - v3: preferencias de usuario — columnas `favorita` y `en_descarte` en
///   `items` y tabla nueva `valoraciones` para el aprendizaje del motor.
///   Aditiva, sin tocar datos existentes.
/// - v4: tabla `avatares` con las medidas corporales del usuario y su
///   consentimiento. Aditiva: no toca ninguna tabla existente. Las fotos
///   del escaneo no se guardan en la base de datos ni en las copias.
/// - v5: avatar basado en el CUERPO REAL del usuario: tabla nueva
///   `avatar_fotos` con sus fotografías por ángulo y la pose normalizada.
///   Aditiva: no se modifica ni borra ninguna fila existente; si el
///   usuario no sube fotos, el avatar sigue funcionando con medidas.
/// - v6: metadatos de sastrería/capas y propietario en prendas, conjuntos y
///   valoraciones; tablas nuevas `usuarios`, `perfiles`, `sesiones` y
///   `sincronizaciones` para cuentas locales, perfiles y trazabilidad de
///   transferencias. Todo aditivo: las filas existentes conservan sus datos
///   y se tratan como del propietario local heredado (id 1).
@DriftDatabase(tables: [
  Items,
  Outfits,
  OutfitItems,
  Ajustes,
  MeteoCache,
  Valoraciones,
  Avatares,
  AvatarFotos,
  Usuarios,
  Perfiles,
  Sesiones,
  Sincronizaciones,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_abrir());

  /// Constructor para pruebas: recibe un ejecutor en memoria.
  AppDatabase.paraPruebas(super.ejecutor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, desde, hasta) async {
          // Añade una columna solo si todavía no existe. Así la migración es
          // idempotente incluso si una base quedó a medias o ya tenía una
          // columna de una ejecución previa, sin tocar ningún dato.
          Future<void> anadirColumna(TableInfo tabla, GeneratedColumn col) async {
            final filas = await m.database
                .customSelect('PRAGMA table_info("${tabla.actualTableName}")')
                .get();
            final existe =
                filas.any((f) => f.read<String>('name') == col.name);
            if (!existe) await m.addColumn(tabla, col);
          }

          Future<void> crearTablaSiFalta(TableInfo tabla) async {
            final existe = await m.database.customSelect(
              "SELECT name FROM sqlite_master WHERE type = 'table' "
              "AND name = '${tabla.actualTableName}'",
            ).get();
            if (existe.isEmpty) await m.createTable(tabla);
          }

          // v1 → v2: solo columnas nuevas opcionales en items. Con eso la
          // migración nunca toca datos: prendas, fotos, historial y ajustes
          // se conservan tal cual.
          if (desde < 2) {
            await anadirColumna(items, items.manga);
            await anadirColumna(items, items.cuello);
            await anadirColumna(items, items.corte);
            await anadirColumna(items, items.ajuste);
            await anadirColumna(items, items.longitud);
            await anadirColumna(items, items.cierre);
            await anadirColumna(items, items.estampado);
            await anadirColumna(items, items.textura);
            await anadirColumna(items, items.detalles);
            await anadirColumna(items, items.usos);
            await anadirColumna(items, items.confianzaIA);
          }
          // v2 → v3: preferencias y valoraciones del motor.
          if (desde < 3) {
            await anadirColumna(items, items.favorita);
            await anadirColumna(items, items.enDescarte);
            await crearTablaSiFalta(valoraciones);
          }
          // v3 → v4: avatar corporal (tabla nueva, aditiva).
          if (desde < 4) {
            await crearTablaSiFalta(avatares);
          }
          // v4 → v5: fotos del cuerpo del usuario (tabla nueva, aditiva).
          if (desde < 5) {
            await crearTablaSiFalta(avatarFotos);
          }
          // v5 → v6: metadatos de capas/sastrería, propietario y cuentas.
          if (desde < 6) {
            await anadirColumna(items, items.propietarioId);
            await anadirColumna(items, items.nivelCapa);
            await anadirColumna(items, items.rolEstructural);
            await anadirColumna(items, items.estructura);
            await anadirColumna(items, items.aislamiento);
            await anadirColumna(items, items.solapa);
            await anadirColumna(items, items.modoUso);
            await anadirColumna(items, items.compatibilidadCapas);
            await anadirColumna(items, items.origenAtributos);
            await anadirColumna(items, items.confianzaAtributos);
            await anadirColumna(outfits, outfits.propietarioId);
            await anadirColumna(valoraciones, valoraciones.propietarioId);
            await crearTablaSiFalta(usuarios);
            await crearTablaSiFalta(perfiles);
            await crearTablaSiFalta(sesiones);
            await crearTablaSiFalta(sincronizaciones);
          }
        },
        beforeOpen: (detalles) async {
          // Limpieza de referencias huérfanas históricas: outfit_items que
          // apuntan a prendas ya borradas cuando la app no las limpiaba.
          if (detalles.hadUpgrade) {
            await customStatement(
              'DELETE FROM outfit_items '
              'WHERE prenda_id NOT IN (SELECT id FROM items)',
            );
            await customStatement(
              'DELETE FROM outfit_items '
              'WHERE conjunto_id NOT IN (SELECT id FROM outfits)',
            );
          }
        },
      );

  static LazyDatabase _abrir() {
    return LazyDatabase(() async {
      final dir = await getApplicationSupportDirectory();
      final archivo = File(p.join(dir.path, 'tevisto.db'));
      return NativeDatabase.createInBackground(archivo);
    });
  }
}
