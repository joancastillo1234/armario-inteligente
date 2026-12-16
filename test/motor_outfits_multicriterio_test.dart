import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/domain/models/enums.dart';
import 'package:tevisto/domain/outfit/motor_outfits.dart';

Prenda p({
  required int id,
  required String nombre,
  required Categoria categoria,
  String subcategoria = '',
  required String color,
  Set<Estacion> estaciones = const {},
  double? tempMin = -10,
  double? tempMax = 40,
  Estilo estilo = Estilo.casual,
  int formalidad = 3,
  String? material,
  String? cuello,
  String? cierre,
  int? nivelCapa,
  String? rolEstructural,
  String? estructura,
  int? aislamiento,
  String? solapa,
  String? modoUso,
  Disponibilidad disponibilidad = Disponibilidad.disponible,
  bool favorita = false,
  bool enDescarte = false,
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
    nivelCapa: nivelCapa,
    rolEstructural: rolEstructural,
    estructura: estructura,
    aislamiento: aislamiento,
    solapa: solapa,
    modoUso: modoUso,
    disponibilidad: disponibilidad,
    favorita: favorita,
    enDescarte: enDescarte,
    fotoPath: null,
    thumbPath: null,
    fechaAlta: DateTime(2026, 1, 1),
    vecesUsado: vecesUsado,
    ultimoUso: ultimoUso,
  );
}

ContextoDia ctx({
  double temp = 15,
  double? min,
  double? max,
  int lluvia = 10,
  double viento = 10,
  double? sensacion,
  Ocasion ocasion = Ocasion.normal,
  double humedad = 50,
}) =>
    ContextoDia(
      fecha: DateTime(2026, 11, 29, 10),
      tempActual: temp,
      tempMin: min ?? temp - 4,
      tempMax: max ?? temp + 4,
      sensacion: sensacion ?? temp,
      probLluvia: lluvia,
      viento: viento,
      ocasion: ocasion,
      humedad: humedad,
    );

List<Prenda> base({
  bool conCamisa = true,
  bool conCamiseta = true,
  bool conJersey = false,
  bool conBlazer = false,
  bool conAbrigo = false,
  bool conWatch = true,
  bool conBelt = true,
}) =>
    [
      if (conCamiseta)
        p(
          id: 1,
          nombre: 'Camiseta blanca',
          categoria: Categoria.camisetas,
          color: '#FAFAFA',
          material: 'Algodón',
          formalidad: 3,
        ),
      if (conCamisa)
        p(
          id: 2,
          nombre: 'Camisa blanca',
          categoria: Categoria.camisas,
          color: '#F7F6F2',
          material: 'Algodón',
          cuello: 'Camisa',
          formalidad: 3,
        ),
      if (conJersey)
        p(
          id: 3,
          nombre: 'Jersey azul marino',
          categoria: Categoria.jerseys,
          color: '#1B2A4A',
          material: 'Lana',
          cuello: 'Redondo',
          formalidad: 3,
        ),
      if (conBlazer)
        p(
          id: 4,
          nombre: 'Blazer azul marino',
          categoria: Categoria.chaquetas,
          color: '#1B2A4A',
          material: 'Lana',
          formalidad: 3,
          nivelCapa: 3,
          rolEstructural: 'blazer',
          estructura: 'estructurada',
          aislamiento: 1,
          solapa: 'si',
          modoUso: 'ambas',
        ),
      if (conAbrigo)
        p(
          id: 5,
          nombre: 'Abrigo camel',
          categoria: Categoria.abrigos,
          color: '#C09A62',
          material: 'Lana',
          formalidad: 3,
          nivelCapa: 4,
          rolEstructural: 'abrigo',
          estructura: 'estructurada',
          aislamiento: 4,
          solapa: 'si',
          modoUso: 'ambas',
        ),
      p(
        id: 6,
        nombre: 'Pantalón gris',
        categoria: Categoria.pantalones,
        color: '#616161',
        material: 'Algodón',
        formalidad: 3,
      ),
      p(
        id: 7,
        nombre: 'Zapatos marrones',
        categoria: Categoria.calzado,
        subcategoria: 'zapatos de vestir',
        color: '#6D4C2F',
        material: 'Cuero',
        formalidad: 3,
      ),
      if (conWatch)
        p(
          id: 8,
          nombre: 'Reloj de acero',
          categoria: Categoria.relojes,
          color: '#C0C0C0',
          material: 'Acero',
          estilo: Estilo.clasico,
          formalidad: 3,
        ),
      if (conBelt)
        p(
          id: 9,
          nombre: 'Cinturón marrón',
          categoria: Categoria.cinturones,
          color: '#6D4C2F',
          material: 'Cuero',
          formalidad: 3,
        ),
    ];

