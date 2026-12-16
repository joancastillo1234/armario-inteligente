import 'dart:convert';
import 'dart:isolate';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import 'package:material_ui/material_ui.dart' show Color;

import '../../domain/models/enums.dart';
import '../../domain/outfit/perfil_estilo.dart';
import '../database/app_database.dart';
import '../repositories/ajustes_repository.dart';

/// Error de cuenta con un mensaje apto para mostrar al usuario.
class ErrorCuenta implements Exception {
  const ErrorCuenta(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Resultado de un registro: el usuario creado y el código de recuperación
/// de un solo uso que se muestra UNA vez al usuario.
class ResultadoRegistro {
  const ResultadoRegistro({
    required this.usuario,
    required this.codigoRecuperacion,
  });

  final Usuario usuario;
  final String codigoRecuperacion;
}

/// Cuentas locales reales de TEVISTO.
///
/// - Las contraseñas se guardan como hash PBKDF2-HMAC-SHA256 con sal
///   aleatoria por usuario. Nunca se guarda la contraseña en claro.
/// - Las sesiones usan un token aleatorio cuyo hash se guarda en la tabla
///   `sesiones`; el token en claro solo se conserva en los ajustes locales
///   del dispositivo para mantener la sesión entre arranques.
/// - La recuperación usa un código aleatorio de alta entropía cuyo hash se
///   guarda; no hay servidor de correo, así que la verificación de email se
///   marca honestamente como no verificada.
class CuentaService {
  CuentaService(
    this._db, {
    this.ajustes,
    this.iteraciones = 120000,
    this.duracionSesion = const Duration(days: 30),
    DateTime Function()? reloj,
  }) : _reloj = reloj ?? DateTime.now;

  final AppDatabase _db;
  final AjustesRepository? ajustes;
  final int iteraciones;
  final Duration duracionSesion;
  final DateTime Function() _reloj;

  static const String _claveToken = 'sesion_token';
  static const String _clavePerfilCache = 'sesion_perfil_cache';

  // ------------------------------------------------------------------
  // Validaciones y criptografía
  // ------------------------------------------------------------------

  static String normalizarEmail(String email) => email.trim().toLowerCase();

  static String normalizarUsername(String username) =>
      username.trim().toLowerCase();

  static void validarUsername(String username) {
    final u = normalizarUsername(username);
    if (!RegExp(r'^[a-z0-9._-]{3,30}$').hasMatch(u)) {
      throw const ErrorCuenta(
          'El usuario debe tener de 3 a 30 caracteres: letras, números, '
          'punto, guion o guion bajo.');
    }
  }

  static void validarEmail(String email) {
    final e = normalizarEmail(email);
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(e)) {
      throw const ErrorCuenta('Escribe un correo electrónico válido.');
    }
  }

  static void validarPassword(String password) {
    if (password.length < 8) {
      throw const ErrorCuenta(
          'La contraseña debe tener al menos 8 caracteres.');
    }
  }

  static String _aleatorioBase64(int bytes) {
    final r = math.Random.secure();
    final lista = List<int>.generate(bytes, (_) => r.nextInt(256));
    return base64UrlEncode(lista).replaceAll('=', '');
  }

  static String _salHex() => _aleatorioBase64(16);

  /// PBKDF2-HMAC-SHA256 estándar (RFC 8018), con un único bloque de
  /// 32 bytes: U1 = PRF(clave, sal || 0x00000001), Ui = PRF(clave, U(i-1)),
  /// salida = U1 xor U2 xor … xor Uc.
  static String derivarHash(String secreto, String sal, int iteraciones) {
    final hmac = Hmac(sha256, utf8.encode(secreto));
    final primerBloque = <int>[...utf8.encode(sal), 0, 0, 0, 1];
    var u = hmac.convert(primerBloque).bytes;
    final resultado = List<int>.from(u);
    for (var i = 1; i < iteraciones; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < resultado.length; j++) {
        resultado[j] ^= u[j];
      }
    }
    return base64UrlEncode(resultado);
  }

  /// Deriva el hash fuera del hilo de UI para no congelar la interfaz.
  static Future<String> derivarHashEnIsolate(
    String secreto,
    String sal,
    int iteraciones,
  ) =>
      Isolate.run(() => derivarHash(secreto, sal, iteraciones));

