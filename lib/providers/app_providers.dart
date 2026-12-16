import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/theme/tema_app.dart';
import '../core/utils/colores.dart';
import '../data/database/app_database.dart';
import '../data/repositories/ajustes_repository.dart';
import '../data/repositories/avatar_repository.dart';
import '../data/repositories/item_repository.dart';
import '../data/repositories/outfit_repository.dart';
import '../data/services/almacen_seguro.dart';
import '../data/services/avatar_foto_service.dart';
import '../data/services/backup_service.dart';
import '../data/services/cuenta_service.dart';
import '../data/services/image_service.dart';
import '../data/services/prenda_online_service.dart';
import '../data/services/reconocimiento_service.dart';

/// Base de datos compartida por toda la aplicación.
final baseDatosProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final itemRepoProvider =
    Provider<ItemRepository>((ref) => ItemRepository(ref.watch(baseDatosProvider)));

final outfitRepoProvider = Provider<OutfitRepository>(
    (ref) => OutfitRepository(ref.watch(baseDatosProvider)));

final ajustesRepoProvider = Provider<AjustesRepository>(
    (ref) => AjustesRepository(ref.watch(baseDatosProvider)));

/// Tema activo (oscuro / claro / sistema), persistido en ajustes.
final temaProvider = AsyncNotifierProvider<TemaNotificador, TemaApp>(
    TemaNotificador.new);

class TemaNotificador extends AsyncNotifier<TemaApp> {
  @override
  Future<TemaApp> build() async {
    try {
      return await ref.watch(ajustesRepoProvider).leerTema();
    } catch (_) {
      // Si la base de datos aún no está lista, el tema oscuro es el de
      // referencia y nunca bloquea el arranque.
      return TemaApp.oscuro;
    }
  }

  Future<void> cambiar(TemaApp tema) async {
    state = AsyncData(tema);
    await ref.read(ajustesRepoProvider).guardarTema(tema);
  }
}

/// Servicio de cuentas locales (credenciales con hash, sesiones y perfiles).
final cuentaServiceProvider = Provider<CuentaService>(
  (ref) => CuentaService(
    ref.watch(baseDatosProvider),
    ajustes: ref.watch(ajustesRepoProvider),
  ),
);

/// Estado de la sesión y del perfil de la cuenta actual.
///
/// Regla de oro del saludo: el nombre sale SIEMPRE del perfil de la sesión
/// vigente (Auth → usuario → perfil → nombre). Si no hay sesión, hay carga
/// o la cuenta no tiene nombre, el saludo es solo «Hola». Nunca se usa un
/// nombre de ejemplo ni el de otra cuenta.
class SesionEstado {
  const SesionEstado({
    this.usuario,
    this.perfil,
    this.nombreCache,
    this.desdeCache = false,
    this.error,
  });

  const SesionEstado.sinSesion({this.error}) : usuario = null, perfil = null, nombreCache = null, desdeCache = false;

  final Usuario? usuario;
  final PerfilUsuario? perfil;

  /// Nombre del perfil guardado en la caché local de ESTA sesión cuando la
  /// lectura principal falla (fallback offline).
  final String? nombreCache;
  final bool desdeCache;
  final String? error;

  bool get autenticado => usuario != null || desdeCache;

  String? get nombre => _limpiar(
        desdeCache ? nombreCache : perfil?.nombre,
      );

  String? get apellidos => _limpiar(desdeCache ? null : perfil?.apellidos);

  String get nombreCompleto {
    final n = nombre;
    final a = apellidos;
    if (n == null) return a ?? '';
    return a == null ? n : '$n $a';
  }

  String get saludo => saludoPersonalizado(nombre);

  String get iniciales {
    final base = nombreCompleto.isNotEmpty
        ? nombreCompleto
        : (usuario?.username ?? '');
    final partes = base
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (partes.isEmpty) return '?';
    String inicial(String s) => s.isEmpty ? '' : s.substring(0, 1);
    if (partes.length == 1) {
      return inicial(partes.first).toUpperCase();
    }
    return '${inicial(partes.first)}${inicial(partes[1])}'.toUpperCase();
  }

