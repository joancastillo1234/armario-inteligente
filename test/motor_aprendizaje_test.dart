import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Color;

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/domain/models/enums.dart';
import 'package:tevisto/domain/outfit/motor_outfits.dart';
import 'package:tevisto/domain/outfit/perfil_estilo.dart';

/// Fixtures del aprendizaje del motor: dos conjuntos base idénticos en
/// estadísticas, de modo que SOLO el feedback y el perfil deciden.
void main() {
  late List<Prenda> prendas;

  Prenda prenda({
    required int id,
    required String nombre,
    required Categoria categoria,
    required Rol rol,
    required String color,
  }) =>
      Prenda(
        id: id,
        nombre: nombre,
        categoria: categoria,
        subcategoria: '',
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

  Set<int> idsDe(MotorOutfits motor, List<Prenda> disponibles) {
    final sugerido = motor.generar(
      disponibles: disponibles,
      contexto: ContextoDia.estacional(DateTime(2026, 7, 15), Ocasion.normal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    return sugerido?.idsPrendas ?? {};
  }

  setUp(() {
    prendas = [
      prenda(
          id: 1,
          nombre: 'Camiseta azul',
          categoria: Categoria.camisetas,
          rol: Rol.parteSuperior,
          color: '#1565C0'),
      prenda(
          id: 2,
          nombre: 'Camiseta roja',
          categoria: Categoria.camisetas,
          rol: Rol.parteSuperior,
          color: '#D32F2F'),
      prenda(
          id: 3,
          nombre: 'Pantalón gris',
          categoria: Categoria.pantalones,
          rol: Rol.parteInferior,
          color: '#616161'),
      prenda(
          id: 4,
          nombre: 'Zapatillas blancas',
          categoria: Categoria.calzado,
          rol: Rol.calzado,
          color: '#FAFAFA'),
    ];
  });

  Set<Set<int>> rechazoA() => {
        {1, 3, 4} // combinación con la camiseta azul
      };

  test('Sin feedback, las dos combinaciones son válidas', () {
    final ids = idsDe(MotorOutfits(), prendas);
    expect(ids.contains(3), isTrue);
    expect(ids.contains(4), isTrue);
    expect(ids.contains(1) || ids.contains(2), isTrue);
  });

  test('Una combinación rechazada se evita en la siguiente recomendación',
      () {
    final motor = MotorOutfits();
    final ids = motor.generar(
      disponibles: prendas,
      contexto: ContextoDia.estacional(DateTime(2026, 7, 15), Ocasion.normal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
      combinacionesRechazadas: rechazoA(),
    )!.idsPrendas;

    // La camiseta roja (fuera del rechazo) es la elegida.
    expect(ids.contains(2), isTrue);
    expect(ids.contains(1), isFalse);
  });

  test('Una combinación que gustó se vuelve a proponer', () {
    final motor = MotorOutfits();
    final ids = motor.generar(
      disponibles: prendas,
      contexto: ContextoDia.estacional(DateTime(2026, 7, 15), Ocasion.normal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
      combinacionesGustadas: rechazoA(),
    )!.idsPrendas;

    expect(ids, {1, 3, 4});
  });

  test('Una prenda favorita se prioriza frente a otra equivalente', () {
    final favorita = prendas
        .map((p) =>
            p.id == 1 ? _copiarConFavorita(p, favorita: true) : p)
        .toList();

    final motor = MotorOutfits();
    final ids = motor.generar(
      disponibles: favorita,
      contexto: ContextoDia.estacional(DateTime(2026, 7, 15), Ocasion.normal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    )!.idsPrendas;

    expect(ids.contains(1), isTrue);
  });

  test('El perfil excluye los colores que el usuario evita', () {
    const perfil = PerfilEstilo(coloresEvitar: [Color(0xFFD32F2F)]);
    final motor = MotorOutfits();
    final ids = motor.generar(
      disponibles: prendas,
      contexto: ContextoDia.estacional(DateTime(2026, 7, 15), Ocasion.normal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
      perfil: perfil,
    )!.idsPrendas;

    expect(ids.contains(2), isFalse);
    expect(ids.contains(1), isTrue);
  });

  test('El perfil bonifica los colores favoritos', () {
    const perfil = PerfilEstilo(coloresFavoritos: [Color(0xFF1565C0)]);
    final motor = MotorOutfits();
    final ids = motor.generar(
      disponibles: prendas,
      contexto: ContextoDia.estacional(DateTime(2026, 7, 15), Ocasion.normal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
      perfil: perfil,
    )!.idsPrendas;

    expect(ids.contains(1), isTrue);
  });

  test('Las prendas en descarte nunca se recomiendan', () {
    final conDescarte = [
      ...prendas,
      prenda(
          id: 9,
          nombre: 'Camiseta descartada',
          categoria: Categoria.camisetas,
          rol: Rol.parteSuperior,
          color: '#00FF00'),
    ];
    final conDescarteMarcada = conDescarte
        .map((p) => p.id == 9 ? _copiarConFavorita(p, enDescarte: true) : p)
        .toList();

    for (int i = 0; i < 5; i++) {
      final ids = idsDe(MotorOutfits(), conDescarteMarcada);
      expect(ids.contains(9), isFalse);
    }
  });

  test('El perfil serializa y deserializa correctamente', () {
    const perfil = PerfilEstilo(
      estilosPreferidos: {Estilo.formal, Estilo.clasico},
      coloresFavoritos: [Color(0xFF1565C0)],
      coloresEvitar: [Color(0xFFD32F2F)],
      formalidadHabitual: 4,
    );
    final copia = PerfilEstilo.deserializar(perfil.serializar());
    expect(copia.estilosPreferidos, {Estilo.formal, Estilo.clasico});
    expect(copia.coloresFavoritos.single, const Color(0xFF1565C0));
    expect(copia.coloresEvitar.single, const Color(0xFFD32F2F));
    expect(copia.formalidadHabitual, 4);
  });
}

Prenda _copiarConFavorita(Prenda p, {bool favorita = false, bool enDescarte = false}) =>
    Prenda(
      id: p.id,
      nombre: p.nombre,
      categoria: p.categoria,
      subcategoria: p.subcategoria,
      colorPrincipal: p.colorPrincipal,
      coloresSecundarios: p.coloresSecundarios,
      estaciones: p.estaciones,
      tempMin: p.tempMin,
      tempMax: p.tempMax,
      estilo: p.estilo,
      formalidad: p.formalidad,
      material: p.material,
      disponibilidad: p.disponibilidad,
      favorita: favorita,
      enDescarte: enDescarte,
      fotoPath: p.fotoPath,
      thumbPath: p.thumbPath,
      fechaAlta: p.fechaAlta,
      vecesUsado: p.vecesUsado,
      ultimoUso: p.ultimoUso,
    );
