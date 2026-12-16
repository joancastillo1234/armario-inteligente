import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/repositories/avatar_repository.dart';
import '../../data/services/pose_service.dart';
import '../../domain/avatar/medidas.dart';
import '../../domain/avatar/medidas_desde_pose.dart';
import '../../domain/avatar/pose_foto.dart';
import '../../providers/app_providers.dart';
import '../widgets/avatar_foto_view.dart';
import 'probador_screen.dart';

/// MI AVATAR: tu cuerpo REAL como avatar 2D.
///
/// - Subes una o varias fotos de tu cuerpo (frontal, lateral, espalda):
///   esa foto ES el avatar, sin siluetas inventadas.
/// - Las medidas las escribes TÚ (con cinta métrica): son la fuente
///   principal y nunca se sobreescriben solas.
/// - La estimación desde foto es solo una ayuda orientativa, marcada
///   como tal; nada se guarda sin tu consentimiento explícito.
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
                      await _abrirHojaMedidas(context);
                    },
                    alAnadirFoto: () async {
                      await _abrirHojaNuevaFoto(context, ref);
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

  Future<void> _abrirHojaMedidas(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _HojaEditarAvatar(),
    );
  }

  Future<void> _abrirHojaNuevaFoto(
    BuildContext context,
    WidgetRef ref,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => const _HojaNuevaFoto(),
    );
    if (context.mounted) ref.invalidate(avatarProvider);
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

class _IntroduccionAvatar extends StatelessWidget {
  const _IntroduccionAvatar({
    required this.alCrear,
    required this.alAnadirFoto,
    required this.alEstimar,
  });