  static String? _limpiar(String? valor) {
    final t = valor?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }
}

/// Saludo personalizado obligatorio: «Hola, [nombre]» o solo «Hola».
String saludoPersonalizado(String? nombre) {
  final t = nombre?.trim();
  if (t == null || t.isEmpty) return 'Hola';
  return 'Hola, $t';
}

final sesionProvider =
    AsyncNotifierProvider<SesionNotificador, SesionEstado>(
        SesionNotificador.new);

class SesionNotificador extends AsyncNotifier<SesionEstado> {
  @override
  Future<SesionEstado> build() async {
    final service = ref.watch(cuentaServiceProvider);
    try {
      final usuario = await service.usuarioDeSesionActual();
      if (usuario == null) return const SesionEstado.sinSesion();
      final perfil = await service.perfilObligatorio(usuario.id);
      return SesionEstado(usuario: usuario, perfil: perfil);
    } catch (_) {
      // Si falla la lectura principal, solo se usa la caché de la sesión
      // vigente; si no hay sesión o no hay caché, se muestra «Hola».
      try {
        final cache = await service.perfilEnCache();
        if (cache != null) {
          return SesionEstado(
            nombreCache: cache.nombre,
            desdeCache: true,
            error: 'No se pudo leer el perfil completo; uso la copia local.',
          );
        }
      } catch (_) {}
      return const SesionEstado.sinSesion(
          error: 'No se pudo leer la sesión; vuelve a intentarlo.');
    }
  }

  Future<ResultadoRegistro> registrar({
    required String username,
    required String email,
    required String password,
    String? nombre,
    String? apellidos,
  }) {
    return ref.read(cuentaServiceProvider).registrar(
          username: username,
          email: email,
          password: password,
          nombre: nombre,
          apellidos: apellidos,
        );
  }

  Future<void> iniciarSesion({
    required String identificador,
    required String password,
  }) async {
    final anterior = state.value;
    try {
      final service = ref.read(cuentaServiceProvider);
      final usuario = await service.iniciarSesion(
        identificador: identificador,
        password: password,
      );
      final perfil = await service.perfilObligatorio(usuario.id);
      state = AsyncData(SesionEstado(usuario: usuario, perfil: perfil));
    } catch (e, st) {
      state = AsyncData(anterior ?? const SesionEstado.sinSesion());
      Error.throwWithStackTrace(e, st);
    }
  }

  Future<void> cerrarSesion() async {
    await ref.read(cuentaServiceProvider).cerrarSesion();
    // Al cerrar sesión se limpia inmediatamente el nombre anterior.
    state = const AsyncData(SesionEstado.sinSesion());
  }

  Future<void> actualizarPerfil(PerfilUsuario perfil) async {
    final actualizado =
        await ref.read(cuentaServiceProvider).guardarPerfil(perfil);
    final usuario = state.value?.usuario;
    if (usuario != null) {
      // Actualización inmediata: el saludo cambia en el mismo frame.
      state = AsyncData(
        SesionEstado(usuario: usuario, perfil: actualizado),
      );
    }
  }

  Future<void> actualizarCredenciales({
    String? username,
    String? email,
  }) async {
    final actual = state.value;
    final usuario = actual?.usuario;
    if (usuario == null) {
      throw const ErrorCuenta('Inicia sesión para cambiar tus credenciales.');
    }
    await ref.read(cuentaServiceProvider).actualizarCredenciales(
          usuarioId: usuario.id,
          username: username,
          email: email,
        );
    final nuevo = await ref
        .read(cuentaServiceProvider)
        .usuarioDeSesionActual();
    if (nuevo != null && actual != null) {
      state = AsyncData(
        SesionEstado(usuario: nuevo, perfil: actual.perfil),
      );
    }
  }

