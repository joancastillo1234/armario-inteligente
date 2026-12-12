import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/repositories/avatar_repository.dart';
import 'package:tevisto/domain/avatar/medidas.dart';
import 'package:tevisto/domain/models/enums.dart';

void main() {
  group('MotorTallas — prendas superiores', () {
    const motor = MotorTallas();

    test('Sin pecho no inventa: confianza mínima y aviso', () {
      final rec = motor.recomendarSuperior(
          const MedidasCorporales(altura: 178));
      expect(rec, isNotNull);
      expect(rec!.confianza, lessThan(0.2));
      expect(
          rec.explicaciones.first.toLowerCase().contains('no puedo estimar'),
          isTrue);
    });

    test('Pecho 100 regular → L con explicación del margen', () {
      final rec = motor.recomendarSuperior(
        const MedidasCorporales(altura: 178, pecho: 100),
      );
      // 100 + 4 (regular) = 104 → rango L.
      expect(rec!.talla, 'L');
      expect(rec.confianza, greaterThan(0.6));
      expect(rec.explicaciones.first.contains('104'), isTrue);
      expect(rec.explicaciones.first.contains('4'), isTrue);
    });

    test('Pecho en el borde sube talla alternativa', () {
      // 117 + 4 = 121 → XXL (118-130), lejos del borde; con 113+4=117
      // (XL, a 1 del límite) sale la alternativa XXL.
      final rec = motor.recomendarSuperior(
        const MedidasCorporales(altura: 178, pecho: 113),
      );
      expect(rec!.talla, 'XL');
      expect(rec.tallaAlternativa, 'XXL');
    });

    test('Corte ajustado y oversize cambian el margen aplicado', () {
      final ajustada = motor.recomendarSuperior(
        const MedidasCorporales(altura: 178, pecho: 96),
        corte: 'ajustado',
      );
      final oversize = motor.recomendarSuperior(
        const MedidasCorporales(altura: 178, pecho: 96),
        corte: 'oversize',
      );
      // 96 + 0 = 96 → M; 96 + 10 = 106 → L.
      expect(ajustada!.talla, 'M');
      expect(ajustada.explicaciones.first.contains('96'), isTrue);
      expect(oversize!.talla, 'L');
      expect(oversize.explicaciones.first.contains('106'), isTrue);
    });
  });

  group('MotorTallas — pantalones', () {
    const motor = MotorTallas();

    test('Sin cintura no inventa', () {
      final rec = motor.recomendarPantalon(
          const MedidasCorporales(altura: 170));
      expect(rec!.confianza, lessThan(0.2));
    });

    test('Cintura 84 cm → talla 34-36 con alternativa explicada', () {
      final rec = motor.recomendarPantalon(
        const MedidasCorporales(altura: 175, cintura: 84),
      );
      // 84 cm ≈ 33.07" → par redondeado 34; ajuste -0.93 < -0.75 → alternativa 32.
      expect(rec!.talla, '34');
      expect(rec.tallaAlternativa, '32');
      expect(rec.explicaciones.any((e) => e.contains('33.1')), isTrue);
    });

    test('Cintura 82 cm → talla 32', () {
      final rec = motor.recomendarPantalon(
        const MedidasCorporales(altura: 175, cintura: 82),
      );
      // 82 cm ≈ 32.28" → /2 = 16.14 → 16 → talla 32.
      expect(rec!.talla, '32');
    });
  });

  group('Persistencia del avatar', () {
    late AppDatabase db;
    late AvatarRepository repo;

    setUp(() {
      db = AppDatabase.paraPruebas(NativeDatabase.memory());
      repo = AvatarRepository(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('Sin avatar: obtener devuelve null', () async {
      expect(await repo.obtener(), isNull);
    });

    test('Guardar y recuperar conserva medidas y orígenes', () async {
      await repo.guardar(
        const MedidasCorporales(
            altura: 178, pecho: 100, cintura: 84, hombros: 45),
        {
          'altura': OrigenMedida.usuario,
          'pecho': OrigenMedida.estimada,
          'cintura': OrigenMedida.usuario,
          'hombros': OrigenMedida.usuario,
        },
        true,
      );
      final avatar = await repo.obtener();
      expect(avatar, isNotNull);
      final m = repo.aMedidas(avatar!.avatar);
      expect(m.altura, 178);
      expect(m.pecho, 100);
      expect(m.cintura, 84);
      expect(avatar.origenes['altura'], OrigenMedida.usuario);
      expect(avatar.origenes['pecho'], OrigenMedida.estimada);
      // (0.6 + 1.0 + 1.0) / 3 medidas estimables ≈ 0.87.
      expect(avatar.confiarMediaEntre(0.7, 1.0), isTrue);
    });

    test('Guardar de nuevo SUSTITUYE (avatar único)', () async {
      await repo.guardar(
        const MedidasCorporales(altura: 178),
        {'altura': OrigenMedida.usuario},
        true,
      );
      await repo.guardar(
        const MedidasCorporales(altura: 182, cintura: 88),
        {'altura': OrigenMedida.usuario, 'cintura': OrigenMedida.usuario},
        true,
      );
      final avatar = await repo.obtener();
      expect(repo.aMedidas(avatar!.avatar).altura, 182);
      expect(repo.aMedidas(avatar.avatar).pecho, isNull);
      final filas = await db.select(db.avatares).get();
      expect(filas.length, 1);
    });

    test('Eliminar borra todo', () async {
      await repo.guardar(
        const MedidasCorporales(altura: 178, pecho: 100),
        {'altura': OrigenMedida.usuario},
        true,
      );
      await repo.eliminar();
      expect(await repo.obtener(), isNull);
    });

    test('Una base nueva nace en v4 con la tabla de avatares vacía y '
        'sin afectar a las prendas', () async {
      await db
          .into(db.items)
          .insert(ItemsCompanion.insert(
              nombre: 'Prenda',
              categoria: Categoria.camisetas,
              colorPrincipal: '#111111'));
      final prendas = await db.select(db.items).get();
      expect(prendas, isNotEmpty);
      expect(db.schemaVersion, 4);
      final avatares = await db.select(db.avatares).get();
      expect(avatares, isEmpty);
    });
  });
}

extension on AvatarConConfianza {
  bool confiarMediaEntre(double min, double max) =>
      confianzaMedia >= min && confianzaMedia <= max;
}
