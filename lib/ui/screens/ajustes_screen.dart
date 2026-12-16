import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/build_info.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tema_app.dart';
import '../../data/services/clasificador_local.dart';
import '../../data/services/meteo_service.dart';
import '../../data/services/reconocimiento_service.dart';
import '../../domain/models/enums.dart';
import '../../domain/outfit/perfil_estilo.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/dialogo_paleta.dart';
import 'avatar_screen.dart';
import 'cuenta_screen.dart';
import 'historial_screen.dart';
import 'maleta_screen.dart';
import 'probador_screen.dart';
import 'rotacion_screen.dart';

/// Perfil: cabecera personal con accesos a historial, maleta y
/// estadísticas, y a continuación los ajustes (ubicación meteorológica,
/// IA, perfil de estilo, preferencias y privacidad).
class AjustesScreen extends ConsumerStatefulWidget {
  const AjustesScreen({super.key});

  @override
  ConsumerState<AjustesScreen> createState() => _AjustesScreenState();
}

class _AjustesScreenState extends ConsumerState<AjustesScreen> {
  final _busqueda = TextEditingController();
  final _endpoint = TextEditingController();
  final _modelo = TextEditingController();
  final _clave = TextEditingController();

  bool _iaActivada = false;
  bool _iaVisible = false;
  bool _exportando = false;
  bool _verificandoMotor = false;
  int _diasSinRepetir = 60;
  bool _cargandoAjustes = true;
  bool _backupMensual = false;
  String? _ultimoBackupMensual;

  PerfilEstilo _perfil = const PerfilEstilo();

  List<Ubicacion> _resultadosBusqueda = [];

  @override
  void initState() {
    super.initState();
    _cargarAjustes();
  }

  @override
  void dispose() {
    _busqueda.dispose();
    _endpoint.dispose();
    _modelo.dispose();
    _clave.dispose();
    super.dispose();
  }

  Future<void> _cargarAjustes() async {
    final ajustes = ref.read(ajustesRepoProvider);
    try {
      final config = await ref.read(configIAProvider.future);
      final dias = await ajustes.diasSinRepetir();
      final perfil = await ajustes.leerPerfil();
      final backupMensual = await ajustes.leerBackupMensualActivado();
      final ultimoBackup = await ajustes.leerUltimoBackupMensual();
      if (!mounted) return;
      setState(() {
        _endpoint.text = config.endpoint;
        _modelo.text = config.modelo;
        // La clave NUNCA se muestra completa: solo se indica si hay una
        // guardada y sus últimos 4 caracteres.
        _claveGuardada = config.clave;
        _iaActivada = config.activado;
        _diasSinRepetir = dias;
        _perfil = perfil;
        _backupMensual = backupMensual;
        _ultimoBackupMensual = ultimoBackup;
        _cargandoAjustes = false;
      });
    } catch (_) {
      if (mounted) setState(() => _cargandoAjustes = false);
    }
  }

  /// Últimos 4 caracteres de la clave guardada, o cadena vacía si no hay.
  String _claveGuardada = '';

  String get _resumenClave {
    if (_claveGuardada.isEmpty) return '';
    final cola = _claveGuardada.length >= 4
        ? _claveGuardada.substring(_claveGuardada.length - 4)
        : _claveGuardada;
    return '••••$cola';
  }