  Future<String> restablecerPassword({
    required String identificador,
    required String codigoRecuperacion,
    required String nuevaPassword,
  }) {
    return ref.read(cuentaServiceProvider).restablecerPassword(
          identificador: identificador,
          codigoRecuperacion: codigoRecuperacion,
          nuevaPassword: nuevaPassword,
        );
  }

  Future<void> cambiarPassword({
    required String actual,
    required String nueva,
  }) async {
    final usuario = state.value?.usuario;
    if (usuario == null) {
      throw const ErrorCuenta('Inicia sesión para cambiar la contraseña.');
    }
    await ref.read(cuentaServiceProvider).cambiarPassword(
          usuarioId: usuario.id,
          passwordActual: actual,
          passwordNueva: nueva,
        );
  }
}

/// Repositorio del avatar corporal (medidas del usuario).
final avatarRepoProvider = Provider<AvatarRepository>(
    (ref) => AvatarRepository(ref.watch(baseDatosProvider)));

/// Avatar actual del usuario (null si todavía no se ha creado).
final avatarProvider =
    FutureProvider.autoDispose<AvatarConConfianza?>(
        (ref) => ref.watch(avatarRepoProvider).obtener());

/// Servicio de fotos del cuerpo del usuario (carpeta dedicada `avatar/`).
final avatarFotoServiceProvider =
    Provider<AvatarFotoService>((ref) => AvatarFotoService());

/// Descarga del enlace de una prenda online (solo cuando el usuario pide).
final prendaOnlineServiceProvider =
    Provider<PrendaOnlineService>((ref) => PrendaOnlineService());

final imageServiceProvider = Provider<ImageService>((ref) => ImageService());

/// Almacenamiento seguro del sistema (Keystore en Android, DPAPI en
/// Windows). Aquí vive la clave API de la IA, nunca en la base de datos.
final almacenSecretosProvider = Provider<AlmacenSecretos>(
    (ref) => AlmacenSeguro());

/// Últimos colores elegidos por el usuario, para reutilizarlos rápido en
/// el selector cromático. Se guardan en los ajustes locales como CSV.
final coloresRecientesProvider =
    AsyncNotifierProvider<ColoresRecientesNotificador, List<Color>>(
        ColoresRecientesNotificador.new);

class ColoresRecientesNotificador extends AsyncNotifier<List<Color>> {
  @override
  Future<List<Color>> build() async {
    final csv = await ref.watch(ajustesRepoProvider).leer('colores_recientes');
    if (csv == null || csv.isEmpty) return const [];
    return csv
        .split(',')
        .where((h) => esHexValido(h))
        .map(colorDeHex)
        .take(12)
        .toList();
  }

  /// Coloca un color al frente de los recientes (sin duplicados, máximo
  /// 12) y lo persiste.
  Future<void> anadir(Color color) async {
    final actuales = state.value ?? const <Color>[];
    final nuevos = <Color>[color, ...actuales.where((c) => c != color)];
    final recortados = nuevos.take(12).toList();
    state = AsyncData(recortados);
    await ref
        .read(ajustesRepoProvider)
        .guardar('colores_recientes', recortados.map(hexDeColor).join(','));
  }
}

/// Número total de prendas del armario, en tiempo real.
final totalPrendasProvider = StreamProvider<int>(
    (ref) => ref.watch(itemRepoProvider).verConteo());

/// Resumen del inventario para el inicio: total, disponibles y ocupadas.
final resumenArmarioProvider = FutureProvider.autoDispose<(int, int)>((ref) async {
  final repo = ref.watch(itemRepoProvider);
  final total = await repo.contar();
  final disponibles = await repo.disponibles();
  return (total, disponibles.length);
});

/// Últimas prendas añadidas, para la fila del inicio.
final prendasRecientesProvider = StreamProvider.autoDispose<List<Prenda>>(
    (ref) => ref.watch(itemRepoProvider).verPrendas());

