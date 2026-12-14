import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/avatar_repository.dart';
import '../../data/services/pose_service.dart';
import '../../domain/avatar/medidas.dart';
import '../../domain/avatar/medidas_desde_pose.dart';
import '../../providers/app_providers.dart';

/// Mi Avatar: medidas corporales orientativas del usuario, silueta de
/// proporciones y recomendación de tallas.
///
/// Privacidad: solo se guardan números en centímetros tras un
/// consentimiento explícito. Las fotos del escaneo no se conservan; el
/// avatar se borra completo desde esta pantalla.
class AvatarScreen extends ConsumerWidget {
  const AvatarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(avatarProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Mi avatar')),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: context.tokens.anchoContenido),
          child: estado.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('No se pudo cargar tu avatar: $e'),
            ),
            data: (avatar) => avatar == null
                ? _IntroduccionAvatar(
                    alCrear: () async {
                      await showModalBottomSheet<void>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        builder: (_) => const _HojaEditarAvatar(),
                      );
                    },
                    alEstimar: () async {
                      final altura = await _pedirAltura(context);
                      if (altura != null && context.mounted) {
                        await estimarDesdeFoto(
                          context,
                          ref,
                          alturaActual: altura,
                        );
                      }
                    },
                  )
                : _AvatarExistente(avatar: avatar),
          ),
        ),
      ),
    );
  }

  /// Pide la altura antes de escanear si todavía no hay avatar.
  Future<double?> _pedirAltura(BuildContext context) async {
    final controlador = TextEditingController();
    final resultado = await showDialog<double>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tu altura'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Necesito tu altura (cm) para convertir los píxeles de la '
              'foto a centímetros reales.',
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controlador,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Altura (cm)',
                hintText: '178',
              ),
              autofocus: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () {
              final v = double.tryParse(
                controlador.text.trim().replaceAll(',', '.'),
              );
              if (v != null && v >= 100 && v <= 250) {
                Navigator.of(context).pop(v);
              }
            },
            child: const Text('Continuar'),
          ),
        ],
      ),
    );
    return resultado;
  }
}

// ------------------------------ Presentación --------------------------------

/// Flujo de estimación: cámara (o galería en Windows) → pose local
/// (RTMW, Apache-2.0, en el dispositivo) → medidas pre-rellenadas.
///
/// La FOTO NUNCA se guarda: se procesa en memoria y se descarta.
Future<void> estimarDesdeFoto(
  BuildContext context,
  WidgetRef ref, {
  required double? alturaActual,
}) async {
  final picker = ImagePicker();
  final XFile? foto;
  try {
    foto = await picker.pickImage(
      source: Theme.of(context).platform == TargetPlatform.windows
          ? ImageSource.gallery
          : ImageSource.camera,
      maxWidth: 1600,
      imageQuality: 85,
    );
  } catch (_) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo abrir la cámara o la galería.'),
        ),
      );
    }
    return;
  }
  if (foto == null || !context.mounted) return;

  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const AlertDialog(
      content: Row(
        children: [
          CircularProgressIndicator(),
          SizedBox(width: 16),
          Expanded(child: Text('Analizando tu postura en el dispositivo…')),
        ],
      ),
    ),
  );

  final servicio = await PoseService.cargar();
  final bytes = await foto.readAsBytes();
  if (servicio == null) {
    if (context.mounted) Navigator.of(context).pop();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('El motor de pose no está disponible en este momento.'),
        ),
      );
    }
    return;
  }

  final pose = servicio.analizar(bytes);
  final altura = alturaActual;
  if (altura == null || altura < 100 || altura > 250) {
    if (context.mounted) Navigator.of(context).pop();
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Indica primero tu altura en cm para poder escalar la '
            'estimación.',
          ),
        ),
      );
    }
    return;
  }

  final estimacion = pose == null
      ? null
      : MedidasDesdePose.calcular(pose, altura);
  if (context.mounted) Navigator.of(context).pop();

  if (!context.mounted) return;
  if (estimacion == null) {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('No se pudo estimar'),
        content: const Text(
          'No detecté una persona de cuerpo entero de pie y de frente.\n\n'
          'Consejos: colócate a 2-3 metros, cuerpo completo visible de '
          'la cabeza a los pies, buena luz y brazos ligeramente '
          'separados del torso.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
    return;
  }

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _HojaEditarAvatar(
      medidasIniciales: estimacion.medidas,
      origenesIniciales: estimacion.origenes,
      notas: estimacion.notas,
    ),
  );
}

