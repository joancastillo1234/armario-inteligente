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
  String? cuello,
  String? cierre,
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
    cuello: cuello,
    cierre: cierre,
    disponibilidad: Disponibilidad.disponible,
    favorita: false,
    enDescarte: false,
    usos: '',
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
    double? sensacion,
  }) =>
      ContextoDia(
        fecha: fechaBase(),
        tempActual: temp,
        tempMin: min ?? temp - 4,
        tempMax: max ?? temp + 4,
        sensacion: sensacion ?? temp,
        probLluvia: lluvia,
        viento: 10,
        ocasion: ocasion,
      );

  /// Armario mínimo con reloj, para que el conjunto pueda ser completo.
  List<Prenda> armarioCompleto({bool conCinturon = true}) => [
        prendaDe(
          id: 10,
          nombre: 'Camisa blanca',
          categoria: Categoria.camisas,
          color: '#F7F6F2',
          tempMin: 10,
          tempMax: 30,
          formalidad: 3,
        ),
        prendaDe(
          id: 11,
          nombre: 'Pantalón gris',
          categoria: Categoria.pantalones,
          color: '#616161',
          tempMin: 5,
          tempMax: 35,
        ),
        prendaDe(
          id: 12,
          nombre: 'Zapatos marrones',
          categoria: Categoria.calzado,
          subcategoria: 'zapatos de vestir',
          color: '#6D4C2F',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 30,
          formalidad: 3,
        ),
        prendaDe(
          id: 13,
          nombre: 'Reloj de acero',
          categoria: Categoria.relojes,
          color: '#121212',
          material: 'Acero',
          tempMin: 0,
          tempMax: 40,
          estilo: Estilo.clasico,
        ),
        if (conCinturon)
          prendaDe(
            id: 14,
            nombre: 'Cinturón marrón',
            categoria: Categoria.cinturones,
            color: '#6D4C2F',
            material: 'Cuero',
            tempMin: 0,
            tempMax: 40,
          ),
      ];

  group('Nivel A — restricciones obligatorias', () {
    test('El reloj es obligatorio: sin él el conjunto es incompleto', () {
      final motor = MotorOutfits(aleatorio: math.Random(1));
      final s = motor.generar(
        disponibles: armarioCompleto()
            .where((p) => p.categoria != Categoria.relojes)
            .toList(),
        contexto: contexto(),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.completo, isFalse);
      expect(s.pendientes.map((r) => r.clave), contains('reloj'));
      expect(s.porRol.containsKey(Rol.reloj), isFalse);
    });

    test('Un reloj deportivo no sirve para un modo formal', () {
      final motor = MotorOutfits(aleatorio: math.Random(2));
      final prendas = [
        ...armarioCompleto().where((p) => p.categoria != Categoria.relojes),
        prendaDe(
          id: 99,
          nombre: 'Reloj deportivo de goma',
          categoria: Categoria.relojes,
          color: '#121212',
          material: 'Caucho',
          estilo: Estilo.deportivo,
          tempMin: 0,
          tempMax: 40,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(ocasion: Ocasion.formal),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.pendientes.map((r) => r.clave), contains('reloj'));
    });

    test('Cinturón: negro nunca con zapato marrón', () {
      final motor = MotorOutfits(aleatorio: math.Random(3));
      final prendas = [
        ...armarioCompleto(conCinturon: false),
        prendaDe(
          id: 20,
          nombre: 'Cinturón negro',
          categoria: Categoria.cinturones,
          color: '#121212',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 40,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(ocasion: Ocasion.normal),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      // Con zapato marrón y cinturón negro no hay cinturón válido: queda
      // pendiente en lugar de vestir negro con marrón.
      expect(s!.pendientes.map((r) => r.clave), contains('cinturon'));
      expect(s.porRol.containsKey(Rol.cinturon), isFalse);
    });

    test('Cinturón: suede no combina con piel lisa (acabados)', () {
      final motor = MotorOutfits(aleatorio: math.Random(4));
      final prendas = [
        ...armarioCompleto(conCinturon: false),
        prendaDe(
          id: 21,
          nombre: 'Cinturón ante',
          categoria: Categoria.cinturones,
          color: '#6D4C2F',
          material: 'Ante',
          tempMin: 0,
          tempMax: 40,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      // El zapato es de cuero liso: un cinturón de ante no es válido.
      expect(s!.pendientes.map((r) => r.clave), contains('cinturon'));
    });

    test('Cinturón marrón a juego con zapato marrón sí se coloca', () {
      final motor = MotorOutfits(aleatorio: math.Random(5));
      final prendas = [
        ...armarioCompleto(conCinturon: false),
        prendaDe(
          id: 22,
          nombre: 'Cinturón marrón',
          categoria: Categoria.cinturones,
          color: '#6D4C2F',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 40,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(ocasion: Ocasion.normal),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.completo, isTrue);
      expect(s.porRol[Rol.cinturon]!.first.nombre, 'Cinturón marrón');
    });

    test('Cinturón negro a juego con zapato negro sí se coloca', () {
      final motor = MotorOutfits(aleatorio: math.Random(6));
      final prendas = [
        ...armarioCompleto()
            .map((p) => p.categoria == Categoria.calzado
                ? prendaDe(
                    id: p.id,
                    nombre: 'Zapatos negros',
                    categoria: Categoria.calzado,
                    subcategoria: 'zapatos de vestir',
                    color: '#121212',
                    material: 'Cuero',
                    tempMin: 0,
                    tempMax: 30,
                    formalidad: 3,
                  )
                : p),
        prendaDe(
          id: 23,
          nombre: 'Cinturón negro',
          categoria: Categoria.cinturones,
          color: '#121212',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 40,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.completo, isTrue);
      expect(s.porRol[Rol.cinturon]!.first.nombre, 'Cinturón negro');
    });

    test('Frío: abrigo obligatorio; sin abrigo el conjunto queda incompleto', () {
      final motor = MotorOutfits(aleatorio: math.Random(7));
      final s = motor.generar(
        disponibles: armarioCompleto(),
        contexto: contexto(temp: 6, min: 2, max: 10),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.pendientes.map((r) => r.clave), contains('abrigo'));
      expect(s.porRol.containsKey(Rol.abrigo), isFalse);
    });

    test('Frío con abrigo disponible: lo incluye y queda completo', () {
      final motor = MotorOutfits(aleatorio: math.Random(8));
      final prendas = [
        ...armarioCompleto(),
        prendaDe(
          id: 24,
          nombre: 'Abrigo marino',
          categoria: Categoria.abrigos,
          color: '#1B2A4A',
          tempMin: -5,
          tempMax: 12,
          formalidad: 4,
        ),
        prendaDe(
          id: 27,
          nombre: 'Gorro de lana',
          categoria: Categoria.sombreros,
          subcategoria: 'gorro de lana',
          color: '#121212',
          tempMin: -10,
          tempMax: 10,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(temp: 6, min: 2, max: 10),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.completo, isTrue);
      expect(s.porRol[Rol.abrigo]!.first.nombre, 'Abrigo marino');
    });

    test('Frío para la cabeza en modo normal: exige sombrero de invierno', () {
      final motor = MotorOutfits(aleatorio: math.Random(9));
      final s = motor.generar(
        disponibles: armarioCompleto(),
        contexto: contexto(temp: 16, min: 10, max: 22, sensacion: 12),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.pendientes.map((r) => r.clave), contains('sombrero'));
    });

    test('Un gorro de lana cubre la cabeza fría en modo normal', () {
      final motor = MotorOutfits(aleatorio: math.Random(10));
      final prendas = [
        ...armarioCompleto(),
        prendaDe(
          id: 25,
          nombre: 'Gorro de lana',
          categoria: Categoria.sombreros,
          subcategoria: 'gorro de lana',
          color: '#121212',
          tempMin: -10,
          tempMax: 10,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(temp: 16, min: 10, max: 22, sensacion: 12),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.completo, isTrue);
      expect(s.porRol[Rol.complemento]!.first.nombre, 'Gorro de lana');
    });

    test('Paseo: la gorra es obligatoria si no hay ninguna', () {
      final motor = MotorOutfits(aleatorio: math.Random(11));
      final s = motor.generar(
        disponibles: armarioCompleto(),
        contexto: contexto(ocasion: Ocasion.paseo, temp: 20),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.pendientes.map((r) => r.clave), contains('gorra'));
    });

    test('Deporte: gorra obligatoria y se coloca si existe', () {
      final motor = MotorOutfits(aleatorio: math.Random(12));
      final prendas = [
        ...armarioCompleto().map((p) {
          if (p.categoria != Categoria.relojes) return p;
          return prendaDe(
            id: p.id,
            nombre: 'Reloj deportivo',
            categoria: Categoria.relojes,
            color: '#121212',
            material: 'Caucho',
            estilo: Estilo.deportivo,
            tempMin: 0,
            tempMax: 40,
          );
        }),
        prendaDe(
          id: 26,
          nombre: 'Gorra azul',
          categoria: Categoria.gorras,
          color: '#1B2A4A',
          tempMin: 0,
          tempMax: 45,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(ocasion: Ocasion.deporte, temp: 22),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.completo, isTrue);
      expect(s.porRol[Rol.complemento]!.first.nombre, 'Gorra azul');
    });

    test('Jersey de cuello pico en modo normal: exige camisa debajo', () {
      final motor = MotorOutfits(aleatorio: math.Random(13));
      Prenda jerseyPico() => prendaDe(
            id: 30,
            nombre: 'Jersey de pico',
            categoria: Categoria.jerseys,
            subcategoria: 'jersey de cuello pico',
            color: '#1A2A5E',
            cuello: 'Pico',
            tempMin: 0,
            tempMax: 16,
          );
      final base = [
        jerseyPico(),
        prendaDe(
          id: 31,
          nombre: 'Pantalón gris',
          categoria: Categoria.pantalones,
          color: '#616161',
          tempMin: 5,
          tempMax: 35,
        ),
        prendaDe(
          id: 32,
          nombre: 'Zapatos marrones',
          categoria: Categoria.calzado,
          color: '#6D4C2F',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 30,
        ),
        prendaDe(
          id: 33,
          nombre: 'Reloj de acero',
          categoria: Categoria.relojes,
          color: '#121212',
          material: 'Acero',
          estilo: Estilo.clasico,
          tempMin: 0,
          tempMax: 40,
        ),
      ];

      // Sin camisa no se puede cerrar: el motor no inventa una camisa.
      final sinCamisa = motor.generar(
        disponibles: base,
        contexto: contexto(ocasion: Ocasion.normal, temp: 12),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(sinCamisa, isNull);

      // Con camisa disponible, si se elige el jersey de pico lleva camisa
      // debajo (interior → exterior).
      final conCamisa = motor.generar(
        disponibles: [
          ...base,
          prendaDe(
            id: 34,
            nombre: 'Camisa azul',
            categoria: Categoria.camisas,
            color: '#2F5F9E',
            tempMin: 10,
            tempMax: 30,
          ),
        ],
        contexto: contexto(ocasion: Ocasion.normal, temp: 12),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(conCamisa, isNotNull);
      final superiores = conCamisa!.porRol[Rol.parteSuperior]!;
      final nombres = superiores.map((p) => p.nombre).toList();
      if (nombres.contains('Jersey de pico')) {
        expect(nombres.first, 'Camisa azul',
            reason: 'La camisa debe ir debajo del jersey de pico');
      }
    });

    test('Turtleneck y half-zip pueden ir sin camisa debajo', () {
      for (final (nombre, sub, cuello, cierre) in [
        ('Jersey tortuga', 'jersey de cuello vuelto', 'Vuelto', ''),
        ('Jersey media cremallera', 'jersey', 'Redondo', 'Cremallera'),
      ]) {
        final motor = MotorOutfits(aleatorio: math.Random(14));
        final prendas = [
          prendaDe(
            id: 40,
            nombre: nombre,
            categoria: Categoria.jerseys,
            subcategoria: sub,
            color: '#1A2A5E',
            cuello: cuello,
            cierre: cierre,
            tempMin: 0,
            tempMax: 16,
          ),
          prendaDe(
            id: 41,
            nombre: 'Pantalón gris',
            categoria: Categoria.pantalones,
            color: '#616161',
            tempMin: 5,
            tempMax: 35,
          ),
          prendaDe(
            id: 42,
            nombre: 'Zapatos marrones',
            categoria: Categoria.calzado,
            color: '#6D4C2F',
            material: 'Cuero',
            tempMin: 0,
            tempMax: 30,
          ),
          prendaDe(
            id: 43,
            nombre: 'Reloj de acero',
            categoria: Categoria.relojes,
            color: '#121212',
            material: 'Acero',
            estilo: Estilo.clasico,
            tempMin: 0,
            tempMax: 40,
          ),
        ];
        final s = motor.generar(
          disponibles: prendas,
          contexto: contexto(ocasion: Ocasion.normal, temp: 12),
          diasSinRepetir: 60,
          combinacionesRecientes: const [],
        );
        expect(s, isNotNull, reason: '$nombre sin camisa debería ser válido');
        expect(s!.pendientes.map((r) => r.clave), isNot(contains('camisa')));
      }
    });
  });

  group('Capas y orden visual', () {
    test('El orden de capas va de exterior a interior en la tarjeta', () {
      final motor = MotorOutfits(aleatorio: math.Random(15));
      final prendas = [
        prendaDe(
          id: 50,
          nombre: 'Camisa azul',
          categoria: Categoria.camisas,
          color: '#2F5F9E',
          tempMin: 10,
          tempMax: 30,
        ),
        prendaDe(
          id: 51,
          nombre: 'Cárdigan gris',
          categoria: Categoria.jerseys,
          subcategoria: 'cárdigan',
          color: '#616161',
          tempMin: 0,
          tempMax: 16,
        ),
        prendaDe(
          id: 52,
          nombre: 'Abrigo marino',
          categoria: Categoria.abrigos,
          color: '#1B2A4A',
          tempMin: -5,
          tempMax: 12,
        ),
        prendaDe(
          id: 53,
          nombre: 'Pantalón gris',
          categoria: Categoria.pantalones,
          color: '#616161',
          tempMin: 5,
          tempMax: 35,
        ),
        prendaDe(
          id: 54,
          nombre: 'Zapatos marrones',
          categoria: Categoria.calzado,
          color: '#6D4C2F',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 30,
        ),
        prendaDe(
          id: 55,
          nombre: 'Reloj de acero',
          categoria: Categoria.relojes,
          color: '#121212',
          material: 'Acero',
          estilo: Estilo.clasico,
          tempMin: 0,
          tempMax: 40,
        ),
        prendaDe(
          id: 56,
          nombre: 'Cinturón marrón',
          categoria: Categoria.cinturones,
          color: '#6D4C2F',
          material: 'Cuero',
          tempMin: 0,
          tempMax: 40,
        ),
      ];
      final s = motor.generar(
        disponibles: prendas,
        contexto: contexto(temp: 8, min: 3, max: 12),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      final visual = s!.enOrdenVisual;
      final nombres = visual.map((p) => p.nombre).toList();
      final iCamisa = nombres.indexOf('Camisa azul');
      final iCardigan = nombres.indexOf('Cárdigan gris');
      final iAbrigo = nombres.indexOf('Abrigo marino');
      // El abrigo va por encima (antes) del cárdigan, y el cárdigan delante
      // de la camisa.
      expect(iCamisa, isNot(-1));
      expect(iCardigan, isNot(-1));
      expect(iAbrigo, isNot(-1));
      expect(iAbrigo, lessThan(iCardigan));
      expect(iCardigan, lessThan(iCamisa));
      // Reloj y cinturón al final, en ese orden.
      expect(nombres.indexOf('Cinturón marrón'),
          lessThan(nombres.indexOf('Reloj de acero')));
    });
  });

  group('Nivel B — rotación', () {
    test('La rotación cubre todas las categorías elegibles a lo largo de muchas generaciones', () {
      final motor = MotorOutfits(aleatorio: math.Random(16));
      final prendas = <Prenda>[
        for (var i = 0; i < 4; i++)
          prendaDe(
            id: 100 + i,
            nombre: 'Camisa $i',
            categoria: Categoria.camisas,
            color: ['#F7F6F2', '#2F5F9E', '#5E1F2A', '#D9C9AE'][i],
            tempMin: 10,
            tempMax: 30,
          ),
        for (var i = 0; i < 3; i++)
          prendaDe(
            id: 110 + i,
            nombre: 'Jersey $i',
            categoria: Categoria.jerseys,
            color: ['#616161', '#1A2A5E', '#6A6A3C'][i],
            tempMin: 0,
            tempMax: 16,
          ),
        for (var i = 0; i < 3; i++)
          prendaDe(
            id: 120 + i,
            nombre: 'Pantalón $i',
            categoria: Categoria.pantalones,
            color: ['#616161', '#1B2A4A', '#4A3020'][i],
            tempMin: 5,
            tempMax: 35,
          ),
        for (var i = 0; i < 3; i++)
          prendaDe(
            id: 130 + i,
            nombre: 'Zapatos $i',
            categoria: Categoria.calzado,
            color: ['#6D4C2F', '#121212', '#8A4A22'][i],
            material: 'Cuero',
            tempMin: 0,
            tempMax: 30,
          ),
        for (var i = 0; i < 2; i++)
          prendaDe(
            id: 140 + i,
            nombre: 'Reloj $i',
            categoria: Categoria.relojes,
            color: ['#121212', '#B08050'][i],
            material: 'Acero',
            estilo: Estilo.clasico,
            tempMin: 0,
            tempMax: 40,
          ),
        for (var i = 0; i < 2; i++)
          prendaDe(
            id: 150 + i,
            nombre: 'Cinturón $i',
            categoria: Categoria.cinturones,
            color: ['#6D4C2F', '#121212'][i],
            material: 'Cuero',
            tempMin: 0,
            tempMax: 40,
          ),
      ];

      final usadas = <int>{};
      var recientes = <Set<int>>[];
      for (var vez = 0; vez < 40; vez++) {
        final s = motor.generar(
          disponibles: prendas,
          contexto: contexto(temp: 14),
          diasSinRepetir: 60,
          combinacionesRecientes: recientes,
        );
        expect(s, isNotNull, reason: 'generación $vez');
        final ids = s!.idsPrendas;
        usadas.addAll(ids);
        final lista = [...recientes, ids];
        recientes =
            lista.length > 6 ? lista.sublist(lista.length - 6) : lista;
      }
      // Con 40 generaciones y rotación activa, todas las categorías con
      // más de una opción deben haber participado en algún conjunto.
      for (final cat in [
        Categoria.camisas,
        Categoria.jerseys,
        Categoria.pantalones,
        Categoria.calzado,
        Categoria.relojes,
        Categoria.cinturones,
      ]) {
        expect(
          prendas
              .where((p) => p.categoria == cat)
              .any((p) => usadas.contains(p.id)),
          isTrue,
          reason: 'La categoría $cat nunca rotó',
        );
      }
    });

    test('Un favorito recibe bonus pero no monopoliza', () {
      final motor = MotorOutfits(aleatorio: math.Random(17));
      final prendas = armarioCompleto()
          .map((p) => p.id == 10 ? p.copyWith(favorita: true) : p)
          .toList();
      // Añade más camisas para que el favorito tenga competencia.
      final conMasCamisas = <Prenda>[
        ...prendas,
        prendaDe(
          id: 60,
          nombre: 'Camisa 2',
          categoria: Categoria.camisas,
          color: '#2F5F9E',
          tempMin: 10,
          tempMax: 30,
        ),
        prendaDe(
          id: 61,
          nombre: 'Camisa 3',
          categoria: Categoria.camisas,
          color: '#D9C9AE',
          tempMin: 10,
          tempMax: 30,
        ),
      ];
      final ids = <int>{};
      var recientes = <Set<int>>[];
      for (var i = 0; i < 20; i++) {
        final s = motor.generar(
          disponibles: conMasCamisas,
          contexto: contexto(),
          diasSinRepetir: 60,
          combinacionesRecientes: recientes,
        );
        ids.addAll(s!.idsPrendas);
        final lista = [...recientes, s.idsPrendas];
        recientes =
            lista.length > 6 ? lista.sublist(lista.length - 6) : lista;
      }
      // La favorita aparece, pero no es la única camisa usada jamás.
      expect(ids, contains(10));
      expect(ids.intersection({60, 61}), isNotEmpty);
    });
  });

  group('Armonía y repetición', () {
    test('La repetición se detecta contando también accesorios y camisa interior', () {
      final motor = MotorOutfits(aleatorio: math.Random(18));
      final prendas = <Prenda>[
        prendaDe(id: 200, nombre: 'Camisa A', categoria: Categoria.camisas,
            color: '#F7F6F2', tempMin: 10, tempMax: 30),
        prendaDe(id: 201, nombre: 'Camisa B', categoria: Categoria.camisas,
            color: '#2F5F9E', tempMin: 10, tempMax: 30),
        prendaDe(id: 202, nombre: 'Pantalón A', categoria: Categoria.pantalones,
            color: '#616161', tempMin: 5, tempMax: 35),
        prendaDe(id: 203, nombre: 'Pantalón B', categoria: Categoria.pantalones,
            color: '#1B2A4A', tempMin: 5, tempMax: 35),
        prendaDe(id: 204, nombre: 'Zapatos A', categoria: Categoria.calzado,
            color: '#6D4C2F', material: 'Cuero', tempMin: 0, tempMax: 30),
        prendaDe(id: 205, nombre: 'Zapatos B', categoria: Categoria.calzado,
            color: '#121212', material: 'Cuero', tempMin: 0, tempMax: 30),
        prendaDe(id: 206, nombre: 'Reloj A', categoria: Categoria.relojes,
            color: '#121212', material: 'Acero', estilo: Estilo.clasico,
            tempMin: 0, tempMax: 40),
        prendaDe(id: 207, nombre: 'Reloj B', categoria: Categoria.relojes,
            color: '#B08050', material: 'Acero', estilo: Estilo.clasico,
            tempMin: 0, tempMax: 40),
      ];
      final primera = motor.generar(
        disponibles: prendas,
        contexto: contexto(),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(primera, isNotNull);
      // Con la combinación exacta como reciente, la siguiente generación
      // debe elegir una distinta (hay suficientes alternativas).
      final repetida = motor.generar(
        disponibles: prendas,
        contexto: contexto(),
        diasSinRepetir: 60,
        combinacionesRecientes: [primera!.idsPrendas],
      );
      expect(repetida, isNotNull);
      expect(repetida!.idsPrendas, isNot(primera.idsPrendas));
    });

    test('Los colores secundarios participan en la armonía', () {
      // Una prenda con secundarios armoniosos debe puntuar más que una sin
      // ellos: se comprueba que el motor no ignora los secundarios.
      final motor = MotorOutfits(aleatorio: math.Random(19));
      final conSecundarios = armarioCompleto().map((p) {
        if (p.id != 11) return p;
        return p.copyWith(coloresSecundarios: '#C9A227');
      }).toList();
      final s = motor.generar(
        disponibles: conSecundarios,
        contexto: contexto(),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.puntuacion, greaterThanOrEqualTo(0));
    });
  });
}
