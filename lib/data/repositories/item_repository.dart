import 'package:drift/drift.dart';

import '../../domain/models/enums.dart';
import '../database/app_database.dart';

/// Acceso a datos de prendas: altas, bajas, cambios y consultas.
class ItemRepository {
  ItemRepository(this._db);

  final AppDatabase _db;

  /// Observa las prendas aplicando filtros opcionales.
  Stream<List<Prenda>> verPrendas({
    Categoria? categoria,
    Disponibilidad? disponibilidad,
    String? texto,
    Estacion? estacion,
  }) {
    final consulta = _db.select(_db.items);
    final condiciones = <Expression<bool>>[];

    if (categoria != null) {
      condiciones.add(_db.items.categoria.equalsValue(categoria));
    }
    if (disponibilidad != null) {
      condiciones.add(_db.items.disponibilidad.equalsValue(disponibilidad));
    }
    if (texto != null && texto.trim().isNotEmpty) {
      condiciones.add(_db.items.nombre.like('%${texto.trim()}%'));
    }
    if (estacion != null) {
      final bit = 1 << estacion.index;
      condiciones.add(
        _db.items.estaciones.bitwiseAnd(Constant(bit)).equals(bit),
      );
    }
    if (condiciones.isNotEmpty) {
      consulta.where((t) => Expression.and(condiciones));
    }
    consulta.orderBy([(t) => OrderingTerm.desc(t.fechaAlta)]);
    return consulta.watch();
  }

  /// Número total de prendas registradas.
  Future<int> contar() async {
    final total = countAll();
    final consulta = _db.selectOnly(_db.items)..addColumns([total]);
    final fila = await consulta.getSingle();
    return fila.read(total) ?? 0;
  }

  /// Observa en tiempo real cuántas prendas hay registradas.
  Stream<int> verConteo() {
    final total = countAll();
    final consulta = _db.selectOnly(_db.items)..addColumns([total]);
    return consulta.watchSingle().map((fila) => fila.read(total) ?? 0);
  }

  Future<Prenda?> prendaPorId(int id) {
    return (_db.select(_db.items)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
  }

  /// Todas las prendas disponibles ahora mismo (para el motor de outfits).
  /// Excluye las marcadas como «no encaja con mi estilo».
  Future<List<Prenda>> disponibles() {
    return (_db.select(_db.items)
          ..where((t) => t.disponibilidad
                  .equalsValue(Disponibilidad.disponible) &
              t.enDescarte.equals(false)))
        .get();
  }

  Future<Prenda> insertar(ItemsCompanion datos) async {
    final id = await _db.into(_db.items).insert(datos);
    return (await prendaPorId(id))!;
  }

  /// Inserta varias prendas dentro de UNA transacción: o se guardan todas
  /// o no se guarda ninguna. Evita guardados parciales silenciosos en la
  /// importación por lotes y las duplicaciones al reintentar.
  Future<List<Prenda>> insertarVarias(List<ItemsCompanion> lote) async {
    if (lote.isEmpty) return const [];
    return _db.transaction(() async {
      final resultado = <Prenda>[];
      for (final datos in lote) {
        final id = await _db.into(_db.items).insert(datos);
        final p = await (_db.select(_db.items)..where((t) => t.id.equals(id)))
            .getSingleOrNull();
        if (p == null) {
          throw Exception('No se pudo guardar una prenda del lote.');
        }
        resultado.add(p);
      }
      return resultado;
    });
  }

  Future<bool> actualizar(Prenda prenda) => _db.update(_db.items).replace(prenda);

  /// Elimina una prenda y sus referencias dentro de una transacción.
  ///
  /// Devuelve las rutas de foto y miniatura que la prenda tenía, para que
  /// la capa de UI borre los archivos SOLO después de que la base de datos
  /// haya confirmado: si la base falla, los archivos siguen ahí y no hay
  /// pérdida; si la base tiene éxito y un archivo no se puede borrar, se
  /// convierte en huérfano que la limpieza periódica retirará.
  Future<({String? foto, String? miniatura})?> eliminarConReferencias(int id) {
    return _db.transaction(() async {
      final prenda = await (_db.select(_db.items)
            ..where((t) => t.id.equals(id)))
          .getSingleOrNull();
      if (prenda == null) return null;
      await (_db.delete(_db.outfitItems)
            ..where((t) => t.prendaId.equals(id)))
          .go();
      await (_db.delete(_db.items)..where((t) => t.id.equals(id))).go();
      return (foto: prenda.fotoPath, miniatura: prenda.thumbPath);
    });
  }

  /// Todas las rutas de fotografías y miniaturas referenciadas por fichas
  /// existentes (para la limpieza de huérfanos).
  Future<Set<String>> rutasFotosReferidas() async {
    final filas = await _db.select(_db.items).get();
    return {
      for (final p in filas) ...[
        if (p.fotoPath != null) p.fotoPath!,
        if (p.thumbPath != null) p.thumbPath!,
      ]
    };
  }

  /// Cambia la disponibilidad (en uso, lavándose, no disponible…).
  Future<void> cambiarDisponibilidad(int id, Disponibilidad d) async {
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(disponibilidad: Value(d)),
    );
  }

  /// Marca o desmarca una prenda como favorita (el motor la bonifica).
  Future<void> cambiarFavorita(int id, bool favorita) async {
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(favorita: Value(favorita)),
    );
  }

  /// Marca o desmarca «no encaja con mi estilo» (el motor la excluye).
  Future<void> cambiarEnDescarte(int id, bool enDescarte) async {
    await (_db.update(_db.items)..where((t) => t.id.equals(id))).write(
      ItemsCompanion(enDescarte: Value(enDescarte)),
    );
  }

  /// Marca las prendas como usadas: incrementa el contador y fija la fecha.
  Future<void> registrarUso(List<int> ids, DateTime cuando) async {
    if (ids.isEmpty) return;
    final marcadores = List.filled(ids.length, '?').join(', ');
    await _db.customUpdate(
      'UPDATE items SET veces_usado = veces_usado + 1, ultimo_uso = ? '
      'WHERE id IN ($marcadores)',
      variables: [Variable(cuando), ...ids.map(Variable.new)],
    );
  }
}