class _IntroduccionAvatar extends StatelessWidget {
  const _IntroduccionAvatar({required this.alCrear, required this.alEstimar});

  final VoidCallback alCrear;
  final VoidCallback alEstimar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: oscuro
                  ? const [Color(0xFF1E2026), Color(0xFF14161A)]
                  : const [Color(0xFFFFFFFF), Color(0xFFF6F2EC)],
            ),
            border: Border.all(
              color: oscuro
                  ? AppTheme.borde
                  : AppTheme.champagne.withValues(alpha: 0.22),
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppTheme.champagne.withValues(alpha: 0.12),
                  border: Border.all(
                    color: AppTheme.champagne.withValues(alpha: 0.4),
                  ),
                ),
                child: const Icon(
                  Icons.accessibility_new,
                  size: 44,
                  color: AppTheme.champagne,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Tu avatar de medidas',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Guarda tus medidas corporales (altura, hombros, cintura, '
                'cadera…) para que TEVISTO pueda orientarte con la talla al '
                'probar prendas y compararlas con tu armario.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: esquema.onSurfaceVariant, height: 1.45),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _puntoPrivacidad(
                  context,
                  Icons.privacy_tip_outlined,
                  'Solo números',
                  'No se guardan fotografías del cuerpo: únicamente las '
                      'medidas en centímetros que confirmes.',
                ),
                const SizedBox(height: 10),
                _puntoPrivacidad(
                  context,
                  Icons.lock_outline,
                  'En tu dispositivo',
                  'Todo vive en tu base de datos local y NUNCA viaja en '
                      'las copias de seguridad del armario.',
                ),
                const SizedBox(height: 10),
                _puntoPrivacidad(
                  context,
                  Icons.delete_outline,
                  'Borrado completo',
                  'Puedes eliminar tu avatar cuando quieras, sin dejar '
                      'copia.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: alEstimar,
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Escanearme con una foto'),
        ),
        const SizedBox(height: 6),
        Text(
          'Tu foto se analiza en el dispositivo y NO se guarda: solo '
          'quedan los números que confirmes.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.labelSmall
              ?.copyWith(color: esquema.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: alCrear,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Prefiero poner mis medidas a mano'),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _puntoPrivacidad(
    BuildContext context,
    IconData icono,
    String titulo,
    String texto,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(texto, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ],
    );
  }
}

// ------------------------------- Avatar vivo --------------------------------

class _AvatarExistente extends ConsumerWidget {
  const _AvatarExistente({required this.avatar});