  @override
  Widget build(BuildContext context) {
    final ubicacion = ref.watch(ubicacionProvider);

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              'Perfil',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
            ),
            const SizedBox(height: 12),
            _cabeceraPerfil(context, ref),
            const SizedBox(height: 16),
            _seccionTema(context, ref),
            const SizedBox(height: 16),
            _seccionAccesos(context),
            const SizedBox(height: 16),
            _seccionUbicacion(ubicacion),
            const SizedBox(height: 16),
            _seccionPerfilEstilo(),
            const SizedBox(height: 16),
            _seccionPreferencias(),
            const SizedBox(height: 16),
            _seccionIA(),
            const SizedBox(height: 16),
            _seccionCopiaSeguridad(),
            const SizedBox(height: 16),
            _seccionPrivacidad(),
            const SizedBox(height: 16),
            _seccionAcercaDe(),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Cabecera de perfil: sale de la sesión y del perfil privado reales.
  /// Sin sesión no se inventa ningún nombre; nunca aparece el nombre de un
  /// desarrollador ni el de otra cuenta.
  Widget _cabeceraPerfil(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalPrendasProvider).value ?? 0;
    final sesion = ref.watch(sesionProvider);
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    Widget cuerpo;
    if (sesion.isLoading) {
      cuerpo = const Row(
        children: [
          SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
          SizedBox(width: 14),
          Expanded(child: Text('Cargando perfil…')),
        ],
      );
    } else if (sesion.hasError) {
      cuerpo = _cabeceraSinSesion(
        context,
        esquema,
        titulo: 'Perfil no disponible',
        subtitulo: 'No se pudo leer la sesión local. Pulsa para reintentar.',
      );
    } else {
      final estado = sesion.value ?? const SesionEstado.sinSesion();
      if (!estado.autenticado) {
        cuerpo = _cabeceraSinSesion(
          context,
          esquema,
          titulo: 'Sin cuenta',
          subtitulo: 'Entra o crea una cuenta para tu perfil privado',
        );
      } else {
        final nombre = estado.nombreCompleto;
        final titulo = nombre.isNotEmpty
            ? nombre
            : '@${estado.usuario?.username ?? 'cuenta'}';
        final sub = estado.nombre == null
            ? 'Añade tu nombre en tu perfil para personalizar el saludo'
            : (total == 1
                ? 'Mi armario · 1 prenda'
                : 'Mi armario · $total prendas');
        cuerpo = Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundColor: esquema.primary,
              foregroundColor: esquema.onPrimary,
              backgroundImage: estado.perfil?.fotoPath != null &&
                      File(estado.perfil!.fotoPath!).existsSync()
                  ? FileImage(File(estado.perfil!.fotoPath!))
                  : null,
              child: estado.perfil?.fotoPath == null ||
                      !File(estado.perfil!.fotoPath!).existsSync()
                  ? Text(
                      estado.iniciales,
                      style: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w800,
                        fontSize: 20,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w700,
                          color: esquema.onSurface,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    sub,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: esquema.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        );
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: () {
        if (sesion.hasError) {
          ref.invalidate(sesionProvider);
          return;
        }
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CuentaScreen()),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: oscuro ? AppTheme.superficie : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: oscuro ? AppTheme.borde : const Color(0xFFE6E0D6),
          ),
        ),
        child: cuerpo,
      ),
    );
  }

  Widget _cabeceraSinSesion(
    BuildContext context,
    ColorScheme esquema, {
    required String titulo,
    required String subtitulo,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 28,
          backgroundColor: esquema.surfaceContainerHigh,
          foregroundColor: esquema.onSurfaceVariant,
          child: const Icon(Icons.person_outline),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w700,
                      color: esquema.onSurface,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitulo,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: esquema.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        const Icon(Icons.chevron_right),
      ],
    );
  }

  /// Tema de la aplicación: oscuro, claro o seguir al sistema. Se guarda en
  /// ajustes y se aplica en toda la app al instante.
  Widget _seccionTema(BuildContext context, WidgetRef ref) {
    final tema = ref.watch(temaProvider).value ?? TemaApp.oscuro;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Tema', Icons.palette_outlined),
            const SizedBox(height: 8),
            const Text(
              'Elige entre el tema oscuro editorial (por defecto), el claro '
              'o seguir el modo del dispositivo.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final opcion in TemaApp.values)
                  ChoiceChip(
                    key: Key('tema-${opcion.name}'),
                    avatar: Icon(opcion.icono, size: 17),
                    label: Text(opcion.etiqueta),
                    selected: tema == opcion,
                    onSelected: (_) => ref
                        .read(temaProvider.notifier)
                        .cambiar(opcion),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Accesos a pantallas fuera de la navegación principal.
  Widget _seccionAccesos(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.manage_accounts_outlined),
            title: const Text('Cuenta y perfil'),
            subtitle: const Text(
                'Iniciar sesión, registro, perfil privado y contraseña'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const CuentaScreen()),
            ),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.accessibility_new),
            title: const Text('Mi avatar'),
            subtitle: const Text('Tu cuerpo, medidas y tallas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AvatarScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.person_search_outlined),
            title: const Text('Probador'),
            subtitle: const Text('Pruébate conjuntos y tallas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ProbadorScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('Historial'),
            subtitle: const Text('Qué te pusiste cada día'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const HistorialScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.luggage_outlined),
            title: const Text('Maleta inteligente'),
            subtitle: const Text('Planifica un viaje'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const MaletaScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.donut_small_outlined),
            title: const Text('Estadísticas'),
            subtitle: const Text('Uso, estreno y rotación'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const RotacionScreen()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tituloSeccion(String texto, IconData icono) {
    return Row(
      children: [
        Icon(icono, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _seccionUbicacion(AsyncValue<Ubicacion> ubicacion) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Ubicación meteorológica', Icons.place_outlined),
            const SizedBox(height: 8),
            Text(
              ubicacion.value?.etiqueta ?? 'Cargando…',
              style: const TextStyle(fontSize: 15),
            ),
            const SizedBox(height: 4),
            const Text(
              'Se usa para obtener la previsión de Open-Meteo (servicio '
              'gratuito, sin clave API).',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _busqueda,
                    decoration: const InputDecoration(
                      labelText: 'Buscar localidad',
                      hintText: 'Ej.: Sevilla',
                      isDense: true,
                    ),
                    onSubmitted: (_) => _buscar(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  tooltip: 'Buscar',
                  onPressed: _buscar,
                  icon: const Icon(Icons.search),
                ),
              ],
            ),
            for (final r in _resultadosBusqueda)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.location_city_outlined),
                title: Text(r.nombre),
                subtitle: r.pais.isEmpty ? null : Text(r.pais),
                onTap: () => _elegirUbicacion(r),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _buscar() async {
    final texto = _busqueda.text.trim();
    if (texto.length < 2) return;
    final resultados =
        await ref.read(ubicacionProvider.notifier).buscar(texto);
    if (mounted) setState(() => _resultadosBusqueda = resultados);
  }

  Future<void> _elegirUbicacion(Ubicacion u) async {
    await ref.read(ubicacionProvider.notifier).guardar(u);
    // Recargar la previsión para la nueva ubicación.
    ref.invalidate(previsionProvider);
    if (mounted) {
      setState(() => _resultadosBusqueda = []);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ubicación guardada: ${u.etiqueta}')),
      );
    }
  }

  Widget _seccionPerfilEstilo() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Perfil de estilo', Icons.style_outlined),
            const SizedBox(height: 4),
            const Text(
              'Opcional. El motor de recomendaciones lo tendrá en cuenta '
              'como preferencias, nunca como reglas absolutas.',
              style: TextStyle(fontSize: 12),
            ),
            const SizedBox(height: 12),
            Text('Estilos preferidos',
                style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final e in Estilo.values)
                  FilterChip(
                    label: Text(e.etiqueta),
                    selected: _perfil.estilosPreferidos.contains(e),
                    onSelected: (sel) => setState(() {
                      final nuevos = {..._perfil.estilosPreferidos};
                      sel ? nuevos.add(e) : nuevos.remove(e);
                      _perfil = _perfil.copyWith(estilosPreferidos: nuevos);
                      _guardarPerfil();
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Colores favoritos',
                style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final c in _perfil.coloresFavoritos)
                  GestureDetector(
                    onTap: () => setState(() {
                      _perfil = _perfil.copyWith(
                          coloresFavoritos: [..._perfil.coloresFavoritos]..remove(c));
                      _guardarPerfil();
                    }),
                    child: CirculoColor(color: c, tamano: 28),
                  ),
                OutlinedButton.icon(
                  onPressed: _elegirColorFavorito,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text('Colores que prefiero evitar',
                style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final c in _perfil.coloresEvitar)
                  GestureDetector(
                    onTap: () => setState(() {
                      _perfil = _perfil.copyWith(
                          coloresEvitar: [..._perfil.coloresEvitar]..remove(c));
                      _guardarPerfil();
                    }),
                    child: CirculoColor(
                        color: c, tamano: 28, seleccionado: true),
                  ),
                OutlinedButton.icon(
                  onPressed: _elegirColorEvitar,
                  icon: const Icon(Icons.add, size: 18),
                  label: const Text('Añadir'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              _perfil.formalidadHabitual == null
                  ? 'Formalidad habitual: sin definir'
                  : 'Formalidad habitual: ${_perfil.formalidadHabitual} de 5',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            Slider(
              value: (_perfil.formalidadHabitual ?? 2).toDouble(),
              min: 1,
              max: 5,
              divisions: 4,
              label: switch (_perfil.formalidadHabitual ?? 2) {
                1 => 'Muy informal',
                2 => 'Informal',
                3 => 'Versátil',
                4 => 'Formal',
                _ => 'Muy formal',
              },
              onChanged: (v) => setState(() {
                _perfil = _perfil.copyWith(formalidadHabitual: v.round());
                _guardarPerfil();
              }),
            ),
            TextButton(
              onPressed: _perfil.formalidadHabitual == null
                  ? null
                  : () => setState(() {
                        _perfil = PerfilEstilo(
                          estilosPreferidos: _perfil.estilosPreferidos,
                          coloresFavoritos: _perfil.coloresFavoritos,
                          coloresEvitar: _perfil.coloresEvitar,
                        );
                        _guardarPerfil();
                      }),
              child: const Text('Quitar formalidad habitual'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _elegirColorFavorito() async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => const DialogoPaleta(
          colorInicial: Color(0xFF1976D2), titulo: 'Color favorito'),
    );
    if (elegido == null) return;
    setState(() {
      _perfil = _perfil.copyWith(
          coloresFavoritos: [..._perfil.coloresFavoritos, elegido]);
      _guardarPerfil();
    });
  }

  Future<void> _elegirColorEvitar() async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => const DialogoPaleta(
          colorInicial: Color(0xFF8C1D18), titulo: 'Color a evitar'),
    );
    if (elegido == null) return;
    setState(() {
      _perfil = _perfil.copyWith(
          coloresEvitar: [..._perfil.coloresEvitar, elegido]);
      _guardarPerfil();
    });
  }

  Future<void> _guardarPerfil() async {
    await ref.read(ajustesRepoProvider).guardarPerfil(_perfil);
  }

  Widget _seccionPreferencias() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Preferencias de outfits', Icons.tune),
            const SizedBox(height: 4),
            Text(
              'No repetir un mismo outfit completo durante: '
              '$_diasSinRepetir días',
              style: const TextStyle(fontSize: 15),
            ),
            Slider(
              value: _diasSinRepetir.toDouble(),
              min: 7,
              max: 180,
              divisions: 173,
              label: '$_diasSinRepetir días',
              onChanged: _cargandoAjustes
                  ? null
                  : (v) => setState(() => _diasSinRepetir = v.round()),
              onChangeEnd: (v) async {
                await ref
                    .read(ajustesRepoProvider)
                    .setDiasSinRepetir(v.round());
              },
            ),
            const Text(
              'Cuando el armario no dé para más, se permitirá repetir '
              'explicándotelo.',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seccionIA() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _seccionMotorLocal(),
        const SizedBox(height: 12),
        _seccionProveedorExterno(),
      ],
    );
  }

  // ---------------------------------------------------------------------
  // Motor local (primario)
  // ---------------------------------------------------------------------

  Widget _seccionMotorLocal() {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final info = ClasificadorLocal.info;
    final estado = ClasificadorLocal.estado;
    final diagnostico = ClasificadorLocal.diagnostico;
    final ultimo = ClasificadorLocal.ultimoAnalisis;

    final (icono, color, etiqueta) = switch (estado) {
      EstadoMotorLocal.listo => (
          Icons.check_circle,
          const Color(0xFF2E7D32),
          'Cargado y verificado'
        ),
      EstadoMotorLocal.cargando => (
          Icons.hourglass_top,
          cs.tertiary,
          'Cargando…'
        ),
      EstadoMotorLocal.error => (
          Icons.error,
          cs.error,
          'Error de carga'
        ),
      EstadoMotorLocal.noIniciado => (
          Icons.power_settings_new,
          cs.onSurfaceVariant,
          'Sin inicializar'
        ),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Identificación en el dispositivo',
                Icons.memory_outlined),
            const SizedBox(height: 4),
            Text(
              'La clasificación de prendas se ejecuta íntegramente en el '
              'teléfono con un modelo ONNX incluido en la app. No se envía '
              'ninguna fotografía a Internet ni se necesita clave API.',
              style: tt.bodySmall?.copyWith(color: cs.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withValues(alpha: 0.35)),
              ),
              child: Row(
                children: [
                  Icon(icono, color: color, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      etiqueta,
                      style: tt.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: color,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: cs.surface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: cs.outlineVariant.withValues(alpha: 0.6)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.wifi_off, size: 13, color: cs.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Text('sin conexión',
                            style: tt.labelSmall
                                ?.copyWith(color: cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (estado == EstadoMotorLocal.error &&
                ClasificadorLocal.mensajeEstado != null) ...[
              const SizedBox(height: 8),
              Text(
                ClasificadorLocal.mensajeEstado!,
                style: tt.bodySmall?.copyWith(color: cs.error),
              ),
            ],
            const SizedBox(height: 12),
            _filaDato('Modelo', info.nombre),
            _filaDato('Arquitectura', info.arquitectura),
            _filaDato('Origen', info.origen),
            _filaDato('Licencia', info.licencia),
            _filaDato('Tamaño', info.tamanoLegible),
            _filaDato('Entrada', info.entrada),
            _filaDato('Salida', info.salida),
            _filaDato('Cuantización', info.cuantizacion),
            _filaDato('SHA-256', info.sha256, mono: true),
            if (ClasificadorLocal.ultimaInicializacion != null)
              _filaDato('Inicializado',
                  _formatearFecha(ClasificadorLocal.ultimaInicializacion!)),
            if (diagnostico != null) ...[
              const Divider(height: 20),
              _filaDato(
                'Diagnóstico',
                diagnostico.ok
                    ? 'OK · ${diagnostico.latencia.inMilliseconds} ms · '
                        'vector ${diagnostico.dimensionSalida}'
                    : 'Fallo · ${diagnostico.mensaje}',
                color: diagnostico.ok ? null : cs.error,
              ),
            ],
            if (ultimo != null) ...[
              const SizedBox(height: 4),
              _filaDato(
                'Último análisis',
                '${_capitalizar(ultimo.resultado)}'
                '${ultimo.confianza == null ? '' : ' · '
                    '${(ultimo.confianza! * 100).round()}%'}'
                ' · ${ultimo.latencia.inMilliseconds} ms',
              ),
              _filaDato('Momento', _formatearFecha(ultimo.momento)),
            ],
            if (ClasificadorLocal.analisisTotales > 0)
              _filaDato(
                'Rendimiento',
                '${ClasificadorLocal.analisisTotales} análisis · media '
                '${ClasificadorLocal.latenciaMedia?.inMilliseconds ?? 0} ms',
              ),
            const SizedBox(height: 12),
            Row(
              children: [
                FilledButton.icon(
                  onPressed: _verificandoMotor ? null : _verificarMotor,
                  icon: _verificandoMotor
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(estado == EstadoMotorLocal.listo
                          ? Icons.verified_outlined
                          : Icons.play_arrow),
                  label: Text(estado == EstadoMotorLocal.listo
                      ? 'Verificar de nuevo'
                      : 'Inicializar y verificar'),
                ),
                const SizedBox(width: 8),
                if (estado == EstadoMotorLocal.listo)
                  Text(
                    'Listo para identificar',
                    style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Umbral de confianza: ${(ClasificadorLocal.umbralFiable * 100).round()}% '
              'para sugerencias fiables. Por debajo se muestran hipótesis y '
              'nunca se rellena la prenda como si fuera un acierto.',
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _verificarMotor() async {
    setState(() => _verificandoMotor = true);
    final diagnostico = await ClasificadorLocal.verificar();
    if (!mounted) return;
    setState(() => _verificandoMotor = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          diagnostico.ok
              ? 'Motor local verificado en '
                  '${diagnostico.latencia.inMilliseconds} ms.'
              : 'El motor local falló: ${diagnostico.mensaje}',
        ),
      ),
    );
  }

  Widget _filaDato(String etiqueta, String valor,
      {bool mono = false, Color? color}) {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 118,
            child: Text(
              etiqueta,
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: tt.bodySmall?.copyWith(
                color: color ?? cs.onSurface,
                fontFamily: mono ? 'monospace' : null,
                fontSize: mono ? 10.5 : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatearFecha(DateTime d) {
    String dos(int v) => v.toString().padLeft(2, '0');
    return '${dos(d.day)}/${dos(d.month)}/${d.year} '
        '${dos(d.hour)}:${dos(d.minute)}:${dos(d.second)}';
  }

  String _capitalizar(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  // ---------------------------------------------------------------------
  // Proveedor externo (avanzado, independiente)
  // ---------------------------------------------------------------------

  Widget _seccionProveedorExterno() {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    final endpointHttpInseguro = _endpoint.text.trim().startsWith('http://') &&
        !(_endpoint.text.trim().startsWith('http://localhost') ||
            _endpoint.text.trim().startsWith('http://127.0.0.1'));

    return Card(
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: const Icon(Icons.cloud_outlined),
        title: const Text('Avanzado · proveedor externo'),
        subtitle: const Text('Opcional. No interviene en la identificación '
            'automática.'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: cs.tertiaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline,
                    size: 18, color: cs.onTertiaryContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'La app identifica siempre con el motor local. Esta '
                    'configuración solo conserva credenciales de un proveedor '
                    'externo para pruebas manuales: añadir una prenda nunca '
                    'las usa ni envía fotos.',
                    style: tt.labelSmall
                        ?.copyWith(color: cs.onTertiaryContainer),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'La clave se guarda en el almacenamiento seguro del sistema '
            '(cifrada), nunca en la base de datos ni en las copias.',
            style: tt.labelSmall,
          ),
          const SizedBox(height: 8),
          InputDecorator(
            decoration: const InputDecoration(
              labelText: 'Proveedor preconfigurado',
              isDense: true,
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<PresetProveedor>(
                isExpanded: true,
                isDense: true,
                hint: const Text('Elegir un proveedor…'),
                items: [
                  for (final pr in presetsProveedores)
                    DropdownMenuItem(value: pr, child: Text(pr.nombre)),
                ],
                onChanged: (pr) {
                  if (pr == null) return;
                  setState(() {
                    _endpoint.text = pr.endpoint;
                    if (pr.modelo.isNotEmpty) _modelo.text = pr.modelo;
                  });
                },
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _endpoint,
            decoration: const InputDecoration(
              labelText: 'Punto de acceso (endpoint)',
              isDense: true,
            ),
          ),
          if (endpointHttpInseguro)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  Icon(Icons.warning_amber_rounded,
                      size: 15, color: cs.error),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Endpoint sin cifrar (http): la foto y la clave '
                      'viajarían en claro. Usa https salvo en tu '
                      'propia red local.',
                      style: TextStyle(fontSize: 11, color: cs.error),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          TextField(
            controller: _modelo,
            decoration: const InputDecoration(
              labelText: 'Modelo',
              hintText: 'Ej.: gpt-4o-mini',
              isDense: true,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _clave,
            obscureText: !_iaVisible,
            decoration: InputDecoration(
              labelText: _claveGuardada.isEmpty
                  ? 'Clave API'
                  : 'Clave API (guardada: $_resumenClave)',
              isDense: true,
              helperText: _claveGuardada.isEmpty
                  ? null
                  : 'Deja vacío para conservar la clave actual.',
              suffixIcon: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_claveGuardada.isNotEmpty)
                    IconButton(
                      tooltip: 'Borrar clave guardada',
                      icon: const Icon(Icons.key_off, size: 20),
                      onPressed: _borrarClave,
                    ),
                  IconButton(
                    icon: Icon(_iaVisible
                        ? Icons.visibility_off
                        : Icons.visibility),
                    onPressed: () =>
                        setState(() => _iaVisible = !_iaVisible),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: _guardarIA,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Guardar proveedor externo'),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarIA() async {
    final config = ConfigIA(
      activado: _iaActivada,
      endpoint: _endpoint.text.trim(),
      modelo: _modelo.text.trim(),
      // Clave vacía = conservar la actual (lo gestiona el notificador).
      clave: _clave.text.trim(),
    );
    await ref.read(configIAProvider.notifier).guardar(config);
    // Refrescar el resumen en pantalla.
    final guardada = await ref.read(configIAProvider.future);
    if (mounted) {
      setState(() {
        _claveGuardada = guardada.clave;
        _clave.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Proveedor externo guardado (no se usa al identificar).')),
      );
    }
  }

  Future<void> _borrarClave() async {
    final actual = await ref.read(configIAProvider.future);
    await ref
        .read(configIAProvider.notifier)
        .guardar(actual.copyWith(clave: ''));
    if (mounted) {
      setState(() => _claveGuardada = '');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clave API borrada.')),
      );
    }
  }

  Widget _seccionPrivacidad() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Privacidad', Icons.shield_outlined),
            const SizedBox(height: 8),
            const Text(
              'Todo tu inventario, fotografías e historial se guardan '
              'únicamente en este dispositivo. Las fotografías NUNCA salen '
              'del teléfono: la identificación de prendas se ejecuta con el '
              'modelo local incluido en la app. La única conexión habitual '
              'es la previsión del tiempo. Un proveedor externo, si lo '
              'configuras en Opciones avanzadas, no se usa automáticamente '
              'ni recibe fotos al añadir prendas.',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seccionAcercaDe() {
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.champagne.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(Icons.checkroom,
                      color: AppTheme.champagne, size: 24),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TEVISTO',
                        style: tt.titleMedium?.copyWith(
                          fontFamily: 'Outfit',
                          letterSpacing: 2,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        'Armario inteligente · sin anuncios ni cuentas',
                        style: tt.labelSmall
                            ?.copyWith(color: cs.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _filaDato('Versión', BuildInfo.version),
            _filaDato('Canal', BuildInfo.canal),
            _filaDato('Commit', BuildInfo.commit, mono: true),
            _filaDato('Rama', BuildInfo.rama, mono: true),
            if (BuildInfo.fecha.isNotEmpty)
              _filaDato('Compilado', BuildInfo.fecha),
            _filaDato('Firma', BuildInfo.firma, mono: true),
            if (BuildInfo.apkSha256.isNotEmpty)
              _filaDato('APK SHA-256', BuildInfo.apkSha256, mono: true),
            const SizedBox(height: 10),
            Text(
              'Toda la identificación y los datos viven en este dispositivo. '
              'La app no crea cuentas, no muestra anuncios y no comparte tu '
              'armario.',
              style: tt.labelSmall?.copyWith(color: cs.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _seccionCopiaSeguridad() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Copia de seguridad', Icons.backup_outlined),
            const SizedBox(height: 8),
            const Text(
              'Exporta todo el armario (fichas, outfits, ajustes y '
              'fotografías) en un archivo ZIP. El mismo archivo sirve para '
              'restaurar aquí o importar en otro dispositivo (Windows o '
              'Android). Las claves API NUNCA se incluyen en la copia.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            SwitchListTile(
              key: const Key('backup-mensual'),
              contentPadding: EdgeInsets.zero,
              value: _backupMensual,
              onChanged: _cargandoAjustes
                  ? null
                  : (v) async {
                      setState(() => _backupMensual = v);
                      await ref
                          .read(ajustesRepoProvider)
                          .guardarBackupMensualActivado(v);
                    },
              title: const Text('Copia automática mensual'),
              subtitle: Text(
                _backupMensual
                    ? (_ultimoBackupMensual == null
                        ? 'Se creará una copia la próxima vez que abras la app '
                            'este mes.'
                        : 'Última copia automática: $_ultimoBackupMensual')
                    : 'Desactivada. Puedes exportar una copia manual cuando '
                        'quieras.',
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('exportar-copia'),
                  onPressed: _exportando ? null : _exportarCopia,
                  icon: _exportando
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2))
                      : const Icon(Icons.save_alt),
                  label: const Text('Exportar copia'),
                ),
                OutlinedButton.icon(
                  key: const Key('restaurar-copia'),
                  onPressed: _exportando ? null : _restaurarCopia,
                  icon: const Icon(Icons.restore),
                  label: const Text('Restaurar copia'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            const Text(
              'Tras exportar puedes guardar el ZIP en Descargas, en una '
              'carpeta de tu nube o enviarlo a otro dispositivo para '
              'restaurarlo allí con «Restaurar copia».',
              style: TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportarCopia() async {
    setState(() => _exportando = true);
    String ruta;
    try {
      ruta = await ref.read(copiaSeguridadProvider).exportar();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo exportar: $e')),
        );
      }
      return;
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
    if (!mounted) return;

    final guardar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Copia de seguridad creada'),
        content: Text(
          'Archivo ZIP:\n$ruta\n\nPuedes guardarlo en Descargas o en una '
          'carpeta de tu nube para transferirlo a otro dispositivo.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cerrar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.of(context).pop(true),
            icon: const Icon(Icons.folder_open),
            label: const Text('Guardar en…'),
          ),
        ],
      ),
    );
    if (guardar == true) {
      await _guardarCopiaComo(ruta);
      try {
        final ultimo =
            await ref.read(ajustesRepoProvider).leerUltimoBackupMensual();
        if (mounted) setState(() => _ultimoBackupMensual = ultimo);
      } catch (_) {}
    }
  }

  /// Abre el selector del sistema para guardar el ZIP en una ubicación
  /// visible (Descargas, nube, etc.) y que se pueda transferir fácilmente.
  Future<void> _guardarCopiaComo(String ruta) async {
    try {
      final archivo = File(ruta);
      final bytes = await archivo.readAsBytes();
      final destino = await FilePicker.saveFile(
        dialogTitle: 'Guardar copia de seguridad de TEVISTO',
        fileName: p.basename(ruta),
        bytes: bytes,
      );
      if (!mounted) return;
      if (destino != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Copia guardada en:\n$destino')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No se pudo abrir el selector de archivos: $e\n'
              'La copia sigue disponible en:\n$ruta',
            ),
          ),
        );
      }
    }
  }

  Future<void> _restaurarCopia() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Restaurar copia de seguridad?'),
        content: const Text(
            'Se sustituirán TODOS los datos actuales (prendas, outfits y '
            'ajustes) por los de la copia. Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;

    try {
      final archivos = await FilePicker.pickFiles(type: FileType.any);
      if (archivos.isEmpty) return;
      final ruta = archivos.first.path;
      if (ruta == null) return;

      setState(() => _exportando = true);
      final resultado =
          await ref.read(copiaSeguridadProvider).restaurar(ruta);

      // Refrescar todo lo que depende de la base de datos.
      ref.invalidate(totalPrendasProvider);
      ref.invalidate(historialProvider);
      ref.invalidate(planificadosProvider);
      ref.invalidate(outfitDiarioProvider);
      ref.invalidate(configIAProvider);
      ref.invalidate(ubicacionProvider);
      ref.invalidate(previsionProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                'Restaurado: ${resultado.prendas} prendas y '
                '${resultado.conjuntos} outfits.'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo restaurar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportando = false);
    }
  }
}