  final VoidCallback alCrear;
  final VoidCallback alAnadirFoto;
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
                  Icons.portrait_rounded,
                  size: 44,
                  color: AppTheme.champagne,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Tu cuerpo es el avatar',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontFamily: 'Outfit',
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Sube una foto de tu cuerpo (frontal y, si quieres, de '
                'lado y de espalda) y TEVISTO la usará tal cual para '
                'probarte conjuntos y orientarte con la talla. Sin '
                'maniquíes: tu cuerpo real, solo en tu dispositivo.',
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
                _punto(
                  context,
                  Icons.photo_outlined,
                  'Tu foto es el avatar',
                  'El cuerpo que verás en el probador es el de tu '
                      'fotografía, no un dibujo inventado.',
                ),
                const SizedBox(height: 10),
                _punto(
                  context,
                  Icons.straighten,
                  'Tus medidas mandan',
                  'Las medidas que escribes con cinta métrica son la '
                      'fuente principal. La estimación desde foto es solo '
                      'una ayuda, y se etiqueta como tal.',
                ),
                const SizedBox(height: 10),
                _punto(
                  context,
                  Icons.lock_outline,
                  'En tu dispositivo',
                  'Fotos y medidas viven en tu móvil y no viajan en las '
                      'copias de seguridad del armario. Puedes borrarlo '
                      'todo cuando quieras.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: alAnadirFoto,
          icon: const Icon(Icons.add_a_photo_outlined),
          label: const Text('Subir mi foto de cuerpo'),
        ),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: alCrear,
          icon: const Icon(Icons.edit_outlined),
          label: const Text('Poner mis medidas a mano'),
        ),
        const SizedBox(height: 6),
        TextButton.icon(
          onPressed: alEstimar,
          icon: const Icon(Icons.auto_fix_high_outlined, size: 18),
          label: const Text('Estimar medidas desde una foto (orientativo)'),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _punto(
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

class _AvatarExistente extends ConsumerStatefulWidget {
  const _AvatarExistente({required this.avatar});

  final AvatarConConfianza avatar;

  @override
  ConsumerState<_AvatarExistente> createState() => _AvatarExistenteState();
}

class _AvatarExistenteState extends ConsumerState<_AvatarExistente> {
  String? _anguloSeleccionado;

  AvatarConConfianza get avatar => widget.avatar;

  /// Ángulo visible: el elegido por el usuario o el primero disponible.
  String get _anguloActual {
    final elegido = _anguloSeleccionado;
    if (elegido != null && avatar.fotoDe(elegido) != null) return elegido;
    for (final a in const ['frontal', 'lateral', 'espalda']) {
      if (avatar.fotoDe(a) != null) return a;
    }
    return avatar.fotos.isEmpty ? 'frontal' : avatar.fotos.first.angulo;
  }

  @override
  Widget build(BuildContext context) {
    final medidas = ref.read(avatarRepoProvider).aMedidas(avatar.avatar);
    final motor = const MotorTallas();
    final recomendacionSuperior = motor.recomendarSuperior(medidas);
    final recomendacionPantalon = motor.recomendarPantalon(medidas);
    final foto = avatar.fotoDe(_anguloActual) ?? avatar.fotoPrincipal;
    final pose = avatar.poseDe(foto);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Banner honesto SIEMPRE visible.
        _bannerMedidas(context),
        const SizedBox(height: 16),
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
                      tooltip: 'Editar medidas',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () async {
                        await showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: (_) => const _HojaEditarAvatar(),
                        );
                        if (context.mounted) {
                          ref.invalidate(avatarProvider);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Selector de ángulo de las fotos subidas.
                if (avatar.tieneFotos) ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final angulo in const [
                        'frontal',
                        'lateral',
                        'espalda',
                      ])
                        _chipAngulo(context, angulo),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                if (foto != null)
                  AspectRatio(
                    aspectRatio: 3 / 4,
                    child: AvatarFotoView(
                      ruta: foto.fotoPath,
                      pose: pose,
                      medidas: medidas,
                      mostrarGuias: true,
                      hijo: pose == null
                          ? null
                          : Align(
                              alignment: Alignment.bottomRight,
                              child: Container(
                                margin: const EdgeInsets.all(8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.5),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'Guías según tu pose detectada',
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                    ),
                  )
                else ...[
                  SizedBox(height: 320, child: SiluetaAvatar(medidas: medidas)),
                  const SizedBox(height: 8),
                  Text(
                    'Avatar genérico de proporciones (no eres tú): sube una '
                    'foto de tu cuerpo para verte de verdad.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => _abrirHojaNuevaFoto(context, ref),
                        icon: const Icon(Icons.add_a_photo_outlined, size: 18),
                        label: Text(
                          avatar.tieneFotos
                              ? 'Cambiar / añadir foto'
                              : 'Subir mi foto',
                        ),
                      ),
                    ),
                    if (avatar.tieneFotos) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Quitar esta foto',
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _eliminarFoto(context, ref),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => ProbadorScreen(
                titulo: 'Probador',
                porRol: const {},
              ),
            ),
          ),
          icon: const Icon(Icons.checkroom),
          label: const Text('Abrir el probador'),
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
            subtitle: const Text(
              'Borra medidas, fotos y pose de este dispositivo',
            ),
            onTap: () => _confirmarEliminar(context, ref),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  void _abrirHojaNuevaFoto(
    BuildContext context,
    WidgetRef ref, {
    String anguloInicial = 'frontal',
  }) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _HojaNuevaFoto(anguloInicial: anguloInicial),
    ).then((_) => ref.invalidate(avatarProvider));
  }

  Widget _chipAngulo(BuildContext context, String angulo) {
    final foto = avatar.fotoDe(angulo);
    if (foto == null) {
      return ActionChip(
        avatar: const Icon(Icons.add_photo_alternate_outlined, size: 16),
        label: Text('+ ${_etiquetaAngulo(angulo)}'),
        visualDensity: VisualDensity.compact,
        onPressed: () =>
            _abrirHojaNuevaFoto(context, ref, anguloInicial: angulo),
      );
    }
    return ChoiceChip(
      avatar: const Icon(Icons.check, size: 16),
      label: Text(_etiquetaAngulo(angulo)),
      selected: _anguloActual == angulo,
      visualDensity: VisualDensity.compact,
      onSelected: (_) => setState(() => _anguloSeleccionado = angulo),
    );
  }

  String _etiquetaAngulo(String angulo) => switch (angulo) {
        'frontal' => 'Frontal',
        'lateral' => 'Lado',
        'espalda' => 'Espalda',
        _ => angulo,
      };

  Widget _bannerMedidas(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.champagne.withValues(alpha: oscuro ? 0.12 : 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.champagne.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppTheme.champagneOscuro),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Ninguna medida ni estimación es 100% precisa. Lo más fiable '
              'es medirte con una cinta métrica: escribe tus medidas reales '
              'y siempre tendrán prioridad sobre las estimadas.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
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

  Future<void> _eliminarFoto(BuildContext context, WidgetRef ref) async {
    final foto = avatar.fotoDe(_anguloActual) ?? avatar.fotoPrincipal;
    if (foto == null) return;
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Quitar esta foto?'),
        content: const Text(
          'Se elimina del avatar y del dispositivo. Podrás subir otra '
          'cuando quieras.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Quitar'),
          ),
        ],
      ),
    );
    if (confirmado != true) return;
    final ruta = await ref.read(avatarRepoProvider).eliminarFoto(foto.id);
    if (ruta != null) {
      await ref.read(avatarFotoServiceProvider).borrar(ruta);
    }
    if (context.mounted) ref.invalidate(avatarProvider);
  }

  Future<void> _confirmarEliminar(BuildContext context, WidgetRef ref) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar tu avatar?'),
        content: const Text(
          'Se borran TODAS tus medidas, fotos del cuerpo y pose de este '
          'dispositivo. No se puede recuperar.',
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
      final rutas = await ref.read(avatarRepoProvider).eliminar();
      final servicio = ref.read(avatarFotoServiceProvider);
      for (final ruta in rutas) {
        await servicio.borrar(ruta);
      }
      if (context.mounted) ref.invalidate(avatarProvider);
    }
  }
}

