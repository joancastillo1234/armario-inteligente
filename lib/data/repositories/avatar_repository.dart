import 'package:drift/drift.dart';

import '../../domain/avatar/medidas.dart';
import '../database/app_database.dart';

/// Registro del avatar junto a la confianza de cada medida.
class AvatarConConfianza {
  const AvatarConConfianza({required this.avatar, required this.origenes});

  final Avatar avatar;

  /// Origen (y confianza) por campo: altura, pecho, cintura…
  final Map<String, OrigenMedida> origenes;

  /// Confianza media de todas las medidas presentes.
  double get confianzaMedia {
    final origenesPresentes = <OrigenMedida>[
      if (avatar.pechoCm != null) origenes['pecho'] ?? OrigenMedida.inferida,
      if (avatar.cinturaCm != null) origenes['cintura'] ?? OrigenMedida.inferida,
      if (avatar.caderaCm != null) origenes['cadera'] ?? OrigenMedida.inferida,
      if (avatar.hombrosCm != null) origenes['hombros'] ?? OrigenMedida.inferida,
      if (avatar.mangaCm != null) origenes['manga'] ?? OrigenMedida.inferida,
      if (avatar.piernaCm != null) origenes['pierna'] ?? OrigenMedida.inferida,
    ];
    if (origenesPresentes.isEmpty) return OrigenMedida.usuario.confianza;
    return origenesPresentes.fold<double>(0, (s, o) => s + o.confianza) /
        origenesPresentes.length;
  }
}

/// Acceso a datos del avatar corporal. El avatar es ÚNICO por usuario:
/// actualizarlo sustituye los valores, y borrarlo lo elimina del todo.
class AvatarRepository {
  AvatarRepository(this._db);

  final AppDatabase _db;

  /// Obtiene el avatar actual, o null si no se ha creado todavía.
  Future<AvatarConConfianza?> obtener() async {
    final filas = await _db.select(_db.avatares).get();
    if (filas.isEmpty) return null;
    return AvatarConConfianza(
      avatar: filas.first,
      origenes: _origenesDe(filas.first.origenes),
    );
  }

  /// Guarda (o sustituye) el avatar con sus orígenes por medida y su
  /// consentimiento explícito. Todo dentro de una transacción Drift para
  /// evitar sustituciones parciales. No guarda nada si el consentimiento es
  /// falso.
  Future<int> guardar(MedidasCorporales medidas,
      Map<String, OrigenMedida> origenes, bool consentimiento) async {
    if (!consentimiento) {
      throw ArgumentError(
          'No se puede guardar el avatar sin consentimiento explícito.');
    }
    return await _db.transaction(() async {
      await _db.avatares.deleteAll();
      return await _db.into(_db.avatares).insert(AvataresCompanion.insert(
            alturaCm: medidas.altura,
            pechoCm: Value(medidas.pecho),
            cinturaCm: Value(medidas.cintura),
            caderaCm: Value(medidas.cadera),
            hombrosCm: Value(medidas.hombros),
            mangaCm: Value(medidas.manga),
            piernaCm: Value(medidas.pierna),
            origenes: Value(origenes
                .map((campo, origen) => MapEntry('$campo:${origen.index}', null))
                .keys
                .join(',')),
            consentimiento: Value(consentimiento),
            actualizado: Value(DateTime.now()),
          ));
    });
  }

  /// Elimina el avatar y todas sus medidas. Sin vuelta atrás.
  Future<void> eliminar() async {
    await _db.avatares.deleteAll();
  }

  /// Convierte el avatar guardado en el modelo de dominio.
  MedidasCorporales aMedidas(Avatar a) => MedidasCorporales(
        altura: a.alturaCm,
        pecho: a.pechoCm,
        cintura: a.cinturaCm,
        cadera: a.caderaCm,
        hombros: a.hombrosCm,
        manga: a.mangaCm,
        pierna: a.piernaCm,
      );

  Map<String, OrigenMedida> _origenesDe(String csv) {
    final mapa = <String, OrigenMedida>{};
    for (final par in csv.split(',')) {
      final partes = par.split(':');
      if (partes.length != 2) continue;
      final i = int.tryParse(partes[1].trim());
      if (i == null || i < 0 || i >= OrigenMedida.values.length) continue;
      mapa[partes[0].trim()] = OrigenMedida.values[i];
    }
    return mapa;
  }
}
