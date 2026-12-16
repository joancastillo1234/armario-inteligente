import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/repositories/ajustes_repository.dart';
import 'package:tevisto/data/services/cuenta_service.dart';
import 'package:tevisto/domain/models/enums.dart';
import 'package:tevisto/providers/app_providers.dart';

/// Servicio que simula un fallo de lectura de la sesión (modo offline) para
/// comprobar que el saludo cae a la caché local SOLO de la sesión vigente.
class _CuentaOffline extends CuentaService {
  _CuentaOffline(
    super.db, {
    super.ajustes,
  });

  @override
  Future<Usuario?> usuarioDeSesionActual() async {
    throw Exception('sin conexión con la base de datos');
  }
}

void main() {
  late AppDatabase db;
  late AjustesRepository ajustes;
  late CuentaService servicio;

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
    ajustes = AjustesRepository(db);
    servicio = CuentaService(db, ajustes: ajustes, iteraciones: 20);
  });

  tearDown(() async {
    await db.close();
  });

  Future<ResultadoRegistro> registrar(
    String username, {
    String? nombre,
  }) {
    return servicio.registrar(
      username: username,
      email: '$username@example.com',
      password: 'ContraseñaSegura1',
      nombre: nombre,
    );
  }

  group('Criptografía y credenciales', () {
    test('PBKDF2-HMAC-SHA256 coincide con el vector estándar', () {
      expect(
        CuentaService.derivarHash('password', 'salt', 1),
        'Eg-2z_z4syxD5yJSVsT4N6hlSMkszDVICAWYfLcL4Xs=',
      );
    });

    test('La contraseña se guarda con sal y hash, nunca en claro', () async {
      final r = await registrar('joan', nombre: 'Joan');
      final u = r.usuario;
      expect(u.passwordHash, isNot(contains('ContraseñaSegura1')));
      expect(u.passwordSalt, isNotEmpty);
      expect(u.passwordIteraciones, 20);
      final u2 = (await db.select(db.usuarios).getSingle());
      expect(u2.passwordHash, u.passwordHash);
      expect(u2.recoveryHash, isNotNull);
      expect(r.codigoRecuperacion, matches(RegExp(r'^[A-Z0-9]{4}(-[A-Z0-9]{4}){3}$')));
    });

    test('Registro rechaza usuario o correo duplicados y datos inválidos',
        () async {
      await registrar('joan', nombre: 'Joan');
      await expectLater(
        servicio.registrar(
          username: 'joan',
          email: 'otro@example.com',
          password: 'ContraseñaSegura1',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
      await expectLater(
        servicio.registrar(
          username: 'otro',
          email: 'JOAN@example.com',
          password: 'ContraseñaSegura1',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
      await expectLater(
        servicio.registrar(
          username: 'x',
          email: 'x@example.com',
          password: 'ContraseñaSegura1',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
      await expectLater(
        servicio.registrar(
          username: 'valido',
          email: 'no-es-correo',
          password: 'ContraseñaSegura1',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
      await expectLater(
        servicio.registrar(
          username: 'valido2',
          email: 'valido2@example.com',
          password: 'corta',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
    });

    test('Inicio de sesión, cierre y sesión caducada', () async {
      await registrar('joan', nombre: 'Joan');
      await expectLater(
        servicio.iniciarSesion(
            identificador: 'joan', password: 'incorrecta1'),
        throwsA(isA<ErrorCuenta>()),
      );
      final u = await servicio.iniciarSesion(
          identificador: 'JOAN@example.com', password: 'ContraseñaSegura1');
      expect(u.username, 'joan');
      expect(await servicio.usuarioDeSesionActual(), isNotNull);
      expect(await ajustes.leer('sesion_token'), isNotEmpty);

      await servicio.cerrarSesion();
      expect(await servicio.usuarioDeSesionActual(), isNull);
      expect(await ajustes.leer('sesion_token'), '');
      expect(await ajustes.leer('sesion_perfil_cache'), '');

      // Token de una sesión caducada: deja de ser válida y limpia la caché.
      var ahora = DateTime(2026, 1, 1, 10);
      final conReloj = CuentaService(
        db,
        ajustes: ajustes,
        iteraciones: 20,
        duracionSesion: const Duration(hours: 1),
        reloj: () => ahora,
      );
      await conReloj.iniciarSesion(
          identificador: 'joan', password: 'ContraseñaSegura1');
      expect(await conReloj.usuarioDeSesionActual(), isNotNull);
      ahora = ahora.add(const Duration(hours: 2));
      expect(await conReloj.usuarioDeSesionActual(), isNull);
      expect(await ajustes.leer('sesion_token'), '');
      expect(await ajustes.leer('sesion_perfil_cache'), '');
      expect(await conReloj.perfilEnCache(), isNull);
    });

    test('Recuperación de contraseña con código de un solo uso', () async {
      final r = await registrar('joan', nombre: 'Joan');
      await servicio.iniciarSesion(
          identificador: 'joan', password: 'ContraseñaSegura1');
      expect(await servicio.usuarioDeSesionActual(), isNotNull);

      await expectLater(
        servicio.restablecerPassword(
          identificador: 'joan',
          codigoRecuperacion: 'AAAA-AAAA-AAAA-AAAA',
          nuevaPassword: 'NuevaClaveSegura2',
        ),
        throwsA(isA<ErrorCuenta>()),
      );

      final nuevoCodigo = await servicio.restablecerPassword(
        identificador: 'joan@example.com',
        codigoRecuperacion: r.codigoRecuperacion,
        nuevaPassword: 'NuevaClaveSegura2',
      );
      expect(nuevoCodigo, isNot(r.codigoRecuperacion));
      // Las sesiones anteriores quedan invalidadas.
      expect(await servicio.usuarioDeSesionActual(), isNull);
      await expectLater(
        servicio.iniciarSesion(
            identificador: 'joan', password: 'ContraseñaSegura1'),
        throwsA(isA<ErrorCuenta>()),
      );
      expect(
        await servicio.iniciarSesion(
            identificador: 'joan', password: 'NuevaClaveSegura2'),
        isNotNull,
      );
      // El código viejo ya no sirve; el nuevo sí.
      await expectLater(
        servicio.restablecerPassword(
          identificador: 'joan',
          codigoRecuperacion: r.codigoRecuperacion,
          nuevaPassword: 'OtraClaveSegura3',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
      expect(
        await servicio.restablecerPassword(
          identificador: 'joan',
          codigoRecuperacion: nuevoCodigo,
          nuevaPassword: 'OtraClaveSegura3',
        ),
        isNotEmpty,
      );
    });

    test('Cambiar contraseña exige la actual', () async {
      final r = await registrar('joan', nombre: 'Joan');
      await expectLater(
        servicio.cambiarPassword(
          usuarioId: r.usuario.id,
          passwordActual: 'Incorrecta1',
          passwordNueva: 'NuevaClaveSegura2',
        ),
        throwsA(isA<ErrorCuenta>()),
      );
      await servicio.cambiarPassword(
        usuarioId: r.usuario.id,
        passwordActual: 'ContraseñaSegura1',
        passwordNueva: 'NuevaClaveSegura2',
      );
      await expectLater(
        servicio.iniciarSesion(
            identificador: 'joan', password: 'ContraseñaSegura1'),
        throwsA(isA<ErrorCuenta>()),
      );
      expect(
        await servicio.iniciarSesion(
            identificador: 'joan', password: 'NuevaClaveSegura2'),
        isNotNull,
      );
    });
  });

  group('Perfiles privados y aislamiento entre cuentas', () {
    test('Editar perfil persiste todos los campos y no toca otra cuenta',
        () async {
      final joan = await registrar('joan', nombre: 'Joan');
      final maria = await registrar('maria', nombre: 'María');
      final perfilJoan = await servicio.perfilObligatorio(joan.usuario.id);
      final editado = await servicio.guardarPerfil(
        perfilJoan.copyWith(
          apellidos: const Value('García'),
          alturaCm: const Value(178.0),
          tallaSuperior: const Value('M'),
          tallaInferior: const Value('42'),
          tallaCalzado: const Value('43'),
          estiloPreferido: const Value(Estilo.casual),
          formalidadHabitual: const Value(3),
          preferenciasArmario: const Value('colores tierra'),
          coloresFavoritos: '#112233,#445566',
          coloresRechazados: '#FF0000',
          privado: true,
        ),
      );
      expect(editado.nombre, 'Joan');
      expect(editado.apellidos, 'García');
      expect(editado.alturaCm, 178);
      expect(editado.privado, isTrue);

      final perfilMaria = await servicio.perfilObligatorio(maria.usuario.id);
      expect(perfilMaria.nombre, 'María');
      expect(perfilMaria.apellidos, isNull);
      expect(perfilMaria.alturaCm, isNull);
      expect(perfilMaria.id, isNot(editado.id));

      // Recargar desde la base de datos mantiene los datos.
      final recargado = await servicio.perfilDe(joan.usuario.id);
      expect(recargado?.preferenciasArmario, 'colores tierra');
    });

    test('Dos cuentas no comparten datos de perfil ni sesión', () async {
      final joan = await registrar('joan', nombre: 'Joan');
      final maria = await registrar('maria', nombre: 'María');
      await servicio.iniciarSesion(
          identificador: 'joan', password: 'ContraseñaSegura1');
      expect((await servicio.usuarioDeSesionActual())?.id, joan.usuario.id);

      // Cambiar de cuenta sin cerrar sesión sustituye la sesión vigente.
      await servicio.iniciarSesion(
          identificador: 'maria', password: 'ContraseñaSegura1');
      expect((await servicio.usuarioDeSesionActual())?.id, maria.usuario.id);
      final cache = await servicio.perfilEnCache();
      expect(cache?.usuarioId, maria.usuario.id);
      expect(cache?.nombre, 'María');
    });

    test('Credenciales: username y email únicos por cuenta', () async {
      final joan = await registrar('joan', nombre: 'Joan');
      final maria = await registrar('maria', nombre: 'María');
      await expectLater(
        servicio.actualizarCredenciales(
            usuarioId: joan.usuario.id, username: 'maria'),
        throwsA(isA<ErrorCuenta>()),
      );
      await expectLater(
        servicio.actualizarCredenciales(
            usuarioId: joan.usuario.id, email: 'maria@example.com'),
        throwsA(isA<ErrorCuenta>()),
      );
      await servicio.actualizarCredenciales(
          usuarioId: joan.usuario.id,
          username: 'joan2',
          email: 'joan2@example.com');
      expect(
        (await servicio.iniciarSesion(
                identificador: 'joan2', password: 'ContraseñaSegura1'))
            .id,
        joan.usuario.id,
      );
      expect(maria.usuario.id, isNot(joan.usuario.id));
    });
  });

  group('Saludo personalizado (Auth → usuario → perfil → nombre)', () {
    test('saludoPersonalizado: nombre o solo Hola', () {
      expect(saludoPersonalizado('Joan'), 'Hola, Joan');
      expect(saludoPersonalizado('María'), 'Hola, María');
      expect(saludoPersonalizado('Carlos'), 'Hola, Carlos');
      expect(saludoPersonalizado(null), 'Hola');
      expect(saludoPersonalizado(''), 'Hola');
      expect(saludoPersonalizado('   '), 'Hola');
    });

    test('Joan, María, Carlos y usuario nuevo sin nombre', () async {
      for (final (usuario, nombre) in [
        ('joan', 'Joan'),
        ('maria', 'María'),
        ('carlos', 'Carlos'),
      ]) {
        final user = await registrar(usuario, nombre: nombre);
        await servicio.iniciarSesion(
            identificador: user.usuario.username,
            password: 'ContraseñaSegura1');
        final perfil = await servicio.perfilObligatorio(user.usuario.id);
        final estado = SesionEstado(
          usuario: user.usuario,
          perfil: perfil,
        );
        expect(estado.saludo, 'Hola, $nombre');
        await servicio.cerrarSesion();
      }
      final nuevo = await registrar('nuevo');
      await servicio.iniciarSesion(
          identificador: 'nuevo', password: 'ContraseñaSegura1');
      final perfilNuevo = await servicio.perfilObligatorio(nuevo.usuario.id);
      expect(perfilNuevo.nombre, isNull);
      expect(
        SesionEstado(usuario: nuevo.usuario, perfil: perfilNuevo).saludo,
        'Hola',
      );
    });

    test('Proveedor de sesión: rename inmediato, logout limpia y login no filtra',
        () async {
      final joan = await registrar('joan', nombre: 'Joan');
      final maria = await registrar('maria', nombre: 'María');
      final container = ProviderContainer(overrides: [
        baseDatosProvider.overrideWithValue(db),
        cuentaServiceProvider.overrideWithValue(servicio),
      ]);
      addTearDown(container.dispose);

      // Sin sesión: Hola.
      var estado = await container.read(sesionProvider.future);
      expect(estado.saludo, 'Hola');

      await container
          .read(sesionProvider.notifier)
          .iniciarSesion(identificador: 'joan', password: 'ContraseñaSegura1');
      estado = container.read(sesionProvider).value!;
      expect(estado.saludo, 'Hola, Joan');

      // Renombrar actualiza el saludo inmediatamente.
      final perfil = await servicio.perfilObligatorio(joan.usuario.id);
      await container
          .read(sesionProvider.notifier)
          .actualizarPerfil(perfil.copyWith(nombre: const Value('Joanma')));
      expect(container.read(sesionProvider).value!.saludo, 'Hola, Joanma');
      // Restaura el nombre para la siguiente comprobación.
      await container
          .read(sesionProvider.notifier)
          .actualizarPerfil(perfil.copyWith(nombre: const Value('Joan')));

      // Logout limpia el nombre de inmediato.
      await container.read(sesionProvider.notifier).cerrarSesion();
      estado = container.read(sesionProvider).value!;
      expect(estado.saludo, 'Hola');
      expect(estado.nombre, isNull);

      // Login de María nunca muestra el nombre de Joan.
      await container
          .read(sesionProvider.notifier)
          .iniciarSesion(identificador: 'maria', password: 'ContraseñaSegura1');
      estado = container.read(sesionProvider).value!;
      expect(estado.saludo, 'Hola, María');
      expect(estado.saludo, isNot(contains('Joan')));
      expect(maria.usuario.id, isNot(joan.usuario.id));
    });

    test('Sesión caducada en el proveedor limpia el nombre anterior',
        () async {
      var ahora = DateTime(2026, 3, 1, 9);
      final conReloj = CuentaService(
        db,
        ajustes: ajustes,
        iteraciones: 20,
        duracionSesion: const Duration(minutes: 30),
        reloj: () => ahora,
      );
      final joan = await registrar('joan', nombre: 'Joan');
      await conReloj.iniciarSesion(
          identificador: 'joan', password: 'ContraseñaSegura1');
      final container = ProviderContainer(overrides: [
        baseDatosProvider.overrideWithValue(db),
        cuentaServiceProvider.overrideWithValue(conReloj),
      ]);
      addTearDown(container.dispose);
      var estado = await container.read(sesionProvider.future);
      expect(estado.saludo, 'Hola, Joan');
      expect(joan.usuario.id, isPositive);

      ahora = ahora.add(const Duration(hours: 1));
      container.invalidate(sesionProvider);
      estado = await container.read(sesionProvider.future);
      expect(estado.autenticado, isFalse);
      expect(estado.saludo, 'Hola');
      expect(await conReloj.perfilEnCache(), isNull);
    });

    test('Offline: fallback a la caché local de la sesión actual', () async {
      await registrar('joan', nombre: 'Joan');
      await servicio.iniciarSesion(
          identificador: 'joan', password: 'ContraseñaSegura1');
      expect((await servicio.perfilEnCache())?.nombre, 'Joan');

      final container = ProviderContainer(overrides: [
        baseDatosProvider.overrideWithValue(db),
        cuentaServiceProvider.overrideWithValue(
          _CuentaOffline(db, ajustes: ajustes),
        ),
      ]);
      addTearDown(container.dispose);
      final estado = await container.read(sesionProvider.future);
      expect(estado.desdeCache, isTrue);
      expect(estado.saludo, 'Hola, Joan');
      expect(estado.error, isNotNull);

      // Tras cerrar sesión no se reutiliza la caché antigua.
      await servicio.cerrarSesion();
      final container2 = ProviderContainer(overrides: [
        baseDatosProvider.overrideWithValue(db),
        cuentaServiceProvider.overrideWithValue(
          _CuentaOffline(db, ajustes: ajustes),
        ),
      ]);
      addTearDown(container2.dispose);
      final estado2 = await container2.read(sesionProvider.future);
      expect(estado2.saludo, 'Hola');
      expect(estado2.autenticado, isFalse);
      expect(estado2.desdeCache, isFalse);
    });

    test('Error de sesión sin caché de la sesión vigente → Hola', () async {
      await registrar('joan', nombre: 'Joan');
      final container = ProviderContainer(overrides: [
        baseDatosProvider.overrideWithValue(db),
        cuentaServiceProvider.overrideWithValue(
          _CuentaOffline(db, ajustes: ajustes),
        ),
      ]);
      addTearDown(container.dispose);
      final estado = await container.read(sesionProvider.future);
      expect(estado.saludo, 'Hola');
      expect(estado.autenticado, isFalse);
    });
  });
}