/// Estadísticas de cabecera para el inicio, derivadas del inventario real
/// (sin estimaciones): total de prendas, colores distintos y porcentaje
/// de prendas usadas al menos una vez.
class EstadisticasInicio {
  const EstadisticasInicio({
    required this.total,
    required this.colores,
    required this.porcentajeUso,
  });

  final int total;
  final int colores;
  final double porcentajeUso;
}

final estadisticasInicioProvider =
    StreamProvider.autoDispose<EstadisticasInicio>((ref) {
  return ref.watch(itemRepoProvider).verPrendas().map((prendas) {
    final total = prendas.length;
    final colores = prendas
        .map((p) => p.colorPrincipal.trim().toUpperCase())
        .where((c) => c.isNotEmpty)
        .toSet()
        .length;
    final usadas = prendas.where((p) => p.vecesUsado > 0).length;
    return EstadisticasInicio(
      total: total,
      colores: colores,
      porcentajeUso: total == 0 ? 0 : usadas / total,
    );
  });
});

final reconocimientoProvider =
    Provider<ReconocimientoIA>((ref) => ReconocimientoIA());

final copiaSeguridadProvider = Provider<CopiaSeguridadService>(
    (ref) => CopiaSeguridadService(ref.watch(baseDatosProvider)));

/// Configuración de la IA.
///
/// Los ajustes no sensibles (endpoint, modelo, activado) se guardan en la
/// base de datos; la clave API se guarda SOLO en el almacenamiento seguro
/// del sistema. Al cargar, si se encuentra una clave antigua dentro de la
/// configuración de la base de datos (versiones anteriores de la app), se
/// migra al almacén seguro y se borra de la base de datos.
final configIAProvider =
    AsyncNotifierProvider<ConfigIANotificador, ConfigIA>(
        ConfigIANotificador.new);

class ConfigIANotificador extends AsyncNotifier<ConfigIA> {
  @override
  Future<ConfigIA> build() async {
    final ajustes = ref.watch(ajustesRepoProvider);
    final almacen = ref.watch(almacenSecretosProvider);

    var config = const ConfigIA();
    final json = await ajustes.leerJson('config_ia');
    if (json != null) {
      config = ConfigIA.deJson(json);

      // Migración desde versiones anteriores: la clave guardada dentro de
      // la base de datos pasa al almacenamiento seguro y se elimina de ahí.
      final claveLegada = json['clave'];
      if (claveLegada is String && claveLegada.trim().isNotEmpty) {
        await almacen.guardar(claveSecretaIA, claveLegada.trim());
        config = config.copyWith(clave: claveLegada.trim());
        await ajustes.guardarJson('config_ia', config.aJson());
      }
    }

    final claveSegura = await almacen.leer(claveSecretaIA);
    if (claveSegura != null && claveSegura.isNotEmpty) {
      config = config.copyWith(clave: claveSegura);
    }
    return config;
  }

  /// Guarda la configuración: datos no sensibles en la base de datos y la
  /// clave en el almacenamiento seguro. Si la clave llega vacía se
  /// conserva la que ya hubiera (edición parcial de ajustes).
  Future<void> guardar(ConfigIA config) async {
    var definitiva = config;
    if (config.clave.trim().isEmpty) {
      final actual = state.value ?? const ConfigIA();
      definitiva = config.copyWith(clave: actual.clave);
    }

    await ref
        .read(ajustesRepoProvider)
        .guardarJson('config_ia', definitiva.aJson());
    if (definitiva.clave.trim().isNotEmpty) {
      await ref
          .read(almacenSecretosProvider)
          .guardar(claveSecretaIA, definitiva.clave.trim());
    } else {
      await ref.read(almacenSecretosProvider).borrar(claveSecretaIA);
    }
    state = AsyncData(definitiva);
  }
}
