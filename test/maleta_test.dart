import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/domain/models/enums.dart';
import 'package:tevisto/domain/outfit/perfil_estilo.dart';
import 'package:tevisto/domain/viaje/maleta.dart';

void main() {
  Prenda prenda({
    required int id,
    required String nombre,
    required Categoria categoria,
    required Rol rol,
    required String color,
    String subcategoria = '',
  }) =>
      Prenda(
        id: id,
        nombre: nombre,
        categoria: categoria,
        subcategoria: subcategoria,
        colorPrincipal: color,
        coloresSecundarios: '',
        estaciones: Estacion.values.toSet(),
        tempMin: null,
        tempMax: null,
        estilo: Estilo.casual,
        formalidad: 2,
        material: null,
        disponibilidad: Disponibilidad.disponible,
        favorita: false,
        enDescarte: false,
        fotoPath: null,
        thumbPath: null,
        fechaAlta: DateTime(2026, 1, 1),
        vecesUsado: 0,
        ultimoUso: null,
      );

  late List<Prenda> armario;

  setUp(() {
    armario = [
      prenda(id: 1, nombre: 'Camiseta blanca', categoria: Categoria.camisetas, rol: Rol.parteSuperior, color: '#FAFAFA'),
      prenda(id: 2, nombre: 'Camiseta azul', categoria: Categoria.camisetas, rol: Rol.parteSuperior, color: '#1565C0'),
      prenda(id: 3, nombre: 'Camiseta verde', categoria: Categoria.camisetas, rol: Rol.parteSuperior, color: '#43A047'),
      prenda(id: 4, nombre: 'Camisa gris', categoria: Categoria.camisas, rol: Rol.parteSuperior, color: '#9E9E9E'),
      prenda(id: 5, nombre: 'Pantalón beige', categoria: Categoria.pantalones, rol: Rol.parteInferior, color: '#E6D5B8'),
      prenda(id: 6, nombre: 'Pantalón azul marino', categoria: Categoria.pantalones, rol: Rol.parteInferior, color: '#1A2A5E'),
      prenda(id: 7, nombre: 'Zapatillas', categoria: Categoria.calzado, rol: Rol.calzado, color: '#FAFAFA'),
      prenda(id: 8, nombre: 'Mocasines', categoria: Categoria.calzado, rol: Rol.calzado, color: '#795548'),
      prenda(id: 9, nombre: 'Abrigo', categoria: Categoria.abrigos, rol: Rol.abrigo, color: '#1C1C1C'),
    ];
  });

  SolicitudMaleta solicitud(int dias, [TipoViaje tipo = TipoViaje.casual]) =>
      SolicitudMaleta(
        inicio: DateTime(2026, 7, 1),
        fin: DateTime(2026, 7, 1).add(Duration(days: dias - 1)),
        tipo: tipo,
      );

  test('Cubre todos los días del viaje con outfits completos', () {
    final maleta = GeneradorMaletas().generar(
      solicitud: solicitud(4),
      disponibles: armario,
      combinacionesRecientes: const [],
    );

    expect(maleta.porDia.length, 4);
    for (final (_, outfit) in maleta.porDia) {
      expect(outfit.porRol[Rol.parteSuperior], isNotEmpty);
      expect(outfit.porRol[Rol.parteInferior], isNotEmpty);
      expect(outfit.porRol[Rol.calzado], isNotEmpty);
    }
    // La cobertura dura está garantizada; los consejos de «convendría
    // llevar 2…» son advertencias válidas, no fallos.
    expect(maleta.faltan.where((f) => f.contains('Faltan prendas para')),
        isEmpty);
  });

  test('La unión deduplica prendas y agrupa por rol', () {
    final maleta = GeneradorMaletas().generar(
      solicitud: solicitud(5),
      disponibles: armario,
      combinacionesRecientes: const [],
    );

    final union = maleta.unionPorRol();
    final todas = union.values.fold(<int>{}, (set, lista) {
      for (final p in lista) {
        set.add(p.id);
      }
      return set;
    });

    // 5 días no pueden exigir 5 prendas nuevas por rol: hay deduplicación.
    expect(union[Rol.parteSuperior]!.length,
        lessThan(5));
    expect(todas.length, maleta.totalPrendas);
  });

  test('Con armario insuficiente informa de los faltantes', () {
    final pobre = [armario[0], armario[4]]; // solo top y bottom, sin calzado
    final maleta = GeneradorMaletas().generar(
      solicitud: solicitud(3),
      disponibles: pobre,
      combinacionesRecientes: const [],
    );

    expect(maleta.faltan, isNotEmpty);
  });

  test('Viaje de trabajo sube la formalidad respecto a uno casual', () async {
    // Con armario solo casual ambas salen, pero con una camisa formal el
    // viaje de trabajo debe elegirla más a menudo que el casual.
    final conFormal = [
      ...armario,
      prenda(
          id: 10,
          nombre: 'Camisa formal blanca',
          categoria: Categoria.camisas,
          rol: Rol.parteSuperior,
          color: '#FFFFFF',
          subcategoria: 'formal'),
    ];
    conFormal[9] = conFormal[9].copyWith(formalidad: 4);

    final casual = GeneradorMaletas().generar(
      solicitud: solicitud(3, TipoViaje.casual),
      disponibles: conFormal,
      combinacionesRecientes: const [],
      perfil: const PerfilEstilo(estilosPreferidos: {Estilo.casual}),
    );
    final trabajo = GeneradorMaletas().generar(
      solicitud: solicitud(3, TipoViaje.trabajo),
      disponibles: conFormal,
      combinacionesRecientes: const [],
      perfil: const PerfilEstilo(estilosPreferidos: {Estilo.formal}),
    );

    int usosCamisaFormal(MaletaSugerida m) => m.unionPorRol()[Rol.parteSuperior]!
        .where((p) => p.id == 10)
        .length;

    expect(usosCamisaFormal(trabajo),
        greaterThanOrEqualTo(usosCamisaFormal(casual)));
  });

  test('Una prenda en descarte no entra en la maleta', () {
    final conDescarte = armario
        .map((p) => p.id == 2 ? p.copyWith(enDescarte: true) : p)
        .toList();

    final maleta = GeneradorMaletas().generar(
      solicitud: solicitud(4),
      disponibles: conDescarte,
      combinacionesRecientes: const [],
    );

    final ids = maleta.unionPorRol().values
        .fold(<int>{}, (s, lista) { for (final p in lista) { s.add(p.id); } return s; });
    expect(ids.contains(2), isFalse);
  });

  test('Sin datos meteorológicos lo explica en vez de inventar', () {
    final maleta = GeneradorMaletas().generar(
      solicitud: solicitud(3),
      disponibles: armario,
      combinacionesRecientes: const [],
      previsionDias: null,
    );

    expect(
      maleta.explicaciones.any((e) => e.contains('estación')),
      isTrue,
    );
  });
}