  static bool _igualesEnTiempoConstante(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  static String _hashToken(String token) =>
      sha256.convert(utf8.encode(token)).toString();

  static String _codigoRecuperacion() {
    const alfabeto = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = math.Random.secure();
    final bloques = List.generate(
      4,
      (_) => List.generate(4, (_) => alfabeto[r.nextInt(alfabeto.length)])
          .join(),
    );
    return bloques.join('-');
  }

  // ------------------------------------------------------------------
  // Registro e inicio de sesión
  // ------------------------------------------------------------------

  Future<ResultadoRegistro> registrar({
    required String username,
    required String email,
    required String password,
    String? nombre,
    String? apellidos,
  }) async {
    validarUsername(username);
    validarEmail(email);
    validarPassword(password);
    final u = normalizarUsername(username);
    final e = normalizarEmail(email);

    final existenteUsuario = await (_db.select(_db.usuarios)
          ..where((t) => t.username.equals(u)))
        .getSingleOrNull();
    if (existenteUsuario != null) {
      throw const ErrorCuenta('Ese nombre de usuario ya está registrado.');
    }
    final existenteEmail = await (_db.select(_db.usuarios)
          ..where((t) => t.email.equals(e)))
        .getSingleOrNull();
    if (existenteEmail != null) {
      throw const ErrorCuenta('Ese correo ya está registrado.');
    }

    final sal = _salHex();
    final hash = await derivarHashEnIsolate(password, sal, iteraciones);
    final codigo = _codigoRecuperacion();
    final salRec = _salHex();
    final hashRec = derivarHash(codigo, salRec, 1000);
    final ahora = _reloj();

    final id = await _db.transaction(() async {
      final id = await _db.into(_db.usuarios).insert(
            UsuariosCompanion.insert(
              username: u,
              email: e,
              passwordHash: hash,
              passwordSalt: sal,
              passwordIteraciones: Value(iteraciones),
              recoveryHash: Value(hashRec),
              recoverySalt: Value(salRec),
              emailVerificado: const Value(false),
              creado: Value(ahora),
              actualizado: Value(ahora),
            ),
          );
      await _db.into(_db.perfiles).insert(
            PerfilesCompanion.insert(
              usuarioId: id,
              nombre: Value(_limpiar(nombre)),
              apellidos: Value(_limpiar(apellidos)),
              actualizado: Value(ahora),
            ),
          );
      return id;
    });

    final usuario = (await (_db.select(_db.usuarios)
          ..where((t) => t.id.equals(id)))
        .getSingle());
    return ResultadoRegistro(usuario: usuario, codigoRecuperacion: codigo);
  }

  Future<Usuario> iniciarSesion({
    required String identificador,
    required String password,
  }) async {
    final texto = identificador.trim();
    if (texto.isEmpty) {
      throw const ErrorCuenta('Escribe tu usuario o correo.');
    }
    final u = normalizarUsername(texto);
    final e = normalizarEmail(texto);
    final usuario = await (_db.select(_db.usuarios)
          ..where((t) => t.username.equals(u) | t.email.equals(e)))
        .getSingleOrNull();
    if (usuario == null) {
      throw const ErrorCuenta('Usuario o contraseña incorrectos.');
    }
    final hash = await derivarHashEnIsolate(
      password,
      usuario.passwordSalt,
      usuario.passwordIteraciones,
    );
    if (!_igualesEnTiempoConstante(hash, usuario.passwordHash)) {
      throw const ErrorCuenta('Usuario o contraseña incorrectos.');
    }

    final token = _aleatorioBase64(32);
    final ahora = _reloj();
    await _db.into(_db.sesiones).insert(
          SesionesCompanion.insert(
            usuarioId: usuario.id,
            tokenHash: _hashToken(token),
            creado: ahora,
            expira: ahora.add(duracionSesion),
          ),
        );
    await ajustes?.guardar(_claveToken, token);
    await _cachearPerfil(usuario.id);
    return usuario;
  }

  Future<void> cerrarSesion() async {
    final token = await ajustes?.leer(_claveToken);
    if (token != null && token.isNotEmpty) {
      await (_db.update(_db.sesiones)
            ..where((t) => t.tokenHash.equals(_hashToken(token))))
          .write(const SesionesCompanion(activa: Value(false)));
    }
    await ajustes?.guardar(_claveToken, '');
    // Nunca se conserva el nombre de otra sesión en la caché de perfil.
    await ajustes?.guardar(_clavePerfilCache, '');
  }

  /// Devuelve el usuario de la sesión actual si el token sigue siendo válido
  /// y no ha caducado. Si caducó, limpia la sesión y devuelve null.
  Future<Usuario?> usuarioDeSesionActual() async {
    final token = await ajustes?.leer(_claveToken);
    if (token == null || token.isEmpty) return null;
    final fila = await (_db.select(_db.sesiones)
          ..where((t) =>
              t.tokenHash.equals(_hashToken(token)) & t.activa.equals(true)))
        .getSingleOrNull();
    if (fila == null) {
      await ajustes?.guardar(_claveToken, '');
      await ajustes?.guardar(_clavePerfilCache, '');
      return null;
    }
    if (!fila.expira.isAfter(_reloj())) {
      await (_db.update(_db.sesiones)..where((t) => t.id.equals(fila.id)))
          .write(const SesionesCompanion(activa: Value(false)));
      await ajustes?.guardar(_claveToken, '');
      await ajustes?.guardar(_clavePerfilCache, '');
      return null;
    }
    return (_db.select(_db.usuarios)..where((t) => t.id.equals(fila.usuarioId)))
        .getSingleOrNull();
  }

  Future<PerfilUsuario?> perfilDe(int usuarioId) async {
    return (_db.select(_db.perfiles)
          ..where((t) => t.usuarioId.equals(usuarioId)))
        .getSingleOrNull();
  }

  Future<PerfilUsuario> perfilObligatorio(int usuarioId) async {
    final perfil = await perfilDe(usuarioId);
    if (perfil != null) return perfil;
    final ahora = _reloj();
    final id = await _db.into(_db.perfiles).insert(
          PerfilesCompanion.insert(
            usuarioId: usuarioId,
            actualizado: Value(ahora),
          ),
        );
    return (await (_db.select(_db.perfiles)..where((t) => t.id.equals(id)))
        .getSingle());
  }

  /// Guarda/actualiza el perfil privado del usuario.
  Future<PerfilUsuario> guardarPerfil(PerfilUsuario perfil) async {
    final actual = await perfilDe(perfil.usuarioId);
    final ahora = _reloj();
    if (actual == null) {
      final id = await _db.into(_db.perfiles).insert(
            PerfilesCompanion.insert(
              usuarioId: perfil.usuarioId,
              nombre: Value(_limpiar(perfil.nombre)),
              apellidos: Value(_limpiar(perfil.apellidos)),
              fotoPath: Value(_limpiar(perfil.fotoPath)),
              fechaNacimiento: Value(perfil.fechaNacimiento),
              alturaCm: Value(perfil.alturaCm),
              pechoCm: Value(perfil.pechoCm),
              cinturaCm: Value(perfil.cinturaCm),
              caderaCm: Value(perfil.caderaCm),
              tallaSuperior: Value(_limpiar(perfil.tallaSuperior)),
              tallaInferior: Value(_limpiar(perfil.tallaInferior)),
              tallaCalzado: Value(_limpiar(perfil.tallaCalzado)),
              preferenciasArmario: Value(_limpiar(perfil.preferenciasArmario)),
              estiloPreferido: Value(perfil.estiloPreferido),
              coloresFavoritos: Value(perfil.coloresFavoritos),
              coloresRechazados: Value(perfil.coloresRechazados),
              formalidadHabitual: Value(perfil.formalidadHabitual),
              privado: Value(perfil.privado),
              actualizado: Value(ahora),
            ),
          );
      await _cachearPerfil(perfil.usuarioId);
      return (await (_db.select(_db.perfiles)..where((t) => t.id.equals(id)))
          .getSingle());
    }
    await (_db.update(_db.perfiles)..where((t) => t.id.equals(actual.id)))
        .write(
      PerfilesCompanion(
        nombre: Value(_limpiar(perfil.nombre)),
        apellidos: Value(_limpiar(perfil.apellidos)),
        fotoPath: Value(_limpiar(perfil.fotoPath)),
        fechaNacimiento: Value(perfil.fechaNacimiento),
        alturaCm: Value(perfil.alturaCm),
        pechoCm: Value(perfil.pechoCm),
        cinturaCm: Value(perfil.cinturaCm),
        caderaCm: Value(perfil.caderaCm),
        tallaSuperior: Value(_limpiar(perfil.tallaSuperior)),
        tallaInferior: Value(_limpiar(perfil.tallaInferior)),
        tallaCalzado: Value(_limpiar(perfil.tallaCalzado)),
        preferenciasArmario: Value(_limpiar(perfil.preferenciasArmario)),
        estiloPreferido: Value(perfil.estiloPreferido),
        coloresFavoritos: Value(perfil.coloresFavoritos),
        coloresRechazados: Value(perfil.coloresRechazados),
        formalidadHabitual: Value(perfil.formalidadHabitual),
        privado: Value(perfil.privado),
        actualizado: Value(ahora),
      ),
    );
    await _cachearPerfil(perfil.usuarioId);
    return perfilObligatorio(perfil.usuarioId);
  }

  Future<void> actualizarCredenciales({
    required int usuarioId,
    String? username,
    String? email,
  }) async {
    final cambios = <String, String>{};
    if (username != null) {
      validarUsername(username);
      final u = normalizarUsername(username);
      final otro = await (_db.select(_db.usuarios)
            ..where((t) => t.username.equals(u) & t.id.isNotValue(usuarioId)))
          .getSingleOrNull();
      if (otro != null) {
        throw const ErrorCuenta('Ese nombre de usuario ya está en uso.');
      }
      cambios['username'] = u;
    }
    if (email != null) {
      validarEmail(email);
      final e = normalizarEmail(email);
      final otro = await (_db.select(_db.usuarios)
            ..where((t) => t.email.equals(e) & t.id.isNotValue(usuarioId)))
          .getSingleOrNull();
      if (otro != null) {
        throw const ErrorCuenta('Ese correo ya está en uso.');
      }
      cambios['email'] = e;
    }
    if (cambios.isEmpty) return;
    await (_db.update(_db.usuarios)..where((t) => t.id.equals(usuarioId))).write(
      UsuariosCompanion(
        username: cambios.containsKey('username')
            ? Value(cambios['username']!)
            : const Value.absent(),
        email: cambios.containsKey('email')
            ? Value(cambios['email']!)
            : const Value.absent(),
        actualizado: Value(_reloj()),
      ),
    );
  }

  /// Recupera el acceso con el código de recuperación y fija una contraseña
  /// nueva. El código no se puede reutilizar: se regenera.
  Future<String> restablecerPassword({
    required String identificador,
    required String codigoRecuperacion,
    required String nuevaPassword,
  }) async {
    validarPassword(nuevaPassword);
    final texto = identificador.trim();
    final u = normalizarUsername(texto);
    final e = normalizarEmail(texto);
    final usuario = await (_db.select(_db.usuarios)
          ..where((t) => t.username.equals(u) | t.email.equals(e)))
        .getSingleOrNull();
    if (usuario == null ||
        usuario.recoveryHash == null ||
        usuario.recoverySalt == null) {
      throw const ErrorCuenta(
          'No se pudo recuperar la cuenta con esos datos.');
    }
    final rec = derivarHash(
      codigoRecuperacion.trim().toUpperCase(),
      usuario.recoverySalt!,
      1000,
    );
    if (!_igualesEnTiempoConstante(rec, usuario.recoveryHash!)) {
      throw const ErrorCuenta('El código de recuperación no es correcto.');
    }
    final sal = _salHex();
    final hash = await derivarHashEnIsolate(nuevaPassword, sal, iteraciones);
    final nuevoCodigo = _codigoRecuperacion();
    final salRec = _salHex();
    final hashRec = derivarHash(nuevoCodigo, salRec, 1000);
    await _db.transaction(() async {
      await (_db.update(_db.usuarios)..where((t) => t.id.equals(usuario.id)))
          .write(UsuariosCompanion(
        passwordHash: Value(hash),
        passwordSalt: Value(sal),
        passwordIteraciones: Value(iteraciones),
        recoveryHash: Value(hashRec),
        recoverySalt: Value(salRec),
        actualizado: Value(_reloj()),
      ));
      // Cualquier sesión anterior deja de ser válida tras cambiar la clave.
      await (_db.update(_db.sesiones)
            ..where((t) => t.usuarioId.equals(usuario.id)))
          .write(const SesionesCompanion(activa: Value(false)));
    });
    await ajustes?.guardar(_claveToken, '');
    await ajustes?.guardar(_clavePerfilCache, '');
    return nuevoCodigo;
  }

  Future<void> cambiarPassword({
    required int usuarioId,
    required String passwordActual,
    required String passwordNueva,
  }) async {
    validarPassword(passwordNueva);
    final usuario = await (_db.select(_db.usuarios)
          ..where((t) => t.id.equals(usuarioId)))
        .getSingleOrNull();
    if (usuario == null) throw const ErrorCuenta('La cuenta no existe.');
    final hash = await derivarHashEnIsolate(
      passwordActual,
      usuario.passwordSalt,
      usuario.passwordIteraciones,
    );
    if (!_igualesEnTiempoConstante(hash, usuario.passwordHash)) {
      throw const ErrorCuenta('La contraseña actual no es correcta.');
    }
    final sal = _salHex();
    final nuevoHash =
        await derivarHashEnIsolate(passwordNueva, sal, iteraciones);
    await (_db.update(_db.usuarios)..where((t) => t.id.equals(usuarioId)))
        .write(UsuariosCompanion(
      passwordHash: Value(nuevoHash),
      passwordSalt: Value(sal),
      passwordIteraciones: Value(iteraciones),
      actualizado: Value(_reloj()),
    ));
  }

  // ------------------------------------------------------------------
  // Caché local del perfil para caídas de lectura
  // ------------------------------------------------------------------

  Future<void> _cachearPerfil(int usuarioId) async {
    final perfil = await perfilDe(usuarioId);
    if (perfil == null) return;
    await ajustes?.guardarJson(_clavePerfilCache, {
      'usuarioId': usuarioId,
      'nombre': perfil.nombre,
      'apellidos': perfil.apellidos,
    });
  }

  /// Perfil mínimo cacheado de la sesión actual (para el fallback del saludo
  /// si la lectura principal falla). Nunca devuelve datos de otra cuenta.
  Future<({int usuarioId, String? nombre})?> perfilEnCache() async {
    final token = await ajustes?.leer(_claveToken);
    if (token == null || token.isEmpty) return null;
    final j = await ajustes?.leerJson(_clavePerfilCache);
    if (j == null) return null;
    final id = (j['usuarioId'] as num?)?.toInt();
    if (id == null) return null;
    final nombre = j['nombre'];
    return (usuarioId: id, nombre: nombre is String ? nombre : null);
  }

  // ------------------------------------------------------------------
  // Sincronización/transferencia: trazabilidad local
  // ------------------------------------------------------------------

  Future<void> registrarTransferencia({
    int? usuarioId,
    required String estado,
    String? version,
  }) async {
    await _db.into(_db.sincronizaciones).insert(
          SincronizacionesCompanion.insert(
            usuarioId: Value(usuarioId),
            dispositivoId: 'local',
            ultimaVersion: Value(version),
            ultimaSync: Value(_reloj()),
            estado: Value(estado),
          ),
        );
  }

  static String? _limpiar(String? valor) {
    final t = valor?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}

/// Convierte un perfil en un [PerfilEstilo] del motor (preferencias).
PerfilEstilo perfilEstiloDe(PerfilUsuario perfil) {
  final estilos = <Estilo>{};
  if (perfil.estiloPreferido != null) estilos.add(perfil.estiloPreferido!);
  return PerfilEstilo(
    estilosPreferidos: estilos,
    coloresFavoritos: _hexDeCsv(perfil.coloresFavoritos),
    coloresEvitar: _hexDeCsv(perfil.coloresRechazados),
    formalidadHabitual: perfil.formalidadHabitual,
  );
}

List<Color> _hexDeCsv(String csv) => [
      for (final h in csv.split(','))
        if (RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(h.trim()))
          Color(0xFF000000 | int.parse(h.trim().substring(1), radix: 16)),
    ];
