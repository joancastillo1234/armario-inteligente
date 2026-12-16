import 'package:drift/drift.dart';

import '../../domain/avatar/medidas.dart';
import '../../domain/avatar/pose_foto.dart';
import '../database/app_database.dart';

/// Registro del avatar junto a la confianza de cada medida y sus fotos.
class AvatarConConfianza {
  const AvatarConConfianza({
    required this.avatar,
    required this.origenes,
    this.fotos = const [],
  });

  final Avatar avatar;

  /// Origen (y confianza) por campo: altura, pecho, cintura…
  final Map<String, OrigenMedida> origenes;

  /// Fotografías del cuerpo del usuario por ángulo (v5). Vacío si el
  /// avatar es solo de medidas.
  final List<AvatarFoto> fotos;

  /// Confianza media de todas las medidas presentes.
  double get confianzaMedia {
    final origenesPresentes = <OrigenMedida>[
      if (avatar.pechoCm != null) origenes['pecho'] ?? OrigenMedida.inferida,
      if (avatar.cinturaCm != null)
        origenes['cintura'] ?? OrigenMedida.inferida,
      if (avatar.caderaCm != null) origenes['cadera'] ?? OrigenMedida.inferida,
      if (avatar.hombrosCm != null)
        origenes['hombros'] ?? OrigenMedida.inferida,
      if (avatar.mangaCm != null) origenes['manga'] ?? OrigenMedida.inferida,
      if (avatar.piernaCm != null) origenes['pierna'] ?? OrigenMedida.inferida,
    ];
    if (origenesPresentes.isEmpty) return OrigenMedida.usuario.confianza;
    return origenesPresentes.fold<double>(0, (s, o) => s + o.confianza) /
        origenesPresentes.length;
  }

  /// Foto del ángulo pedido, o null si no se ha subido.
  AvatarFoto? fotoDe(String angulo) {
    for (final f in fotos) {
      if (f.angulo == angulo) return f;
    }
    return null;
  }

  /// La foto que se muestra por defecto: frontal, si no lateral, si no
  /// espalda, si no la primera disponible.
  AvatarFoto? get fotoPrincipal {
    for (final angulo in const ['frontal', 'lateral', 'espalda']) {
      final f = fotoDe(angulo);
      if (f != null) return f;
    }
    return fotos.isEmpty ? null : fotos.first;
  }

  /// Pose normalizada de una foto guardada (null si no se pudo estimar).
  PoseFoto? poseDe(AvatarFoto? foto) =>
      foto == null ? null : PoseFoto.decodificar(foto.poseJson);

  bool get tieneFotos => fotos.isNotEmpty;
}

/// Acceso a datos del avatar corporal. El avatar es ÚNICO por usuario:
/// actualizarlo sustituye los valores, y borrarlo lo elimina del todo.
///
/// Las fotografías (v5) viven en `avatar_fotos` y se conservan al editar
/// medidas: cambiar el pecho no debe obligar a volver a subir la foto.
class AvatarRepository {
  AvatarRepository(this._db);

  final AppDatabase _db;

  /// Obtiene el avatar actual, o null si no se ha creado todavía.
  Future<AvatarConConfianza?> obtener() async {
    final filas = await _db.select(_db.avatares).get();
    if (filas.isEmpty) return null;
    final fotos = await (_db.select(_db.avatarFotos)
          ..orderBy([(f) => OrderingTerm.asc(f.creado)]))
        .get();
    return AvatarConConfianza(
      avatar: filas.first,
      origenes: _origenesDe(filas.first.origenes),
      fotos: fotos,
    );
  }

  /// Guarda (o actualiza) el avatar con sus orígenes por medida y su
  /// consentimiento explícito. Todo dentro de una transacción Drift.
  ///
  /// Si ya existía un avatar se ACTUALIZA en lugar de borrarlo: así se
  /// conservan la fecha de creación y, sobre todo, las fotografías del
  /// cuerpo que el usuario subió.
  Future<int> guardar(MedidasCorporales medidas,
      Map<String, OrigenMedida> origenes, bool consentimiento) async {
    if (!consentimiento) {
      throw ArgumentError(
          'No se puede guardar el avatar sin consentimiento explícito.');
    }
    final valores = AvataresCompanion.insert(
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
    );

    return await _db.transaction(() async {
      final existentes = await _db.select(_db.avatares).get();
      if (existentes.isEmpty) {
        return await _db.into(_db.avatares).insert(valores);
      }
      final existente = existentes.first;
      await (_db.update(_db.avatares)
            ..where((a) => a.id.equals(existente.id)))
          .write(valores);
      return existente.id;
    });
  }

  /// Guarda una fotografía del cuerpo para un ángulo (sustituye la que
  /// hubiera). Devuelve la ruta de la foto sustituida para que la
  /// interfaz pueda borrar el archivo si quiere.
  Future<String?> guardarFoto(
    String angulo,
    String fotoPath, {
    String? poseJson,
  }) async {
    var sustituida = <String?>[];
    await _db.transaction(() async {
      final previas = await (_db.select(_db.avatarFotos)
            ..where((f) => f.angulo.equals(angulo)))
          .get();
      sustituida = previas.map((f) => f.fotoPath).toList();
      await (_db.delete(_db.avatarFotos)
            ..where((f) => f.angulo.equals(angulo)))
          .go();
      await _db.into(_db.avatarFotos).insert(AvatarFotosCompanion.insert(
            angulo: angulo,
            fotoPath: fotoPath,
            poseJson: Value(poseJson),
          ));
    });
    return sustituida.isEmpty ? null : sustituida.first;
  }

  /// Guarda (o actualiza) la pose normalizada de una foto ya almacenada.
  Future<void> actualizarPose(int fotoId, String? poseJson) async {
    await (_db.update(_db.avatarFotos)..where((f) => f.id.equals(fotoId)))
        .write(AvatarFotosCompanion(poseJson: Value(poseJson)));
  }

  /// Elimina una foto del avatar. Devuelve la ruta borrada.
  Future<String?> eliminarFoto(int fotoId) async {
    final previas = await (_db.select(_db.avatarFotos)
          ..where((f) => f.id.equals(fotoId)))
        .get();
    if (previas.isEmpty) return null;
    await (_db.delete(_db.avatarFotos)..where((f) => f.id.equals(fotoId)))
        .go();
    return previas.first.fotoPath;
  }

  /// Elimina el avatar, sus medidas y TODAS las fotos registradas.
  /// Devuelve las rutas de las fotos para borrar los archivos.
  Future<List<String>> eliminar() async {
    final fotos = await _db.select(_db.avatarFotos).get();
    await _db.transaction(() async {
      await _db.avatarFotos.deleteAll();
      await _db.avatares.deleteAll();
    });
    return fotos.map((f) => f.fotoPath).toList();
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
