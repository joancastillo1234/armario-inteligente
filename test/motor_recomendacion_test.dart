import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/repositories/item_repository.dart';
import 'package:tevisto/domain/models/enums.dart';
import 'package:tevisto/domain/outfit/motor_recomendacion.dart';

void main() {
  group('Motor de recomendación de outfits', () {
    late MotorRecomendacion motor;
    late List<Prenda> prendasDisponibles;

    setUp(() {
      motor = MotorRecomendacion();

      prendasDisponibles = [
        Prenda(
          id: 1,
          nombre: 'Camiseta azul',
          categoria: Categoria.camisetas,
          subcategoria: 'manga corta',
          colorPrincipal: '#1A2A5E',
          coloresSecundarios: '',
          estaciones: Estacion.primavera.values.toSet(),
          tempMin: 15,
          tempMax: 28,
          estilo: Estilo.casual,
          formalidad: 1,
          material: 'Algodón',
          disponibilidad: Disponibilidad.disponible,
          fotoPath: null,
          thumbPath: null,
          fechaAlta: DateTime(2026, 1, 1),
          vecesUsado: 0,
          ultimoUso: null,
          manga: 'Corta',
          cuello: 'Redondo',
          corte: 'Recto',
          ajuste: 'Regular',
          longitud: 'A la cadera',
          cierre: 'Sin cierre',
          estampado: 'Liso',
          textura: 'Punto liso',
          detalles: '',
          usos: ['Casual', 'Paseo'],
          confianzaIA: 0.9,
          favorita: false,
          enDescarte: false,
        ),
        Prenda(
          id: 2,
          nombre: 'Pantalón vaquero',
          categoria: Categoria.pantalones,
          subcategoria: 'vaquero',
          colorPrincipal: '#1A2A5E',
          coloresSecundarios: '',
          estaciones: Estacion.primavera.values.toSet(),
          tempMin: 10,
          tempMax: 25,
          estilo: Estilo.casual,
          formalidad: 2,
          material: 'Denim',
          disponibilidad: Disponibilidad.disponible,
          fotoPath: null,
          thumbPath: null,
          fechaAlta: DateTime(2026, 1, 1),
          vecesUsado: 0,
          ultimoUso: null,
          manga: '',
          cuello: '',
          corte: 'Recto',
          ajuste: 'Regular',
          longitud: 'Al tobillo',
          cierre: 'Cremallera',
          estampado: 'Liso',
          textura: 'Denim',
          detalles: '',
          usos: ['Casual', 'Paseo'],
          confianzaIA: 0.9,
          favorita: false,
          enDescarte: false,
        ),
        Prenda(
          id: 3,
          nombre: 'Zapatos negros',
          categoria: Categoria.calzado,
          subcategoria: 'zapato',
          colorPrincipal: '#000000',
          coloresSecundarios: '',
          estaciones: Estacion.invierno.values.toSet(),
          tempMin: 5,
          tempMax: 20,
          estilo: Estilo.clasico,
          formalidad: 3,
          material: 'Cuero',
          disponibilidad: Disponibilidad.disponible,
          fotoPath: null,
          thumbPath: null,
          fechaAlta: DateTime(2026, 1, 1),
          vecesUsado: 0,
          ultimoUso: null,
          manga: '',
          cuello: '',
          corte: '',
          ajuste: '',
          longitud: '',
          cierre: 'Cremallera',
          estampado: 'Liso',
          textura: 'Cuero',
          detalles: '',
          usos: ['Oficina', 'Formal'],
          confianzaIA: 0.9,
          favorita: false,
          enDescarte: false,
        ),
        Prenda(
          id: 4,
          nombre: 'Reloj de cuero',
          categoria: Categoria.relojes,
          subcategoria: '',
          colorPrincipal: '#8B4513',
          coloresSecundarios: '',
          estaciones: Estacion.values.toSet(),
          tempMin: -10,
          tempMax: 45,
          estilo: Estilo.clasico,
          formalidad: 3,
          material: 'Cuero',
          disponibilidad: Disponibilidad.disponible,
          fotoPath: null,
          thumbPath: null,
          fechaAlta: DateTime(2026, 1, 1),
          vecesUsado: 0,
          ultimoUso: null,
          manga: '',
          cuello: '',
          corte: '',
          ajuste: '',
          longitud: '',
          cierre: '',
          estampado: 'Liso',
          textura: 'Cuero',
          detalles: '',
          usos: ['Casual', 'Oficina', 'Formal'],
          confianzaIA: 0.9,
          favorita: false,
          enDescarte: false,
        ),
        Prenda(
          id: 5,
          nombre: 'Cinturón negro',
          categoria: Categoria.cinturones,
          subcategoria: '',
          colorPrincipal: '#000000',
          coloresSecundarios: '',
          estaciones: Estacion.values.toSet(),
          tempMin: -10,
          tempMax: 45,
          estilo: Estilo.clasico,
          formalidad: 3,
          material: 'Cuero',
          disponibilidad: Disponibilidad.disponible,
          fotoPath: null,
          thumbPath: null,
          fechaAlta: DateTime(2026, 1, 1),
          vecesUsado: 0,
          ultimoUso: null,
          manga: '',
          cuello: '',
          corte: '',
          ajuste: '',
          longitud: '',
          cierre: '',
          estampado: 'Liso',
          textura: 'Cuero',
          detalles: '',
          usos: ['Casual', 'Oficina', 'Formal'],
          confianzaIA: 0.9,
          favorita: false,
          enDescarte: false,
        ),
      ];
    });

    test('Genera outfit completo con prendas básicas', () {
      final contexto = ContextoDia(
        fecha: DateTime(2026, 6, 15),
        tempActual: 22,
        tempMin: 18,
        tempMax: 26,
        sensacion: 22,
        probLluvia: 20,
        viento: 8,
        ocasion: Ocasion.normal,
      );

      final sugerido = motor.generar(
        disponibles: prendasDisponibles,
        contexto: contexto,
        diasSinRepetir: 60,
        combinacionesRecientes: [],
      );

      expect(sugerido, isNotNull);
      expect(sugerido.porRol.containsKey(Rol.parteSuperior), isTrue);
      expect(sugerido.porRol.containsKey(Rol.parteInferior), isTrue);
      expect(sugerido.porRol.containsKey(Rol.calzado), isTrue);
      expect(sugerido.porRol.containsKey(Rol.reloj), isTrue);
      expect(sugerido.porRol.containsKey(Rol.cinturon), isTrue);
    });

    test('No genera outfit sin prendas suficientes', () {
      final contexto = ContextoDia(
        fecha: DateTime(2026, 6, 15),
        tempActual: 22,
        tempMin: 18,
        tempMax: 26,
        sensacion: 22,
        probLluvia: 20,
        viento: 8,
        ocasion: Ocasion.normal,
      );

      final sugerido = motor.generar(
        disponibles: prendasDisponibles.take(2).toList(),
        contexto: contexto,
        diasSinRepetir: 60,
        combinacionesRecientes: [],
      );

      expect(sugerido, isNull);
    });

    test('Abrigo obligatorio en frío', () {
      final abrigo = Prenda(
        id: 6,
        nombre: 'Abrigo de lana',
        categoria: Categoria.abrigos,
        subcategoria: '',
        colorPrincipal: '#000000',
        coloresSecundarios: '',
        estaciones: Estacion.invierno.values.toSet(),
        tempMin: -5,
        tempMax: 10,
        estilo: Estilo.clasico,
        formalidad: 4,
        material: 'Lana',
        disponibilidad: Disponibilidad.disponible,
        fotoPath: null,
        thumbPath: null,
        fechaAlta: DateTime(2026, 1, 1),
        vecesUsado: 0,
        ultimoUso: null,
        manga: 'Larga',
        cuello: 'Solapa',
        corte: 'Recto',
        ajuste: 'Regular',
        longitud: 'Al tobillo',
        cierre: 'Botones',
        estampado: 'Liso',
        textura: 'Lana',
        detalles: '',
        usos: ['Oficina', 'Formal'],
        confianzaIA: 0.9,
        favorita: false,
        enDescarte: false,
      );

      final contextoFrio = ContextoDia(
        fecha: DateTime(2026, 1, 15),
        tempActual: 5,
        tempMin: 2,
        tempMax: 8,
        sensacion: 3,
        probLluvia: 20,
        viento: 8,
        ocasion: Ocasion.normal,
      );

      final sugerido = motor.generar(
        disponibles: [...prendasDisponibles, abrigo],
        contexto: contextoFrio,
        diasSinRepetir: 60,
        combinacionesRecientes: [],
      );

      expect(sugerido, isNotNull);
      expect(sugerido.porRol.containsKey(Rol.abrigo), isTrue);
    });

    test('Reloj no se duplica en múltiples generaciones', () {
      final contexto = ContextoDia(
        fecha: DateTime(2026, 6, 15),
        tempActual: 22,
        tempMin: 18,
        tempMax: 26,
        sensacion: 22,
        probLluvia: 20,
        viento: 8,
        ocasion: Ocasion.normal,
      );

      final sugerido1 = motor.generar(
        disponibles: prendasDisponibles,
        contexto: contexto,
        diasSinRepetir: 60,
        combinacionesRecientes: [],
      );
      final sugerido2 = motor.generar(
        disponibles: prendasDisponibles,
        contexto: contexto,
        diasSinRepetir: 60,
        combinacionesRecientes: [sugerido1!.idsPrendas],
      );

      expect(sugerido1.porRol[Rol.reloj]?.first.id,
          sugerido2.porRol[Rol.reloj]?.first.id);
    });
  });
}