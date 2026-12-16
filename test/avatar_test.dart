import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/repositories/avatar_repository.dart';
import 'package:tevisto/domain/avatar/ajuste_talla.dart';
import 'package:tevisto/domain/avatar/composicion_probador.dart';
import 'package:tevisto/domain/avatar/medidas.dart';
import 'package:tevisto/domain/avatar/pose_foto.dart';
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

    test('Una base nueva nace en v5 con las tablas de avatar vacías y '
        'sin afectar a las prendas', () async {
      await db
          .into(db.items)
          .insert(ItemsCompanion.insert(
              nombre: 'Prenda',
              categoria: Categoria.camisetas,
              colorPrincipal: '#111111'));
      final prendas = await db.select(db.items).get();
      expect(prendas, isNotEmpty);
      expect(db.schemaVersion, greaterThanOrEqualTo(5));
      expect(await db.select(db.avatares).get(), isEmpty);
      expect(await db.select(db.avatarFotos).get(), isEmpty);
    });

    test('Editar medidas CONSERVA las fotos del cuerpo', () async {
      await repo.guardar(
        const MedidasCorporales(altura: 178),
        {'altura': OrigenMedida.usuario},
        true,
      );
      await repo.guardarFoto('frontal', '/tmp/foto_frontal.jpg');
      await repo.guardar(
        const MedidasCorporales(altura: 180, pecho: 100),
        {'altura': OrigenMedida.usuario, 'pecho': OrigenMedida.usuario},
        true,
      );
      final avatar = await repo.obtener();
      expect(avatar!.tieneFotos, isTrue);
      expect(avatar.fotoDe('frontal')!.fotoPath, '/tmp/foto_frontal.jpg');
      expect(repo.aMedidas(avatar.avatar).altura, 180);
    });

    test('guardarFoto sustituye por ángulo y devuelve la ruta anterior',
        () async {
      await repo.guardar(
        const MedidasCorporales(altura: 178),
        {'altura': OrigenMedida.usuario},
        true,
      );
      final primera =
          await repo.guardarFoto('frontal', '/tmp/a.jpg', poseJson: '{}');
      expect(primera, isNull);
      final segunda = await repo.guardarFoto('frontal', '/tmp/b.jpg');
      expect(segunda, '/tmp/a.jpg');
      final avatar = await repo.obtener();
      expect(avatar!.fotos, hasLength(1));
      expect(avatar.fotoPrincipal!.fotoPath, '/tmp/b.jpg');
    });

    test('Pose normalizada se guarda, recupera y valida', () async {
      await repo.guardar(
        const MedidasCorporales(altura: 178),
        {'altura': OrigenMedida.usuario},
        true,
      );
      final pose = PoseFoto.estandar();
      await repo.guardarFoto('frontal', '/tmp/a.jpg',
          poseJson: pose.codificar());
      final avatar = await repo.obtener();
      final recuperada = avatar!.poseDe(avatar.fotoPrincipal);
      expect(recuperada, isNotNull);
      expect(recuperada!.puntos, hasLength(17));
      expect(recuperada.hombroIzq!.x, closeTo(pose.hombroIzq!.x, 1e-9));
    });

    test('Eliminar borra también las filas de fotos', () async {
      await repo.guardar(
        const MedidasCorporales(altura: 178),
        {'altura': OrigenMedida.usuario},
        true,
      );
      await repo.guardarFoto('frontal', '/tmp/a.jpg');
      final rutas = await repo.eliminar();
      expect(rutas, ['/tmp/a.jpg']);
      expect(await repo.obtener(), isNull);
      expect(await db.select(db.avatarFotos).get(), isEmpty);
    });
  });

  group('PoseFoto normalizada', () {
    test('JSON corrupto devuelve null, nunca lanza', () {
      expect(PoseFoto.decodificar(null), isNull);
      expect(PoseFoto.decodificar(''), isNull);
      expect(PoseFoto.decodificar('no es json'), isNull);
      expect(PoseFoto.decodificar('{"puntos":[]}'), isNull);
    });

    test('La pose estándar encajada deja el cuerpo dentro del encuadre',
        () {
      final pose = PoseFoto.estandarEncajada();
      for (final p in pose.puntos) {
        expect(p.x, inInclusiveRange(0, 1));
        expect(p.y, inInclusiveRange(0, 1));
      }
      // Tobillos cerca del borde inferior útil.
      expect(pose.tobilloIzq!.y, greaterThan(0.85));
    });
  });

  group('ComparadorTallas — probador', () {
    const comparador = ComparadorTallas();

    test('XL de costumbre probando S: MUY ajustada y holgura negativa',
        () {
      final r = comparador.compararSuperior(
        const MedidasCorporales(altura: 178, pecho: 112),
        'S',
      );
      expect(r.nivel, NivelAjuste.muyAjustada);
      expect(r.holguraCm, lessThan(-15));
      expect(r.tallaRecomendada, 'XL');
      expect(r.escalaVisual, lessThan(1));
    });

    test('S de costumbre probando XL: MUY grande y escala mayor que 1',
        () {
      final r = comparador.compararSuperior(
        const MedidasCorporales(altura: 175, pecho: 90),
        'XL',
      );
      expect(r.nivel, NivelAjuste.muyGrande);
      expect(r.holguraCm, greaterThan(20));
      expect(r.escalaVisual, greaterThan(1.05));
    });

    test('La medida real de la prenda manda sobre la tabla estándar',
        () {
      final r = comparador.compararSuperior(
        const MedidasCorporales(altura: 178, pecho: 100),
        'M',
        pechoPrendaCm: 110,
      );
      expect(r.origenPrenda, OrigenTallaPrenda.fabricante);
      expect(r.confianza, greaterThan(0.8));
      expect(r.nivel, NivelAjuste.bien);
    });

    test('Pantalón: 34 habitual probando 40 se ve muy grande', () {
      final r = comparador.compararPantalon(
        const MedidasCorporales(altura: 175, cintura: 84),
        '40',
      );
      expect(r.nivel, NivelAjuste.muyGrande);
      expect(r.tallaRecomendada, '34');
    });

    test('Pantalón: 34 habitual probando 28 se ve muy ajustado', () {
      final r = comparador.compararPantalon(
        const MedidasCorporales(altura: 175, cintura: 84),
        '28',
      );
      expect(r.nivel, NivelAjuste.muyAjustada);
    });

    test('Sin medidas del usuario compara por talla y baja la confianza',
        () {
      final r = comparador.compararSuperior(
        const MedidasCorporales(altura: 178),
        'L',
      );
      expect(r.confianza, lessThan(0.5));
      expect(r.descripcion, contains('pecho'));
    });
  });

  group('ComposicionProbador — zonas del probador', () {
    const composicion = ComposicionProbador();

    test('Cada categoría cae en su zona del cuerpo', () {
      expect(
        ComposicionProbador.zonaDe(Categoria.chaquetas),
        ZonaCuerpo.torso,
      );
      expect(
        ComposicionProbador.zonaDe(Categoria.pantalones),
        ZonaCuerpo.piernas,
      );
      expect(
        ComposicionProbador.zonaDe(Categoria.calzado),
        ZonaCuerpo.pies,
      );
      expect(
        ComposicionProbador.zonaDe(Categoria.gorras),
        ZonaCuerpo.cabeza,
      );
      expect(
        ComposicionProbador.zonaDe(Categoria.bufandas),
        ZonaCuerpo.cuello,
      );
    });

    test('La región respeta el encuadre (0-1) y marca colocación real',
        () {
      final pose = PoseFoto.estandarEncajada();
      for (final categoria in Categoria.values) {
        final r = composicion.regionPara(categoria, pose);
        expect(r.izquierda, inInclusiveRange(0, 1),
            reason: 'izquierda de ${categoria.name}');
        expect(r.arriba, inInclusiveRange(0, 1),
            reason: 'arriba de ${categoria.name}');
        expect(r.izquierda + r.ancho, lessThanOrEqualTo(1.0001));
        expect(r.arriba + r.alto, lessThanOrEqualTo(1.0001));
        expect(r.colocacionAproximada, isFalse);
      }
    });

    test('Sin pose usa la estándar y lo DECLARA como aproximada', () {
      final r = composicion.regionPara(Categoria.chaquetas, null);
      expect(r.colocacionAproximada, isTrue);
      expect(r.zona, ZonaCuerpo.torso);
    });

    test('Escala > 1 (talla grande) ensancha la prenda visiblemente',
        () {
      final pose = PoseFoto.estandarEncajada();
      final base = composicion.regionPara(Categoria.chaquetas, pose);
      final grande =
          composicion.regionPara(Categoria.chaquetas, pose, escala: 1.25);
      expect(grande.ancho, greaterThan(base.ancho));
    });

    test('Con hombros muy anchos y talla grande la región no desborda',
        () {
      final pose = PoseFoto(List<PuntoPose>.generate(17, (i) {
        return switch (i) {
          5 => const PuntoPose(0.02, 0.2, 0.9), // hombro izq
          6 => const PuntoPose(0.98, 0.2, 0.9), // hombro der
          11 => const PuntoPose(0.2, 0.45, 0.9), // cadera izq
          12 => const PuntoPose(0.8, 0.45, 0.9), // cadera der
          _ => const PuntoPose(0.5, 0.5, 0.9),
        };
      }));
      for (final categoria in Categoria.values) {
        final r = composicion.regionPara(categoria, pose, escala: 1.4);
        expect(r.ancho, lessThanOrEqualTo(0.9801),
            reason: 'ancho de ${categoria.name}');
        expect(r.izquierda, inInclusiveRange(0, 1));
        expect(r.izquierda + r.ancho, lessThanOrEqualTo(1.0001),
            reason: 'derecha de ${categoria.name}');
      }
    });
  });
}

extension on AvatarConConfianza {
  bool confiarMediaEntre(double min, double max) =>
      confianzaMedia >= min && confianzaMedia <= max;
}
