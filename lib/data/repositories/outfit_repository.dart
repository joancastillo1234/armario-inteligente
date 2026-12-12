import 'package:drift/drift.dart';

import '../../domain/models/enums.dart';
import '../database/app_database.dart';

/// Un conjunto (outfit) junto con sus prendas agrupadas por rol.
class ConjuntoConPrendas {
  ConjuntoConPrendas({required this.conjunto, required this.porRol});

  final Conjunto conjunto;
  final Map<Rol, List<Prenda>> porRol;

  List<Prenda> get todas =>
      porRol.values.expand((lista) => lista).toList(growable: false);

  Set<int> get idsPrendas => todas.map((p) => p.id).toSet();
}

/// Acceso a datos de outfits: guardar, aceptar, planificar e historial.
class OutfitRepository {
  OutfitRepository(this._db);

  final AppDatabase _db;

  /// Guarda la valoración de un conjunto sugerido (aprendizaje local del
  /// motor).
  Future<void> guardarValoracion(
      Set<int> idsPrendas, ValoracionOutfit valoracion) async {
    await _db.into(_db.valoraciones).insert(ValoracionesCompanion.insert(
          fecha: DateTime.now(),
          idsPrendas: idsPrendas.join(','),
          valoracion: valoracion,
        ));
  }

  /// Conjuntos valorados con la valoración dada dentro de la ventana
  /// temporal, como conjuntos de ids (para el motor).
  Future<Set<Set<int>>> valoracionesDe(
      ValoracionOutfit valoracion, DateTime desde) async {
    final filas = await (_db.select(_db.valoraciones)
          ..where((t) =>
              t.valoracion.equalsValue(valoracion) & t.fecha.isBiggerThanValue(desde)))
        .get();
    return {
      for (final fila in filas)
        fila.idsPrendas
            .split(',')
            .map((s) => int.tryParse(s.trim()))
            .whereType<int>()
            .toSet(),
    };
  }

  /// Últimas valoraciones registradas (más recientes primero).
  Stream<List<Valoracion>> verValoraciones() =>
      (_db.select(_db.valoraciones)
            ..orderBy([(t) => OrderingTerm.desc(t.fecha)]))
          .watch();

  /// Crea un conjunto con sus prendas en una transacción.
  Future<int> crear({
    required DateTime fecha,
    required bool planificado,
    required Ocasion ocasion,
    double? tempReal,
    double? sensacion,
    String condicion = '',
    required Map<Rol, List<int>> prendasPorRol,
  }) async {
    return await _db.transaction(() async {
      final conjuntoId = await _db.into(_db.outfits).insert(
            OutfitsCompanion.insert(
              fecha: fecha,
              planificado: Value(planificado),
              ocasion: Value(ocasion),
              tempReal: Value(tempReal),
              sensacion: Value(sensacion),
              condicion: Value(condicion),
            ),
          );
      for (final entrada in prendasPorRol.entries) {
        for (final prendaId in entrada.value) {
          await _db.into(_db.outfitItems).insert(
                OutfitItemsCompanion.insert(
                  conjuntoId: conjuntoId,
                  prendaId: prendaId,
                  rol: entrada.key,
                ),
              );
        }
      }
      return conjuntoId;
    });
  }

  /// Acepta el conjunto para la fecha indicada y registra el uso de sus
  /// prendas (contador + último uso). Todo dentro de una transacción para
  /// evitar que un conjunto quede marcado como aceptado sin actualizar los
  /// contadores de uso, o viceversa.
  Future<void> aceptar(int conjuntoId, {DateTime? cuando}) async {
    final fecha = cuando ?? DateTime.now();
    return await _db.transaction(() async {
      final conjunto =
          await (_db.select(_db.outfits)..where((t) => t.id.equals(conjuntoId)))
              .getSingleOrNull();
      if (conjunto == null) return;

      await (_db.update(_db.outfits)..where((t) => t.id.equals(conjuntoId)))
          .write(OutfitsCompanion(
        aceptado: const Value(true),
        planificado: const Value(false),
        fecha: Value(fecha),
      ));

      final ids = await idsDeConjunto(conjuntoId);
      await (_db.update(_db.items)..where((t) => t.id.isIn(ids))).write(
        ItemsCompanion(ultimoUso: Value(fecha)),
      );
      await _db.customUpdate(
        'UPDATE items SET veces_usado = veces_usado + 1 '
        'WHERE id IN (${List.filled(ids.length, '?').join(', ')})',
        variables: ids.map(Variable.new).toList(),
      );
    });
  }

