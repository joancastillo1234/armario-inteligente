import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/meteo_service.dart';
import '../../data/services/reconocimiento_service.dart';
import '../../domain/models/enums.dart';
import '../../domain/outfit/perfil_estilo.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/dialogo_paleta.dart';
import 'avatar_screen.dart';
import 'historial_screen.dart';
import 'maleta_screen.dart';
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
  int _diasSinRepetir = 60;
  bool _cargandoAjustes = true;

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
            _cabeceraPerfil(context, ref),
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
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  /// Cabecera de perfil: monograma, nombre y tamaño real del armario.
  Widget _cabeceraPerfil(BuildContext context, WidgetRef ref) {
    final total = ref.watch(totalPrendasProvider).value ?? 0;
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: (oscuro ? Colors.white : Colors.brown)
            .withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: (oscuro ? Colors.white : Colors.brown).withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: esquema.primary,
            foregroundColor: esquema.onPrimary,
            child: const Text(
              'JC',
              style: TextStyle(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w800,
                fontSize: 20,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Joan Castillo',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w700,
                        color: esquema.onSurface,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  total == 1 ? 'Mi armario · 1 prenda'
                      : 'Mi armario · $total prendas',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: esquema.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Accesos a pantallas fuera de la navegación principal.
  Widget _seccionAccesos(BuildContext context) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.accessibility_new),
            title: const Text('Mi avatar'),
            subtitle: const Text('Medidas corporales y tallas'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AvatarScreen()),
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
            title: const Text('Estadísticas de rotación'),
            subtitle: const Text('Uso, sin estrenar y duplicados'),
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
        Text(texto,
            style:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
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
    final endpointHttpInseguro = _endpoint.text.trim().startsWith('http://') &&
        !(_endpoint.text.trim().startsWith('http://localhost') ||
            _endpoint.text.trim().startsWith('http://127.0.0.1'));

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _tituloSeccion('Identificación con IA', Icons.auto_awesome),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Activar identificación de prendas'),
              subtitle: const Text(
                  'Al añadir una foto se analizará automáticamente. '
                  'Requiere conexión (o un servicio local como Ollama).'),
              value: _iaActivada,
              onChanged: _cargandoAjustes
                  ? null
                  : (v) => setState(() => _iaActivada = v),
            ),
            if (_iaActivada) ...[
              const Text(
                'La clave se guarda en el almacenamiento seguro del '
                'sistema (cifrada), nunca en la base de datos ni en las '
                'copias de seguridad.',
                style: TextStyle(fontSize: 12),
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
                        DropdownMenuItem(
                            value: pr, child: Text(pr.nombre)),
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
                          size: 15,
                          color: Theme.of(context).colorScheme.error),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Endpoint sin cifrar (http): la foto y la clave '
                          'viajarían en claro. Usa https salvo en tu '
                          'propia red local.',
                          style: TextStyle(
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.error),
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
                label: const Text('Guardar configuración de IA'),
              ),
            ],
          ],
        ),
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
        const SnackBar(content: Text('Configuración de IA guardada.')),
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
              'únicamente en este dispositivo. Solo se envía a Internet lo '
              'estrictamente necesario: la previsión del tiempo y, si '
              'tienes la IA activada, las fotografías que añadas se envían '
              'ÚNICAMENTE al proveedor que configures (nunca a ningún otro '
              'servicio). Sin IA activada, ninguna foto sale del '
              'dispositivo.',
              style: TextStyle(fontSize: 13),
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
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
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
                  onPressed: _exportando ? null : _restaurarCopia,
                  icon: const Icon(Icons.restore),
                  label: const Text('Restaurar copia'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _exportarCopia() async {
    setState(() => _exportando = true);
    try {
      final ruta = await ref.read(copiaSeguridadProvider).exportar();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Copia creada:\n$ruta')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo exportar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _exportando = false);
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