  final AvatarConConfianza avatar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final medidas = ref.read(avatarRepoProvider).aMedidas(avatar.avatar);
    final motor = const MotorTallas();
    final recomendacionSuperior = motor.recomendarSuperior(medidas);
    final recomendacionPantalon = motor.recomendarPantalon(medidas);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tus medidas',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(
                            'Actualizado el '
                            '${avatar.avatar.actualizado.day}/'
                            '${avatar.avatar.actualizado.month}/'
                            '${avatar.avatar.actualizado.year}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Escanearme de nuevo',
                      icon: const Icon(Icons.photo_camera_outlined),
                      onPressed: () async {
                        await estimarDesdeFoto(
                          context,
                          ref,
                          alturaActual: medidas.altura,
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Editar medidas',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () async {
                        await showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: (_) => const _HojaEditarAvatar(),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SizedBox(height: 320, child: SiluetaAvatar(medidas: medidas)),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.verified_user_outlined,
                      size: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Previsualización de proporciones (estimada)',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        _fichaMedidas(context, medidas),
        const SizedBox(height: 16),
        _tarjetaRecomendacion(context, 'Talla superior', recomendacionSuperior),
        const SizedBox(height: 12),
        _tarjetaRecomendacion(context, 'Talla pantalón', recomendacionPantalon),
        const SizedBox(height: 16),
        Card(
          child: ListTile(
            leading: const Icon(Icons.delete_outline),
            title: const Text('Eliminar mi avatar'),
            subtitle: const Text('Borra todas tus medidas corporales'),
            onTap: () => _confirmarEliminar(context, ref),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _fichaMedidas(BuildContext context, MedidasCorporales m) {
    final origenesReales = avatar.origenes;
    final origenes = <String, OrigenMedida>{
      'Altura': origenesReales['altura'] ?? OrigenMedida.usuario,
      'Pecho':
          origenesReales['pecho'] ??
          (m.pecho != null ? OrigenMedida.usuario : OrigenMedida.inferida),
      'Cintura':
          origenesReales['cintura'] ??
          (m.cintura != null ? OrigenMedida.usuario : OrigenMedida.inferida),
      'Cadera':
          origenesReales['cadera'] ??
          (m.cadera != null ? OrigenMedida.usuario : OrigenMedida.inferida),
      'Hombros':
          origenesReales['hombros'] ??
          (m.hombros != null ? OrigenMedida.usuario : OrigenMedida.inferida),
      'Manga':
          origenesReales['manga'] ??
          (m.manga != null ? OrigenMedida.usuario : OrigenMedida.inferida),
      'Pierna':
          origenesReales['pierna'] ??
          (m.pierna != null ? OrigenMedida.usuario : OrigenMedida.inferida),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Medidas', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 10),
            for (final e in origenes.entries)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 92,
                      child: Text(
                        e.key,
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _valorDe(m, e.key) ?? 'No registrada',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: e.value == OrigenMedida.usuario
                              ? Theme.of(context).colorScheme.onSurface
                              : Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Chip(
                      label: Text(
                        e.value.etiqueta,
                        style: const TextStyle(fontSize: 11),
                      ),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  String? _valorDe(MedidasCorporales m, String campo) {
    String? formato(double? valor) =>
        valor == null ? null : '${valor.toStringAsFixed(0)} cm';
    return switch (campo) {
      'Altura' => '${m.altura.toStringAsFixed(0)} cm',
      'Pecho' => formato(m.pecho),
      'Cintura' => formato(m.cintura),
      'Cadera' => formato(m.cadera),
      'Hombros' => formato(m.hombros),
      'Manga' => formato(m.manga),
      'Pierna' => formato(m.pierna),
      _ => null,
    };
  }

  Widget _tarjetaRecomendacion(
    BuildContext context,
    String titulo,
    RecomendacionTalla? rec,
  ) {
    if (rec == null) return const SizedBox.shrink();
    final confianza = (rec.confianza * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    titulo,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Chip(
                  label: Text(
                    rec.talla,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primaryContainer,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                if (rec.tallaAlternativa != null) ...[
                  const SizedBox(width: 8),
                  Text(
                    'o ${rec.tallaAlternativa}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: rec.confianza,
                      minHeight: 5,
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .surfaceContainerHighest
                          .withValues(alpha: 0.5),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'Confianza $confianza%',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final e in rec.explicaciones)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 3),
                      child: Icon(Icons.info_outline, size: 13),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        e,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarEliminar(BuildContext context, WidgetRef ref) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar tu avatar?'),
        content: const Text(
          'Se borran TODAS tus medidas corporales de este dispositivo. '
          'No se puede recuperar.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado == true) {
      await ref.read(avatarRepoProvider).eliminar();
      ref.invalidate(avatarProvider);
    }
  }
}

// ------------------------------ Hoja de edición ------------------------------

/// Hoja modal para crear o actualizar las medidas, con consentimiento.
class _HojaEditarAvatar extends ConsumerStatefulWidget {
  const _HojaEditarAvatar({
    this.medidasIniciales,
    this.origenesIniciales,
    this.notas = const [],
  });

  /// Medidas pre-rellenas (p. ej. estimadas desde foto) y su origen.
  final MedidasCorporales? medidasIniciales;
  final Map<String, OrigenMedida>? origenesIniciales;
  final List<String> notas;

  @override
  ConsumerState<_HojaEditarAvatar> createState() => _HojaEditarAvatarState();
}

class _HojaEditarAvatarState extends ConsumerState<_HojaEditarAvatar> {
  final _controladores = <String, TextEditingController>{};
  bool _consentimiento = false;
  late Map<String, OrigenMedida> _origenes;

  @override
  void initState() {
    super.initState();
    _origenes =
        widget.origenesIniciales ??
        {
          'altura': OrigenMedida.usuario,
          'pecho': OrigenMedida.usuario,
          'cintura': OrigenMedida.usuario,
          'cadera': OrigenMedida.usuario,
          'hombros': OrigenMedida.usuario,
          'manga': OrigenMedida.usuario,
          'pierna': OrigenMedida.usuario,
        };
    final iniciales = widget.medidasIniciales;
    if (iniciales != null) {
      _controladores['altura'] = TextEditingController(
        text: iniciales.altura.toStringAsFixed(0),
      );
      _controladores['pecho'] = TextEditingController(
        text: iniciales.pecho?.toStringAsFixed(0) ?? '',
      );
      _controladores['cintura'] = TextEditingController(
        text: iniciales.cintura?.toStringAsFixed(0) ?? '',
      );
      _controladores['cadera'] = TextEditingController(
        text: iniciales.cadera?.toStringAsFixed(0) ?? '',
      );
      _controladores['hombros'] = TextEditingController(
        text: iniciales.hombros?.toStringAsFixed(0) ?? '',
      );
      _controladores['manga'] = TextEditingController(
        text: iniciales.manga?.toStringAsFixed(0) ?? '',
      );
      _controladores['pierna'] = TextEditingController(
        text: iniciales.pierna?.toStringAsFixed(0) ?? '',
      );
      _consentimiento = false; // el usuario debe aceptar explícitamente antes
      // de guardar; la estimación no se almacena sin su consentimiento.
    } else {
      for (final (campo, _, _) in _campos) {
        _controladores[campo] = TextEditingController();
      }
      _cargarDesdeBD();
    }
  }

  Future<void> _cargarDesdeBD() async {
    final repo = ref.read(avatarRepoProvider);
    final avatar = await repo.obtener();
    if (!mounted || avatar == null) return;
    final m = repo.aMedidas(avatar.avatar);
    setState(() {
      _controladores['altura']?.text = m.altura.toStringAsFixed(0);
      _controladores['pecho']?.text = m.pecho?.toStringAsFixed(0) ?? '';
      _controladores['cintura']?.text = m.cintura?.toStringAsFixed(0) ?? '';
      _controladores['cadera']?.text = m.cadera?.toStringAsFixed(0) ?? '';
      _controladores['hombros']?.text = m.hombros?.toStringAsFixed(0) ?? '';
      _controladores['manga']?.text = m.manga?.toStringAsFixed(0) ?? '';
      _controladores['pierna']?.text = m.pierna?.toStringAsFixed(0) ?? '';
      _consentimiento = avatar.avatar.consentimiento;
      _origenes = avatar.origenes.isEmpty
          ? _origenes
          : {
              for (final e in avatar.origenes.entries) e.key: e.value,
              'altura': _origenes['altura'] ?? OrigenMedida.usuario,
            };
    });
  }

  static const _campos = [
    ('altura', 'Altura (cm)', '178'),
    ('pecho', 'Pecho (cm)', '98'),
    ('cintura', 'Cintura (cm)', '85'),
    ('cadera', 'Cadera (cm)', '97'),
    ('hombros', 'Hombros (cm)', '45'),
    ('manga', 'Manga (cm)', '63'),
    ('pierna', 'Pierna (cm)', '103'),
  ];

  @override
  void dispose() {
    for (final c in _controladores.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Mis medidas', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Introduce las que conozcas. Las medidas que tú registras '
              '(con cinta métrica) son las más fiables.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            if (widget.notas.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHigh
                      .withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final n in widget.notas)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          n,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            for (final (campo, etiqueta, _) in _campos)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TextField(
                  controller: _controladores[campo],
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(labelText: etiqueta),
                ),
              ),
            CheckboxListTile(
              value: _consentimiento,
              onChanged: (v) => setState(() => _consentimiento = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Consiento guardar estas medidas corporales en este '
                'dispositivo',
                style: TextStyle(fontSize: 13),
              ),
              subtitle: const Text(
                'Se guardan solo números, nunca fotos, y no viajan en las '
                'copias de seguridad.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _consentimiento ? _guardar : null,
                icon: const Icon(Icons.check),
                label: const Text('Guardar medidas'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _guardar() async {
    double? valorDe(String campo) {
      final texto = _controladores[campo]?.text.trim() ?? '';
      if (texto.isEmpty) return null;
      return double.tryParse(texto.replaceAll(',', '.'));
    }

    final altura = valorDe('altura');
    if (altura == null || altura < 100 || altura > 250) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('La altura es obligatoria (entre 100 y 250 cm).'),
        ),
      );
      return;
    }

    final medidas = MedidasCorporales(
      altura: altura,
      pecho: valorDe('pecho'),
      cintura: valorDe('cintura'),
      cadera: valorDe('cadera'),
      hombros: valorDe('hombros'),
      manga: valorDe('manga'),
      pierna: valorDe('pierna'),
    );

    // Origen: la altura siempre la declara el usuario; el resto conserva
    // el origen con el que llegó a la hoja (usuario, estimada o inferida).
    final origenes = <String, OrigenMedida>{
      ..._origenes,
      'altura': OrigenMedida.usuario,
    };

    await ref
        .read(avatarRepoProvider)
        .guardar(medidas, origenes, _consentimiento);
    ref.invalidate(avatarProvider);
    if (mounted) Navigator.of(context).pop();
  }
}

// ------------------------------ Silueta 2D -----------------------------------

/// Dibujo la silueta paramétrica con las medidas reales del usuario.
///
/// Es una PREVISUALIZACIÓN DE PROPORCIONES (anchuras relativas escaladas
/// por la altura), no una reconstrucción del cuerpo: así se etiqueta en
/// pantalla. Vistas 3D y realismo fotográfico quedan fuera del MVP.
class SiluetaAvatar extends StatelessWidget {
  const SiluetaAvatar({super.key, required this.medidas});

  final MedidasCorporales medidas;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _SiluetaPainter(
        color: Theme.of(context).colorScheme.primary,
        colorFondo: Theme.of(context).colorScheme.surfaceContainerLow,
        colorTexto: Theme.of(context).colorScheme.onSurfaceVariant,
        medidas: medidas,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _SiluetaPainter extends CustomPainter {
  _SiluetaPainter({
    required this.color,
    required this.colorFondo,
    required this.colorTexto,
    required this.medidas,
  });

  final Color color;
  final Color colorFondo;
  final Color colorTexto;
  final MedidasCorporales medidas;

  @override
  void paint(Canvas canvas, Size size) {
    final alturaPx = size.height * 0.92;
    final baseY = size.height * 0.96;
    final centroX = size.width / 2;

    // Proporciones: cada anchura relativa a la altura del usuario. Si no
    // hay medida, se usa la proporción media de población (etiquetada).
    double esc(double? cm, double proporcionMedia) =>
        ((cm ?? medidas.altura * proporcionMedia) / medidas.altura) * alturaPx;

    final hombrosPx = esc(medidas.hombros, 0.245);
    final pechoPx = esc(medidas.pecho, 0.265);
    final cinturaPx = esc(medidas.cintura, 0.225);
    final caderaPx = esc(medidas.cadera, 0.255);

    final yCabeza = baseY - alturaPx;
    final radioCabeza = alturaPx * 0.065;
    final yHombros = yCabeza + radioCabeza * 2.6;
    final yCintura = yHombros + alturaPx * 0.20;
    final yCadera = yCintura + alturaPx * 0.13;
    final yRodilla = yCadera + alturaPx * 0.25;

    final pintura = Paint()
      ..color = color.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final borde = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;

    // Torso con curvas entre hombros, pecho, cintura y cadera.
    final torso = Path()
      ..moveTo(centroX - hombrosPx / 2, yHombros)
      ..cubicTo(
        centroX - pechoPx / 2,
        yHombros + alturaPx * 0.07,
        centroX - cinturaPx / 2,
        yCintura - alturaPx * 0.06,
        centroX - cinturaPx / 2,
        yCintura,
      )
      ..cubicTo(
        centroX - cinturaPx / 2,
        yCintura + alturaPx * 0.06,
        centroX - caderaPx / 2,
        yCadera - alturaPx * 0.05,
        centroX - caderaPx / 2,
        yCadera,
      )
      ..lineTo(centroX + caderaPx / 2, yCadera)
      ..cubicTo(
        centroX + cinturaPx / 2,
        yCadera - alturaPx * 0.05,
        centroX + cinturaPx / 2,
        yCintura + alturaPx * 0.06,
        centroX + cinturaPx / 2,
        yCintura,
      )
      ..cubicTo(
        centroX + cinturaPx / 2,
        yCintura - alturaPx * 0.06,
        centroX + pechoPx / 2,
        yHombros + alturaPx * 0.07,
        centroX + hombrosPx / 2,
        yHombros,
      )
      ..close();
    canvas.drawPath(torso, pintura);
    canvas.drawPath(torso, borde);

    // Cabeza.
    canvas.drawCircle(
      Offset(centroX, yCabeza + radioCabeza),
      radioCabeza,
      pintura,
    );
    canvas.drawCircle(
      Offset(centroX, yCabeza + radioCabeza),
      radioCabeza,
      borde,
    );

    // Piernas: dos formas trapezoidales.
    final pierna = Paint()..color = color.withValues(alpha: 0.22);
    final anchoMuslo = caderaPx / 2 * 0.72;
    for (final lado in [-1.0, 1.0]) {
      final x = centroX + lado * caderaPx / 4;
      final camino = Path()
        ..moveTo(x - anchoMuslo / 2, yCadera)
        ..lineTo(x + anchoMuslo / 2, yCadera)
        ..lineTo(x + anchoMuslo * 0.35, baseY)
        ..lineTo(x - anchoMuslo * 0.35, baseY)
        ..close();
      canvas.drawPath(camino, pierna);
      canvas.drawPath(camino, borde);
    }

    // Brazos: líneas a los lados.
    final brazos = Paint()
      ..color = color
      ..strokeWidth = alturaPx * 0.035
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(centroX - hombrosPx / 2, yHombros + 4),
      Offset(
        centroX - hombrosPx / 2 - hombrosPx * 0.18,
        yRodilla - alturaPx * 0.08,
      ),
      brazos,
    );
    canvas.drawLine(
      Offset(centroX + hombrosPx / 2, yHombros + 4),
      Offset(
        centroX + hombrosPx / 2 + hombrosPx * 0.18,
        yRodilla - alturaPx * 0.08,
      ),
      brazos,
    );

    // Guías con las medidas.
    final texto = TextPainter(
      text: TextSpan(
        text: '${medidas.altura.toStringAsFixed(0)} cm',
        style: TextStyle(fontSize: 12, color: colorTexto),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    texto.paint(canvas, Offset(centroX - texto.width / 2, yCabeza - 20));

    final guia = Paint()
      ..color = colorTexto.withValues(alpha: 0.5)
      ..strokeWidth = 1
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(12, baseY), Offset(12, yCabeza), guia);
  }

  @override
  bool shouldRepaint(covariant _SiluetaPainter old) =>
      old.medidas != medidas || old.color != color;
}