  Future<void> eliminar(int conjuntoId) async {
    return await _db.transaction(() async {
      await (_db.delete(_db.outfitItems)
            ..where((t) => t.conjuntoId.equals(conjuntoId)))
          .go();
      await (_db.delete(_db.outfits)..where((t) => t.id.equals(conjuntoId)))
          .go();
    });
  }

  Future<List<int>> idsDeConjunto(int conjuntoId) async {
    final filas = await (_db.select(_db.outfitItems)
          ..where((t) => t.conjuntoId.equals(conjuntoId)))
        .get();
    return filas.map((f) => f.prendaId).toList();
  }

  /// Observa el historial (conjuntos aceptados), del más reciente al más antiguo.
  Stream<List<ConjuntoConPrendas>> verHistorial({int limite = 365}) {
    final consulta = _db.select(_db.outfitItems).join([
      innerJoin(_db.outfits, _db.outfits.id.equalsExp(_db.outfitItems.conjuntoId)),
      innerJoin(_db.items, _db.items.id.equalsExp(_db.outfitItems.prendaId)),
    ]);
    consulta.where(_db.outfits.aceptado.equals(true));
    consulta.orderBy([OrderingTerm.desc(_db.outfits.fecha)]);
    return consulta.watch().asyncMap((filas) async {
      final agrupados = _agrupar(filas);
      return agrupados.take(limite).toList();
    });
  }

  /// Observa los conjuntos planificados para el futuro.
  Stream<List<ConjuntoConPrendas>> verPlanificados() {
    final consulta = _db.select(_db.outfitItems).join([
      innerJoin(_db.outfits, _db.outfits.id.equalsExp(_db.outfitItems.conjuntoId)),
      innerJoin(_db.items, _db.items.id.equalsExp(_db.outfitItems.prendaId)),
    ]);
    consulta.where(
      _db.outfits.planificado.equals(true) & _db.outfits.aceptado.equals(false),
    );
    consulta.orderBy([OrderingTerm.asc(_db.outfits.fecha)]);
    return consulta.watch().map(_agrupar);
  }

  /// Conjuntos usados (aceptados) entre dos fechas, ambos inclusive.
  Future<List<ConjuntoConPrendas>> usadosEntre(DateTime desde, DateTime hasta) async {
    final consulta = _db.select(_db.outfitItems).join([
      innerJoin(_db.outfits, _db.outfits.id.equalsExp(_db.outfitItems.conjuntoId)),
      innerJoin(_db.items, _db.items.id.equalsExp(_db.outfitItems.prendaId)),
    ]);
    consulta.where(
      _db.outfits.aceptado.equals(true) &
          _db.outfits.fecha.isBiggerOrEqualValue(desde) &
          _db.outfits.fecha.isSmallerOrEqualValue(hasta),
    );
    final filas = await consulta.get();
    return _agrupar(filas);
  }
  /// Devuelve los conjuntos aceptados cuyo conjunto de prendas coincide
  /// exactamente con [idsPrendas] dentro de los últimos [dias] días.
  Future<List<Conjunto>> combinacionesIguales(
    Set<int> idsPrendas,
    int dias,
  ) async {
    final ahora = DateTime.now();
    final desde = ahora.subtract(Duration(days: dias));
    final usados = await usadosEntre(desde, ahora);
    return usados
        .where((c) => c.idsPrendas.length == idsPrendas.length &&
            c.idsPrendas.containsAll(idsPrendas))
        .map((c) => c.conjunto)
        .toList();
  }

  /// Número de conjuntos distintos aceptados en el historial.
  Future<int> contarDistintos() async {
    final total = countAll();
    final consulta = _db.selectOnly(_db.outfits)
      ..addColumns([total])
      ..where(_db.outfits.aceptado.equals(true));
    final fila = await consulta.getSingle();
    return fila.read(total) ?? 0;
  }

  List<ConjuntoConPrendas> _agrupar(List<TypedResult> filas) {
    final mapa = <int, ConjuntoConPrendas>{};
    for (final fila in filas) {
      final conjunto = fila.readTable(_db.outfits);
      final prenda = fila.readTable(_db.items);
      final rol = fila.readTable(_db.outfitItems).rol;
      mapa.putIfAbsent(
        conjunto.id,
        () => ConjuntoConPrendas(conjunto: conjunto, porRol: {}),
      );
      mapa[conjunto.id]!.porRol.putIfAbsent(rol, () => []).add(prenda);
    }
    final lista = mapa.values.toList()
      ..sort((a, b) => b.conjunto.fecha.compareTo(a.conjunto.fecha));
    return lista;
  }
}