void main() {
  test('Nunca acumula dos cuellos estructurados visibles', () {
    final motor = MotorOutfits();
    final jerseyVuelto = p(
      id: 20,
      nombre: 'Jersey de lana',
      categoria: Categoria.jerseys,
      color: '#3A3A3A',
      material: 'Lana',
      cuello: 'Vuelto',
      nivelCapa: 2,
      rolEstructural: 'jersey',
      formalidad: 3,
    );
    final jerseyRedondo = p(
      id: 21,
      nombre: 'Jersey redondo',
      categoria: Categoria.jerseys,
      color: '#1B2A4A',
      material: 'Lana',
      cuello: 'Redondo',
      formalidad: 3,
    );
    final prendas = [
      ...base(conCamisa: true, conCamiseta: false),
      jerseyVuelto,
      jerseyRedondo,
    ];
    final s = motor.generar(
      disponibles: prendas,
      contexto: ctx(temp: 12),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    final ids = s!.idsPrendas;
    // Camisa + jersey de cuello vuelto = dos cuellos estructurados: prohibido.
    expect(ids.contains(2) && ids.contains(20), isFalse);
    // La alternativa válida (camisa + jersey redondo) es la elegida.
    expect(ids, containsAll({2, 21}));
  });

  test('Permite camisa bajo jersey de cuello redondo', () {
    final motor = MotorOutfits();
    final s = motor.generar(
      disponibles: base(conCamisa: true, conCamiseta: false, conJersey: true),
      contexto: ctx(temp: 12),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    final nombreSuperiores = s!.porRol[Rol.parteSuperior]!.map((e) => e.nombre).toList();
    expect(nombreSuperiores, containsAll(['Camisa blanca', 'Jersey azul marino']));
    expect(nombreSuperiores.first, 'Camisa blanca',
        reason: 'La camisa va debajo del jersey');
  });

  test('Permite camisa bajo blazer compatible', () {
    final motor = MotorOutfits();
    final s = motor.generar(
      disponibles: base(
        conCamisa: true,
        conCamiseta: false,
        conBlazer: true,
        conAbrigo: false,
      ),
      contexto: ctx(temp: 15),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    expect(s!.porRol[Rol.parteSuperior]!.map((e) => e.nombre),
        contains('Camisa blanca'));
    expect(s.porRol[Rol.abrigo]!.map((e) => e.nombre),
        contains('Blazer azul marino'));
  });

  test('Rechaza dos prendas exteriores con la misma función', () {
    final motor = MotorOutfits();
    final cazadoraA = p(
      id: 30,
      nombre: 'Cazadora vaquera',
      categoria: Categoria.chaquetas,
      color: '#1B2A4A',
      material: 'Denim',
      nivelCapa: 3,
      rolEstructural: 'cazadora',
      modoUso: 'ambas',
      formalidad: 3,
    );
    final cazadoraB = p(
      id: 31,
      nombre: 'Cazadora bomber',
      categoria: Categoria.chaquetas,
      color: '#121212',
      material: 'Técnico',
      nivelCapa: 4,
      rolEstructural: 'cazadora',
      modoUso: 'ambas',
      formalidad: 3,
    );
    final s = motor.generar(
      disponibles: [
        ...base(conCamisa: true, conCamiseta: false),
        cazadoraA,
        cazadoraB,
      ],
      contexto: ctx(temp: 8),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    final ids = s!.idsPrendas;
    expect(ids.contains(30) && ids.contains(31), isFalse);
    expect(s.porRol[Rol.abrigo]!.length, lessThanOrEqualTo(1));
  });

  test('Rechaza formalidad con diferencia mayor de 1 entre prendas principales',
      () {
    final motor = MotorOutfits();
    final camisa = p(
      id: 40,
      nombre: 'Camisa formal',
      categoria: Categoria.camisas,
      color: '#FAFAFA',
      formalidad: 4,
      cuello: 'Camisa',
    );
    final pants = p(
      id: 41,
      nombre: 'Pantalón informal',
      categoria: Categoria.pantalones,
      color: '#616161',
      formalidad: 2,
    );
    final shoes = p(
      id: 42,
      nombre: 'Zapatillas',
      categoria: Categoria.calzado,
      color: '#FAFAFA',
      formalidad: 2,
    );
    final watch = p(
      id: 43,
      nombre: 'Reloj de acero',
      categoria: Categoria.relojes,
      color: '#C0C0C0',
      material: 'Acero',
      estilo: Estilo.clasico,
      formalidad: 3,
    );
    final sinValido = motor.generar(
      disponibles: [camisa, pants, shoes, watch],
      contexto: ctx(temp: 15),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
      evitar: const {},
    );
    expect(sinValido, isNull,
        reason: '4 frente a 2 es una diferencia de 2 y no es válido');

    // Con un pantalón y calzado de formalidad 3 sí hay combinación válida.
    final pantsOk = pants.copyWith(formalidad: 3);
    final shoesOk = shoes.copyWith(formalidad: 3);
    final conValido = motor.generar(
      disponibles: [camisa, pantsOk, shoesOk, watch],
      contexto: ctx(temp: 15),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(conValido, isNotNull);
    expect(conValido!.completo, isFalse,
        reason: 'Falta cinturón en modo normal con pantalón');
    expect(conValido.porRol[Rol.parteInferior]!.first.formalidad, 3);
  });

  test('Reglas térmicas en 9/10/14/15/17/18/24/25/26 °C', () {
    final motor = MotorOutfits();
    final prendas = base(
      conCamisa: true,
      conCamiseta: true,
      conJersey: true,
      conBlazer: true,
      conAbrigo: true,
    );

    ConjuntoSugerido generar(double t) => motor.generar(
          disponibles: prendas,
          contexto: ctx(temp: t),
          diasSinRepetir: 60,
          combinacionesRecientes: const [],
        )!;

    // 9 °C: frío → abrigo Nivel4 obligatorio (y capa intermedia disponible).
    final s9 = generar(9);
    expect(s9, isNotNull);
    expect(s9.idsPrendas, contains(5), reason: '9 °C exige abrigo Nivel4');
    if (s9.idsPrendas.contains(3)) {
      // La capa intermedia va por debajo del abrigo.
      expect(s9.porRol[Rol.parteSuperior]!.map((e) => e.id), contains(3));
    }

    // 10, 14, 15, 17 °C: fresco → sin abrigo (no justificado) y con capa
    // base + capa ligera (jersey o blazer).
    for (final t in [10.0, 14.0, 15.0, 17.0]) {
      final s = generar(t);
      expect(s.idsPrendas.contains(5), isFalse,
          reason: '$t °C no debe forzar abrigo por defecto');
      expect(
        s.idsPrendas.contains(3) || s.idsPrendas.contains(4),
        isTrue,
        reason: '$t °C requiere una capa ligera además de la base',
      );
      expect(
        s.porRol.values
            .expand((l) => l)
            .any((e) =>
                e.categoria == Categoria.camisetas ||
                e.categoria == Categoria.camisas),
        isTrue,
        reason: '$t °C necesita capa base',
      );
    }

    // 18 y 24 °C: templado → sin jersey (Nivel2) ni abrigo (Nivel4).
    for (final t in [18.0, 24.0]) {
      final s = generar(t);
      expect(s.idsPrendas.contains(5), isFalse, reason: '$t °C sin abrigo');
      expect(s.idsPrendas.contains(3), isFalse, reason: '$t °C sin jersey');
      expect(
        s.porRol.values
            .expand((l) => l)
            .any((e) =>
                e.categoria == Categoria.camisetas ||
                e.categoria == Categoria.camisas),
        isTrue,
      );
    }

    // 25 y 26 °C: calor → solo capa base Nivel1 transpirable.
    for (final t in [25.0, 26.0]) {
      final s = generar(t);
      final ids = s.idsPrendas;
      expect(ids.contains(5), isFalse, reason: '$t °C sin abrigo');
      expect(ids.contains(4), isFalse, reason: '$t °C sin chaqueta');
      expect(ids.contains(3), isFalse, reason: '$t °C sin jersey');
      expect(
        s.porRol.values
            .expand((l) => l)
            .any((e) =>
                e.categoria == Categoria.camisetas ||
                e.categoria == Categoria.camisas),
        isTrue,
      );
    }

    // Umbrales configurables: al subir el umbral de frío a 20 °C, 15 °C pasa
    // a ser banda fría y exige abrigo.
    final otro = MotorOutfits(
      umbrales: const UmbralesTermicos(frioExtremo: 20, fresco: 24, calor: 28),
    );
    final s15 = otro.generar(
      disponibles: prendas,
      contexto: ctx(temp: 15),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s15, isNotNull);
    expect(s15!.idsPrendas, contains(5));
  });

  test('Respeta lluvia: sin sandalias, sin ante/serraje y sin prendas en lavado',
      () {
    final motor = MotorOutfits();
    final sandalias = p(
      id: 50,
      nombre: 'Sandalias',
      categoria: Categoria.calzado,
      subcategoria: 'sandalias',
      color: '#6D4C2F',
      material: 'Cuero',
    );
    final zapatosAnte = p(
      id: 51,
      nombre: 'Zapatos de ante',
      categoria: Categoria.calzado,
      subcategoria: 'zapatos de vestir',
      color: '#6D4C2F',
      material: 'Ante',
    );
    final botas = p(
      id: 52,
      nombre: 'Botas de cuero',
      categoria: Categoria.calzado,
      subcategoria: 'botas',
      color: '#121212',
      material: 'Cuero',
    );
    final camisaLavada = p(
      id: 53,
      nombre: 'Camisa en lavado',
      categoria: Categoria.camisas,
      color: '#FAFAFA',
      material: 'Algodón',
      disponibilidad: Disponibilidad.lavandose,
    );
    final camisaDescarte = p(
      id: 54,
      nombre: 'Camisa descartada',
      categoria: Categoria.camisas,
      color: '#FAFAFA',
      material: 'Algodón',
      enDescarte: true,
    );
    final s = motor.generar(
      disponibles: [
        ...base(conCamisa: true, conCamiseta: false, conBelt: false),
        sandalias,
        zapatosAnte,
        botas,
        camisaLavada,
        camisaDescarte,
      ],
      contexto: ctx(temp: 15, lluvia: 85),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    final ids = s!.idsPrendas;
    expect(ids.contains(50), isFalse, reason: 'sandalias con lluvia');
    expect(ids.contains(51), isFalse, reason: 'ante con lluvia');
    expect(ids.contains(53), isFalse, reason: 'ropa en lavado');
    expect(ids.contains(54), isFalse, reason: 'ropa en descarte');
    expect(ids, contains(52), reason: 'las botas son la opción válida');
  });

  test('Respeta el viento fuerte: exige capa exterior cuando hay viento',
      () {
    final motor = MotorOutfits();
    final s = motor.generar(
      disponibles: base(
        conCamisa: true,
        conCamiseta: false,
        conJersey: true,
        conBlazer: true,
        conAbrigo: true,
      ),
      contexto: ctx(temp: 15, viento: 45),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    expect(s!.porRol[Rol.abrigo], isNotEmpty,
        reason: 'Con viento fuerte y 15 °C hace falta exterior');
  });

  test('Prendas en lavado o no disponibles nunca se usan y sin base devuelve null',
      () {
    final motor = MotorOutfits();
    final soloLavada = p(
      id: 60,
      nombre: 'Camisa lavándose',
      categoria: Categoria.camisas,
      color: '#FAFAFA',
      material: 'Algodón',
      disponibilidad: Disponibilidad.lavandose,
    );
    final sinBase = motor.generar(
      disponibles: [
        soloLavada,
        p(
          id: 61,
          nombre: 'Pantalón',
          categoria: Categoria.pantalones,
          color: '#616161',
        ),
        p(
          id: 62,
          nombre: 'Zapatos',
          categoria: Categoria.calzado,
          color: '#121212',
          material: 'Cuero',
        ),
        p(
          id: 63,
          nombre: 'Reloj de acero',
          categoria: Categoria.relojes,
          color: '#C0C0C0',
          material: 'Acero',
          estilo: Estilo.clasico,
        ),
      ],
      contexto: ctx(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(sinBase, isNull);
    final diag = motor.diagnosticarArmario(
      disponibles: [
        soloLavada,
        p(
          id: 61,
          nombre: 'Pantalón',
          categoria: Categoria.pantalones,
          color: '#616161',
        ),
      ],
      contexto: ctx(temp: 18),
    );
    expect(diag.map((r) => r.clave), contains('parteSuperior'));
    expect(diag.map((r) => r.clave), contains('calzado'));
  });

  group('Accesorios: reloj, cinturón y calzado', () {
    List<Prenda> zapateria() => [
          p(
            id: 70,
            nombre: 'Zapatos negros',
            categoria: Categoria.calzado,
            subcategoria: 'zapatos de vestir',
            color: '#121212',
            material: 'Cuero',
            formalidad: 3,
          ),
          p(
            id: 71,
            nombre: 'Zapatos marrones',
            categoria: Categoria.calzado,
            subcategoria: 'zapatos de vestir',
            color: '#6D4C2F',
            material: 'Cuero',
            formalidad: 3,
          ),
          p(
            id: 72,
            nombre: 'Cinturón negro',
            categoria: Categoria.cinturones,
            color: '#121212',
            material: 'Cuero',
            formalidad: 3,
          ),
          p(
            id: 73,
            nombre: 'Cinturón marrón',
            categoria: Categoria.cinturones,
            color: '#6D4C2F',
            material: 'Cuero',
            formalidad: 3,
          ),
        ];

    test('Reloj de piel negra prioriza zapatos y cinturón negros', () {
      final motor = MotorOutfits();
      final reloj = p(
        id: 74,
        nombre: 'Reloj de piel negra',
        categoria: Categoria.relojes,
        color: '#121212',
        material: 'Piel',
        estilo: Estilo.clasico,
        formalidad: 3,
      );
      final s = motor.generar(
        disponibles: [
          ...base(conCamisa: true, conCamiseta: false, conBelt: false),
          ...zapateria(),
          reloj,
        ],
        contexto: ctx(temp: 18),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.porRol[Rol.calzado]!.first.nombre, 'Zapatos negros');
      expect(s.porRol[Rol.cinturon]!.first.nombre, 'Cinturón negro');
      expect(s.porRol[Rol.reloj]!.first.nombre, 'Reloj de piel negra');
    });

    test('Reloj de piel marrón prioriza zapatos y cinturón marrones', () {
      final motor = MotorOutfits();
      final reloj = p(
        id: 75,
        nombre: 'Reloj de piel marrón',
        categoria: Categoria.relojes,
        color: '#6D4C2F',
        material: 'Piel',
        estilo: Estilo.clasico,
        formalidad: 3,
      );
      final s = motor.generar(
        disponibles: [
          ...base(conCamisa: true, conCamiseta: false, conBelt: false),
          ...zapateria(),
          reloj,
        ],
        contexto: ctx(temp: 18),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.porRol[Rol.calzado]!.first.nombre, 'Zapatos marrones');
      expect(s.porRol[Rol.cinturon]!.first.nombre, 'Cinturón marrón');
    });

    test('Reloj de acero o gamuza gris admite zapatos negros y marrones', () {
      for (final (nombre, material, color) in [
        ('Reloj de acero', 'Acero', '#C0C0C0'),
        ('Reloj de gamuza gris', 'Ante', '#6E6E6E'),
      ]) {
        for (final idZapato in [70, 71]) {
          final motor = MotorOutfits();
          final reloj = p(
            id: 76,
            nombre: nombre,
            categoria: Categoria.relojes,
            color: color,
            material: material,
            estilo: Estilo.clasico,
            formalidad: 3,
          );
          final zapatos = zapateria();
          final s = motor.generar(
            disponibles: [
              ...base(conCamisa: true, conCamiseta: false, conBelt: false)
                  .where((e) => e.categoria != Categoria.calzado),
              // Solo un par de zapatos para forzar la pareja.
              zapatos.firstWhere((e) => e.id == idZapato),
              ...zapatos.where((e) => e.id == 72 || e.id == 73),
              reloj,
            ],
            contexto: ctx(temp: 18),
            diasSinRepetir: 60,
            combinacionesRecientes: const [],
          );
          expect(s, isNotNull, reason: '$nombre con zapato $idZapato');
          expect(s!.porRol[Rol.reloj], isNotEmpty,
              reason: '$nombre debe ser válido con zapato $idZapato');
          final nombreZapato = zapatos
              .firstWhere((e) => e.id == idZapato)
              .nombre;
          expect(s.porRol[Rol.calzado]!.first.nombre, nombreZapato);
          final nombreCinturon = idZapato == 70
              ? 'Cinturón negro'
              : 'Cinturón marrón';
          expect(s.porRol[Rol.cinturon]!.first.nombre, nombreCinturon);
        }
      }
    });

    test('Nunca coloca cinturón incompatible con el calzado', () {
      final motor = MotorOutfits();
      final s = motor.generar(
        disponibles: [
          ...base(conCamisa: true, conCamiseta: false, conBelt: false),
          zapateria().firstWhere((e) => e.id == 71), // marrones
          zapateria().firstWhere((e) => e.id == 72), // cinturón negro
        ],
        contexto: ctx(temp: 18),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull);
      expect(s!.porRol.containsKey(Rol.cinturon), isFalse);
      expect(s.pendientes.map((r) => r.clave), contains('cinturon'));
    });
  });

  test('Evita repetir la combinación mostrada hoy si hay alternativa', () {
    final motor = MotorOutfits();
    final camisaAzul = p(
      id: 80,
      nombre: 'Camisa azul',
      categoria: Categoria.camisas,
      color: '#2F5F9E',
      material: 'Algodón',
      cuello: 'Camisa',
    );
    final prendas = [
      ...base(conCamisa: true, conCamiseta: false),
      camisaAzul,
    ];
    final primera = motor.generar(
      disponibles: prendas,
      contexto: ctx(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    )!;
    final segunda = motor.generar(
      disponibles: prendas,
      contexto: ctx(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
      evitar: {primera.idsPrendas},
    )!;
    expect(segunda.idsPrendas, isNot(primera.idsPrendas));
    expect(segunda.repeticionParcial, isFalse);
  });

  test('La rotación no sacrifica la coherencia cromática', () {
    final motor = MotorOutfits();
    final blancaUsada = p(
      id: 90,
      nombre: 'Camiseta blanca',
      categoria: Categoria.camisetas,
      color: '#FAFAFA',
      material: 'Algodón',
      favorita: false,
      vecesUsado: 10,
      ultimoUso: DateTime(2026, 11, 28),
    );
    final verdeSinEstrenar = p(
      id: 91,
      nombre: 'Camiseta verde viva',
      categoria: Categoria.camisetas,
      color: '#00C853',
      material: 'Algodón',
      vecesUsado: 0,
    );
    final pantsRojo = p(
      id: 92,
      nombre: 'Pantalón rojo',
      categoria: Categoria.pantalones,
      color: '#D32F2F',
      material: 'Algodón',
    );
    final zapatosGris = p(
      id: 93,
      nombre: 'Zapatillas grises',
      categoria: Categoria.calzado,
      color: '#9E9E9E',
      material: 'Cuero',
      formalidad: 2,
    );
    final prendas = [
      blancaUsada.copyWith(formalidad: 2),
      verdeSinEstrenar.copyWith(formalidad: 2),
      pantsRojo.copyWith(formalidad: 2),
      zapatosGris,
      p(
        id: 94,
        nombre: 'Reloj de acero',
        categoria: Categoria.relojes,
        color: '#C0C0C0',
        material: 'Acero',
        estilo: Estilo.clasico,
        formalidad: 2,
      ),
      p(
        id: 95,
        nombre: 'Cinturón gris',
        categoria: Categoria.cinturones,
        color: '#616161',
        material: 'Cuero',
        formalidad: 2,
      ),
    ];
    final s = motor.generar(
      disponibles: prendas,
      contexto: ctx(temp: 18),
      diasSinRepetir: 60,
      combinacionesRecientes: const [],
    );
    expect(s, isNotNull);
    // Aunque la blanca esté muy usada (peor rotación), el verde vivo con
    // pantalón rojo choca más de lo que compensa la rotación.
    expect(s!.porRol[Rol.parteSuperior]!.first.nombre, 'Camiseta blanca');
  });

  test('Un día de lluvia y viento no elige prendas de ante ni sandalias', () {
    final motor = MotorOutfits();
    final prendas = [
      ...base(
        conCamisa: true,
        conCamiseta: false,
        conJersey: true,
        conBlazer: true,
        conAbrigo: true,
      ),
      p(
        id: 100,
        nombre: 'Zapatillas de ante',
        categoria: Categoria.calzado,
        color: '#6D4C2F',
        material: 'Ante',
      ),
    ];
    for (final ocasion in Ocasion.values) {
      final s = motor.generar(
        disponibles: prendas,
        contexto: ctx(temp: 14, lluvia: 80, viento: 40, ocasion: ocasion),
        diasSinRepetir: 60,
        combinacionesRecientes: const [],
      );
      expect(s, isNotNull, reason: 'ocasión $ocasion');
      final nombres = s!.todas.map((e) => e.nombre).toList();
      expect(nombres, isNot(contains('Zapatillas de ante')));
    }
  });
}
