import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/domain/models/enums.dart';
import 'package:tevisto/domain/outfit/motor_outfits.dart';

Prenda prendaDe({
  required int id,
  required String nombre,
  required Categoria categoria,
  String subcategoria = '',
  required String color,
  Set<Estacion> estaciones = const {},
  double? tempMin,
  double? tempMax,
  Estilo estilo = Estilo.casual,
  int formalidad = 2,
  String? material,
  int vecesUsado = 0,
  DateTime? ultimoUso,
}) {
  return Prenda(
    id: id,
    nombre: nombre,
    categoria: categoria,
    subcategoria: subcategoria,
    colorPrincipal: color,
    coloresSecundarios: '',
    estaciones: estaciones,
    tempMin: tempMin,
    tempMax: tempMax,
    estilo: estilo,
    formalidad: formalidad,
    material: material,
    disponibilidad: Disponibilidad.disponible,
    favorita: false,
    enDescarte: false,
    fotoPath: null,
    thumbPath: null,
    fechaAlta: DateTime(2026, 1, 1),
    vecesUsado: vecesUsado,
    ultimoUso: ultimoUso,
  );
}

void main() {
  DateTime fechaBase() => DateTime(2026, 11, 29); // otoño

  ContextoDia contexto({
    double temp = 18,
    double? min,
    double? max,
    int lluvia = 10,
    Ocasion ocasion = Ocasion.normal,
    bool sinDatos = false,
  }) =>
      ContextoDia(
        fecha: fechaBase(),
        tempActual: temp,
        tempMin: min ?? temp - 4,
        tempMax: max ?? temp + 4,
        sensacion: temp,
        probLluvia: lluvia,
        viento: 10,
        ocasion: ocasion,
        sinDatosMeteo: sinDatos,
      );

  List<Prenda> armarioBasico() => [
        prendaDe(
          id: 1,
          nombre: 'Jersey azul',
          categoria: Categoria.jerseys,
          color: '#1A2A5E',
          estaciones: {Estacion.otono, Estacion.invierno},
          tempMin: 0,
          tempMax: 16,
        ),
        prendaDe(
          id: 2,
          nombre: 'Pantalón gris',
          categoria: Categoria.pantalones,
          color: '#616161',
          tempMin: 5,
          tempMax: 35,
        ),
        prendaDe(
          id: 3,
          nombre: 'Zapatillas blancas',
          categoria: Categoria.calzado,
          color: '#FAFAFA',
          tempMin: 0,
          tempMax: 35,
        ),
      ];

  test('Día frío: incluye abrigo obligatoriamente', () {
    final motor = MotorOutfits(aleatorio: math.Random(1));
    final prendas = [
      ...armarioBasico(),
      prendaDe(
        id: 4,
        nombre: 'Abrigo azul marino',
        categoria: Categoria.abrigos,
        color: '#1A2A5E',
        estaciones: {Estacion.invierno, Estacion.otono},
        tempMin: -5,
        tempMax: 10,
      ),
    ];

    final s = motor.generar(
      disponibles: prendas,
      contexto: contexto(temp: 5, min: 2, max: 8),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );

    expect(s, isNotNull);
    expect(s!.porRol[Rol.abrigo], isNotEmpty);
    expect(
      s.explicaciones.any((e) => e.contains('frío')),
      isTrue,
    );
  });

  test('Día caluroso: prefiere bermudas si existen', () {
    final motor = MotorOutfits(aleatorio: math.Random(2));
    final prendas = [
      prendaDe(
        id: 1,
        nombre: 'Camiseta blanca',
        categoria: Categoria.camisetas,
        color: '#FAFAFA',
        tempMin: 18,
        tempMax: 40,
      ),
      prendaDe(
        id: 2,
        nombre: 'Pantalón largo',
        categoria: Categoria.pantalones,
        color: '#616161',
        tempMin: 5,
        tempMax: 35,
      ),
      prendaDe(
        id: 3,
        nombre: 'Bermuda beige',
        categoria: Categoria.bermudas,
        color: '#E6D5B8',
        tempMin: 22,
        tempMax: 42,
      ),
      prendaDe(
        id: 4,
        nombre: 'Zapatillas',
        categoria: Categoria.calzado,
        color: '#FAFAFA',
        tempMin: 0,
        tempMax: 35,
      ),
    ];

    final s = motor.generar(
      disponibles: prendas,
      contexto: contexto(temp: 32, min: 26, max: 38),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );

    expect(s, isNotNull);
    expect(s!.porRol[Rol.parteInferior]!.first.categoria,
        Categoria.bermudas);
  });

  test('Con lluvia: descarta sandalias', () {
    final motor = MotorOutfits(aleatorio: math.Random(3));
    final prendas = [
      ...armarioBasico(),
      prendaDe(
        id: 4,
        nombre: 'Sandalias',
        categoria: Categoria.calzado,
        subcategoria: 'sandalias',
        color: '#8D6E63',
        tempMin: 18,
        tempMax: 42,
      ),
    ];

    final s = motor.generar(
      disponibles: prendas,
      contexto: contexto(temp: 20, lluvia: 70),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );

    expect(s, isNotNull);
    expect(s!.porRol[Rol.calzado]!.first.nombre, 'Zapatillas blancas');
  });

  test('Ocasión formal: elige la prenda más formal', () {
    final motor = MotorOutfits(aleatorio: math.Random(4));
    final prendas = [
      prendaDe(
        id: 1,
        nombre: 'Camiseta deportiva',
        categoria: Categoria.camisetas,
        color: '#FAFAFA',
        tempMin: 12,
        tempMax: 35,
        estilo: Estilo.deportivo,
        formalidad: 1,
      ),
      prendaDe(
        id: 2,
        nombre: 'Camisa blanca',
        categoria: Categoria.camisas,
        color: '#FAFAFA',
        tempMin: 12,
        tempMax: 32,
        estilo: Estilo.formal,
        formalidad: 4,
      ),
      prendaDe(
        id: 3,
        nombre: 'Pantalón de traje',
        categoria: Categoria.pantalones,
        color: '#37474F',
        tempMin: 5,
        tempMax: 35,
        estilo: Estilo.formal,
        formalidad: 4,
      ),
      prendaDe(
        id: 4,
        nombre: 'Zapatos de vestir',
        categoria: Categoria.calzado,
        subcategoria: 'zapato',
        color: '#212121',
        tempMin: 0,
        tempMax: 35,
        estilo: Estilo.formal,
        formalidad: 5,
      ),
    ];

    final s = motor.generar(
      disponibles: prendas,
      contexto: contexto(temp: 20, ocasion: Ocasion.formal),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );

    expect(s, isNotNull);
    expect(s!.porRol[Rol.parteSuperior]!.first.nombre, 'Camisa blanca');
  });

  test('Rotación: prefiere la prenda sin estrenar a la muy usada', () {
    final motor = MotorOutfits(aleatorio: math.Random(5));
    final prendas = [
      prendaDe(
        id: 1,
        nombre: 'Camiseta muy usada',
        categoria: Categoria.camisetas,
        color: '#1565C0',
        tempMin: 12,
        tempMax: 35,
        vecesUsado: 10,
        ultimoUso: DateTime(2026, 11, 28),
      ),
      prendaDe(
        id: 2,
        nombre: 'Camiseta sin estrenar',
        categoria: Categoria.camisetas,
        color: '#1565C0',
        tempMin: 12,
        tempMax: 35,
      ),
      ...armarioBasico().where((p) => p.categoria != Categoria.jerseys),
    ];

    final s = motor.generar(
      disponibles: prendas,
      contexto: contexto(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );

    expect(s, isNotNull);
    expect(s!.porRol[Rol.parteSuperior]!.first.nombre,
        'Camiseta sin estrenar');
  });

  test('No repite una combinación usada si hay alternativa, y si no la hay, '
      'la marca como repetición parcial', () {
    final motor = MotorOutfits(aleatorio: math.Random(6));
    final camiseta = prendaDe(
      id: 1,
      nombre: 'Camiseta única',
      categoria: Categoria.camisetas,
      color: '#1565C0',
      tempMin: 12,
      tempMax: 35,
    );
    final pantalon = prendaDe(
      id: 2,
      nombre: 'Pantalón único',
      categoria: Categoria.pantalones,
      color: '#616161',
      tempMin: 5,
      tempMax: 35,
    );
    final zapatillas = prendaDe(
      id: 3,
      nombre: 'Zapatillas únicas',
      categoria: Categoria.calzado,
      color: '#FAFAFA',
      tempMin: 0,
      tempMax: 35,
    );

    // Caso A: solo existe esa combinación → repetición parcial explicada.
    final a = motor.generar(
      disponibles: [camiseta, pantalon, zapatillas],
      contexto: contexto(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: [
        {1, 2, 3},
      ],
    );
    expect(a, isNotNull);
    expect(a!.repeticionParcial, isTrue);

    // Caso B: hay un calzado alternativo → elige la combinación nueva.
    final b = motor.generar(
      disponibles: [
        camiseta,
        pantalon,
        zapatillas,
        prendaDe(
          id: 4,
          nombre: 'Zapatillas nuevas',
          categoria: Categoria.calzado,
          color: '#37474F',
          tempMin: 0,
          tempMax: 35,
        ),
      ],
      contexto: contexto(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: [
        {1, 2, 3},
      ],
    );
    expect(b, isNotNull);
    expect(b!.repeticionParcial, isFalse);
    expect(b.porRol[Rol.calzado]!.first.nombre, 'Zapatillas nuevas');
  });

  test('Armonía de color: evita el choque y prefiere el neutro', () {
    final motor = MotorOutfits(aleatorio: math.Random(7));
    final prendas = [
      // Dos tops: verde saturado (choca algo con rojo) y blanco neutro.
      // El blanco además está algo menos usado, para que gane con claridad.
      prendaDe(
        id: 1,
        nombre: 'Camiseta verde viva',
        categoria: Categoria.camisetas,
        color: '#00C853',
        tempMin: 12,
        tempMax: 35,
        vecesUsado: 4,
        ultimoUso: DateTime(2026, 11, 20),
      ),
      prendaDe(
        id: 2,
        nombre: 'Camiseta blanca',
        categoria: Categoria.camisetas,
        color: '#FAFAFA',
        tempMin: 12,
        tempMax: 35,
        vecesUsado: 3,
        ultimoUso: DateTime(2026, 11, 19),
      ),
      prendaDe(
        id: 3,
        nombre: 'Pantalón rojo',
        categoria: Categoria.pantalones,
        color: '#D32F2F',
        tempMin: 5,
        tempMax: 35,
      ),
      prendaDe(
        id: 4,
        nombre: 'Zapatillas',
        categoria: Categoria.calzado,
        color: '#9E9E9E',
        tempMin: 0,
        tempMax: 35,
      ),
    ];

    final s = motor.generar(
      disponibles: prendas,
      contexto: contexto(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );

    expect(s, isNotNull);
    expect(s!.porRol[Rol.parteSuperior]!.first.nombre, 'Camiseta blanca');
  });

  test('Sin prendas suficientes devuelve null', () {
    final motor = MotorOutfits(aleatorio: math.Random(8));
    final s = motor.generar(
      disponibles: [
        prendaDe(
          id: 1,
          nombre: 'Solo una camiseta',
          categoria: Categoria.camisetas,
          color: '#1565C0',
        ),
      ],
      contexto: contexto(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNull);
  });
}
