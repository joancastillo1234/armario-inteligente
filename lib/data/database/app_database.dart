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
@DriftDatabase(tables: [
  Items,
  Outfits,
  OutfitItems,
  Ajustes,
  MeteoCache,
  Valoraciones,
  Avatares,
  AvatarFotos,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_abrir());

  /// Constructor para pruebas: recibe un ejecutor en memoria.
  AppDatabase.paraPruebas(super.ejecutor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, desde, hasta) async {
          // v1 → v2: solo columnas nuevas opcionales en items. Con eso la
          // migración nunca toca datos: prendas, fotos, historial y ajustes
          // se conservan tal cual.
          if (desde < 2) {
            await m.addColumn(items, items.manga);
            await m.addColumn(items, items.cuello);
            await m.addColumn(items, items.corte);
            await m.addColumn(items, items.ajuste);
            await m.addColumn(items, items.longitud);
            await m.addColumn(items, items.cierre);
            await m.addColumn(items, items.estampado);
            await m.addColumn(items, items.textura);
            await m.addColumn(items, items.detalles);
            await m.addColumn(items, items.usos);
            await m.addColumn(items, items.confianzaIA);
          }
          // v2 → v3: preferencias y valoraciones del motor.
          if (desde < 3) {
            await m.addColumn(items, items.favorita);
            await m.addColumn(items, items.enDescarte);
            await m.createTable(valoraciones);
          }
          // v3 → v4: avatar corporal (tabla nueva, aditiva).
          if (desde < 4) {
            await m.createTable(avatares);
          }
          // v4 → v5: fotos del cuerpo del usuario (tabla nueva, aditiva).
          if (desde < 5) {
            await m.createTable(avatarFotos);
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