// ------------------------------ Hoja: nueva foto -----------------------------

/// Hoja para subir UNA fotografía del cuerpo con consentimiento explícito.
///
/// Si todavía no hay avatar, pide también la altura (único dato que el
/// usuario conoce con precisión y obligatorio para las escalas).
class _HojaNuevaFoto extends ConsumerStatefulWidget {
  const _HojaNuevaFoto({this.anguloInicial = 'frontal'});

  final String anguloInicial;

  @override
  ConsumerState<_HojaNuevaFoto> createState() => _HojaNuevaFotoState();
}

class _HojaNuevaFotoState extends ConsumerState<_HojaNuevaFoto> {
  late String _angulo = widget.anguloInicial;
  final _controladorAltura = TextEditingController();
  bool _consentimiento = false;
  bool _procesando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargarEstado();
  }

  Future<void> _cargarEstado() async {
    final avatar = await ref.read(avatarRepoProvider).obtener();
    if (!mounted) return;
    setState(() {
      _controladorAltura.text =
          avatar?.avatar.alturaCm.toStringAsFixed(0) ?? '';
    });
  }

  @override
  void dispose() {
    _controladorAltura.dispose();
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
            Text('Tu foto de cuerpo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            const Text(
              'De cuerpo entero, buena luz y a 2-3 metros. La foto se queda '
              'solo en este dispositivo y se usa como tu avatar.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 14),
            Text('Ángulo', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              children: [
                for (final a in const ['frontal', 'lateral', 'espalda'])
                  ChoiceChip(
                    label: Text(switch (a) {
                      'frontal' => 'Frontal',
                      'lateral' => 'De lado',
                      _ => 'Espalda',
                    }),
                    selected: _angulo == a,
                    onSelected: (_) => setState(() => _angulo = a),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _controladorAltura,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Tu altura (cm)',
                hintText: '178',
              ),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              value: _consentimiento,
              onChanged: (v) => setState(() => _consentimiento = v ?? false),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              title: const Text(
                'Consiento guardar esta fotografía de mi cuerpo en este '
                'dispositivo',
                style: TextStyle(fontSize: 13),
              ),
              subtitle: const Text(
                'No viaja en las copias de seguridad y puedo borrarla '
                'cuando quiera.',
                style: TextStyle(fontSize: 12),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(
                _error!,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.error,
                  fontSize: 12.5,
                ),
              ),
            ],
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed:
                    (_consentimiento && !_procesando) ? _elegirYGuardar : null,
                icon: const Icon(Icons.add_a_photo_outlined),
                label: const Text('Elegir foto y guardar'),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _elegirYGuardar() async {
    final altura = double.tryParse(
      _controladorAltura.text.trim().replaceAll(',', '.'),
    );
    if (altura == null || altura < 100 || altura > 250) {
      setState(() => _error =
          'La altura es obligatoria (entre 100 y 250 cm) para escalar el '
          'probador y las tallas.');
      return;
    }

    setState(() {
      _procesando = true;
      _error = null;
    });
    try {
      final fuente = await _elegirFuenteImagen(context);
      if (fuente == null) {
        setState(() => _procesando = false);
        return;
      }
      final picker = ImagePicker();
      final foto = await picker.pickImage(
        source: fuente,
        maxWidth: 2000,
        imageQuality: 88,
      );
      if (foto == null) {
        setState(() => _procesando = false);
        return;
      }

      // 1. Optimizar y guardar el archivo en la carpeta avatar/.
      final servicio = ref.read(avatarFotoServiceProvider);
      final guardada =
          await servicio.guardar(foto.path, angulo: _angulo);

      // 2. Pose local (RTMW, en el dispositivo) sobre los bytes guardados:
      //    se guarda normalizada para el probador y las guías. Si el
      //    modelo no está disponible, la foto se guarda igual y el
      //    probador usará colocación aproximada.
      String? poseJson;
      try {
        final bytes = await File(guardada.ruta).readAsBytes();
        final poseServicio = await PoseService.cargar();
        final pose = poseServicio?.analizar(bytes);
        if (pose != null) {
          poseJson = _normalizarPose(pose, guardada.ancho, guardada.alto)
              .codificar();
        }
      } catch (_) {
        poseJson = null;
      }

      // 3. Garantizar que existe el avatar (con la altura indicada),
      //    conservando medidas si ya existía.
      final repo = ref.read(avatarRepoProvider);
      final existente = await repo.obtener();
      if (existente == null) {
        await repo.guardar(
          MedidasCorporales(altura: altura),
          {'altura': OrigenMedida.usuario},
          true,
        );
      }
      final sustituida = await repo.guardarFoto(
        _angulo,
        guardada.ruta,
        poseJson: poseJson,
      );
      if (sustituida != null) {
        await servicio.borrar(sustituida);
      }

      if (!mounted) return;
      Navigator.of(context).pop();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            poseJson != null
                ? 'Foto guardada y pose detectada: tu avatar ya es tu cuerpo.'
                : 'Foto guardada. (Sin pose detectada: el probador usará '
                    'colocación aproximada.)',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'No se pudo guardar la foto: $e';
        _procesando = false;
      });
      return;
    }
    if (mounted) setState(() => _procesando = false);
  }

  /// Normaliza los 17 keypoints del cuerpo a coordenadas 0-1.
  PoseFoto _normalizarPose(PoseEstimada pose, int ancho, int alto) {
    return PoseFoto([
      for (var i = 0; i < 17; i++)
        PuntoPose(
          (pose.puntos[i].x / ancho).clamp(0.0, 1.0).toDouble(),
          (pose.puntos[i].y / alto).clamp(0.0, 1.0).toDouble(),
          pose.puntos[i].score,
        ),
    ]);
  }
}

// ------------------------------ Flujo estimación -----------------------------

/// Deja elegir entre la galería (fotos que ya tienes) o la cámara.
/// En escritorio solo hay galería.
Future<ImageSource?> _elegirFuenteImagen(BuildContext context) {
  if (Theme.of(context).platform == TargetPlatform.windows) {
    return Future.value(ImageSource.gallery);
  }
  return showModalBottomSheet<ImageSource>(
    context: context,
    showDragHandle: true,
    builder: (hoja) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: const Text('Elegir de la galería'),
            subtitle: const Text('Una foto de tu cuerpo que ya tengas'),
            onTap: () => Navigator.of(hoja).pop(ImageSource.gallery),
          ),
          ListTile(
            leading: const Icon(Icons.photo_camera_outlined),
            title: const Text('Tomar una foto ahora'),
            subtitle: const Text('Con la cámara del móvil'),
            onTap: () => Navigator.of(hoja).pop(ImageSource.camera),
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}

/// Flujo de estimación: cámara (o galería en Windows) → pose local
/// (RTMW, Apache-2.0, en el dispositivo) → medidas pre-rellenadas.
///
/// La FOTO de este flujo NO se guarda: es solo para estimar números.
/// Para usar tu cuerpo como avatar está la hoja «Tu foto de cuerpo».
Future<void> estimarDesdeFoto(
  BuildContext context,
  WidgetRef ref, {
  required double? alturaActual,
}) async {
  final fuente = await _elegirFuenteImagen(context);
  if (fuente == null) return;
  final picker = ImagePicker();
  final XFile? foto;
  try {
    foto = await picker.pickImage(
      source: fuente,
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
          content:
              Text('El motor de pose no está disponible en este momento.'),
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
      notas: [
        ...estimacion.notas,
        'ESTIMACIÓN ORIENTATIVA: no es una medición real. Confirma o '
            'corrige cada número; lo que escribas tú tiene prioridad.',
      ],
    ),
  );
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
              '(con cinta métrica) son las más fiables y tienen prioridad '
              'sobre cualquier estimación.',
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
                'No viajan en las copias de seguridad del armario.',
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

/// Avatar genérico de PROPORCIONES cuando el usuario aún no ha subido
/// foto. No pretende ser el cuerpo del usuario: es una figura humana
/// neutra escalada con sus medidas, y así se etiqueta en pantalla.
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
    final alturaPx = size.height * 0.9;
    final baseY = size.height * 0.95;
    final centroX = size.width / 2;

    double esc(double? cm, double proporcionMedia) =>
        ((cm ?? medidas.altura * proporcionMedia) / medidas.altura) * alturaPx;

    final hombrosPx = esc(medidas.hombros, 0.245);
    final pechoPx = esc(medidas.pecho, 0.265);
    final cinturaPx = esc(medidas.cintura, 0.225);
    final caderaPx = esc(medidas.cadera, 0.255);

    final yCabeza = baseY - alturaPx;
    final radioCabeza = alturaPx * 0.062;
    final yHombros = yCabeza + radioCabeza * 2.55;
    final yCintura = yHombros + alturaPx * 0.21;
    final yCadera = yCintura + alturaPx * 0.11;
    final yRodilla = yCadera + alturaPx * 0.25;

    final pintura = Paint()
      ..color = color.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;
    final borde = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2;

    // Cabeza y cuello.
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
    final cuello = Rect.fromCenter(
      center: Offset(centroX, yHombros - radioCabeza * 0.55),
      width: radioCabeza * 0.62,
      height: radioCabeza * 1.25,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(cuello, Radius.circular(radioCabeza * 0.3)),
      pintura,
    );

    // Torso con hombros redondeados y hombro→cadera con curvas.
    final torso = Path()
      ..moveTo(centroX - hombrosPx / 2, yHombros)
      ..quadraticBezierTo(
        centroX - hombrosPx * 0.62,
        yHombros - alturaPx * 0.02,
        centroX - hombrosPx / 2,
        yHombros + alturaPx * 0.02,
      )
      ..cubicTo(
        centroX - pechoPx / 2,
        yHombros + alturaPx * 0.09,
        centroX - cinturaPx / 2,
        yCintura - alturaPx * 0.07,
        centroX - cinturaPx / 2,
        yCintura,
      )
      ..cubicTo(
        centroX - cinturaPx / 2,
        yCintura + alturaPx * 0.05,
        centroX - caderaPx / 2,
        yCadera - alturaPx * 0.04,
        centroX - caderaPx / 2,
        yCadera,
      )
      ..lineTo(centroX + caderaPx / 2, yCadera)
      ..cubicTo(
        centroX + caderaPx / 2,
        yCadera - alturaPx * 0.04,
        centroX + cinturaPx / 2,
        yCintura + alturaPx * 0.05,
        centroX + cinturaPx / 2,
        yCintura,
      )
      ..cubicTo(
        centroX + cinturaPx / 2,
        yCintura - alturaPx * 0.07,
        centroX + pechoPx / 2,
        yHombros + alturaPx * 0.09,
        centroX + hombrosPx / 2,
        yHombros + alturaPx * 0.02,
      )
      ..quadraticBezierTo(
        centroX + hombrosPx * 0.62,
        yHombros - alturaPx * 0.02,
        centroX + hombrosPx / 2,
        yHombros,
      )
      ..close();
    canvas.drawPath(torso, pintura);
    canvas.drawPath(torso, borde);

    // Brazos con forma (cápsulas), pegados al torso.
    final pincelBrazo = Paint()
      ..color = color.withValues(alpha: 0.20)
      ..style = PaintingStyle.stroke
      ..strokeWidth = hombrosPx * 0.30
      ..strokeCap = StrokeCap.round;
    for (final lado in [-1.0, 1.0]) {
      final x = centroX + lado * hombrosPx * 0.52;
      canvas.drawLine(
        Offset(x, yHombros + alturaPx * 0.03),
        Offset(
          x + lado * hombrosPx * 0.10,
          yRodilla - alturaPx * 0.06,
        ),
        pincelBrazo,
      );
    }

    // Piernas como dos columnas con hueso hasta el pie.
    final anchoMuslo = caderaPx / 2 * 0.62;
    for (final lado in [-1.0, 1.0]) {
      final x = centroX + lado * caderaPx / 4;
      final camino = Path()
        ..moveTo(x - anchoMuslo / 2, yCadera)
        ..lineTo(x + anchoMuslo / 2, yCadera)
        ..lineTo(x + anchoMuslo * 0.30, baseY)
        ..lineTo(x - anchoMuslo * 0.30, baseY)
        ..close();
      canvas.drawPath(camino, pintura);
      canvas.drawPath(camino, borde);

      // Pie.
      final pie = Rect.fromCenter(
        center: Offset(x + lado * anchoMuslo * 0.22, baseY + 4),
        width: anchoMuslo * 1.1,
        height: alturaPx * 0.022,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(pie, Radius.circular(alturaPx * 0.011)),
        pintura,
      );
    }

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
