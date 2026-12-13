import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../data/services/meteo_service.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/seccion_outfit_diario.dart';
import 'item_form_screen.dart';
import 'rotacion_screen.dart';

/// Pantalla principal: saludo personal, meteorología del día y outfit
/// recomendado como pieza hero, con un resumen visual del armario.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.alCambiarPestana});

  /// Permite a los accesos rápidos cambiar la pestaña activa del shell.
  final void Function(int indice)? alCambiarPestana;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prevision = ref.watch(previsionProvider);
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    // En pantallas anchas el contenido se centra en una columna editorial
    // en lugar de estirarse de lado a lado.
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.tokens.anchoContenido),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _cabecera(context),
            const SizedBox(height: 14),
            // Sin conexión o sin ubicación: aviso compacto; si hay datos, la
            // meteorología vive integrada en el chip del hero del outfit.
            if (prevision.hasError ||
                (prevision.hasValue && prevision.value?.datos == null))
              _tarjetaErrorMeteo(
                ref,
                mensaje: prevision.hasError ? null : prevision.value?.error,
              ),
            const SizedBox(height: 12),
            _filaHero(context, ref, prevision, esquema, oscuro),
            const SizedBox(height: 8),
            const SeccionOutfitDiario(compacta: true),
            const SizedBox(height: 20),
            _fichaEstadisticas(context, ref, esquema),
            const SizedBox(height: 16),
            Text(
              'Accesos rápidos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              childAspectRatio: 2.25,
              children: [
                _acceso(
                  context,
                  Icons.add_a_photo_outlined,
                  'Añadir prenda',
                  'Con foto e IA local',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ItemFormScreen()),
                  ),
                ),
                _acceso(
                  context,
                  Icons.checkroom_outlined,
                  'Mis conjuntos',
                  'Recomendados y guardados',
                  () => alCambiarPestana?.call(2),
                ),
                _acceso(
                  context,
                  Icons.calendar_month_outlined,
                  'Calendario',
                  'Qué te pusiste cada día',
                  () => alCambiarPestana?.call(3),
                ),
                _acceso(
                  context,
                  Icons.donut_small_outlined,
                  'Estadísticas',
                  'Uso, estreno y rotación',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RotacionScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _anadidasRecientemente(context, ref),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ------------------------------ Cabecera ----------------------------------

  /// Marca, saludo según la hora y fecha de hoy. Sobre un fondo noir con
  /// degradado cálido que recuerda la fotografía protagonista de la
  /// referencia premium.
  Widget _cabecera(BuildContext context) {
    final ahora = DateTime.now();
    final saludo = ahora.hour < 7
        ? 'Buenas noches'
        : ahora.hour < 14
        ? 'Buenos días'
        : ahora.hour < 21
        ? 'Buenas tardes'
        : 'Buenas noches';
    final fecha = DateFormat('EEEE d \'de\' MMMM', 'es').format(ahora);
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: oscuro
              ? const [Color(0xFF1A1411), Color(0xFF100E0C)]
              : const [Color(0xFFF4EDE2), Color(0xFFE9DCC8)],
        ),
        border: Border.all(
          color: (oscuro ? Colors.white : Colors.brown).withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.checkroom,
                size: 20,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Text(
                'TEVISTO',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontFamily: 'Outfit',
                  letterSpacing: 3,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: 20),
                onPressed: () => alCambiarPestana?.call(4),
                tooltip: 'Ajustes',
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            '$saludo, Joan',
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w700,
              color: esquema.onSurface,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            fecha[0].toUpperCase() + fecha.substring(1),
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: esquema.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  // ---------------------------- Hero del outfit ------------------------------

  /// Fila del héroe: título de la recomendación, fotografía grande del
  /// conjunto del día y chip meteorológico, tal como la referencia.
  Widget _filaHero(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<EstadoMeteo> prevision,
    ColorScheme esquema,
    bool oscuro,
  ) {
    final meteo = prevision.value?.datos;
    final chipMeteo = meteo == null
        ? null
        : '${meteo.actual.temperatura.toStringAsFixed(0)}° '
              '${MeteoService.descripcionCodigo(meteo.actual.codigo)}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: (oscuro ? Colors.white : Colors.brown).withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: (oscuro ? Colors.white : Colors.brown).withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Conjunto recomendado',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  fontFamily: 'Outfit',
                                  fontWeight: FontWeight.w700,
                                ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _hojaMarcarPrenda(context),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.chevron_right, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                'Ver',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: esquema.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Perfecto para hoy',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: oscuro
                            ? const Color(0xFFC9B9A2)
                            : const Color(0xFF6B5A42),
                      ),
                    ),
                  ],
                ),
              ),
              if (chipMeteo != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: (oscuro ? Colors.black : Colors.white).withValues(
                      alpha: 0.35,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.wb_sunny,
                        size: 14,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        chipMeteo,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () async {
                    await ref.read(outfitDiarioProvider.notifier).aceptar();
                  },
                  icon: const Icon(Icons.check),
                  label: const Text('Me pongo esto'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      ref.read(outfitDiarioProvider.notifier).otraCombinacion(),
                  icon: const Icon(Icons.shuffle),
                  label: const Text('Otra combinación'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------- Estadísticas --------------------------------

  /// Resumen visual del armario: tres fichas separadas como en la
  /// referencia (prendas, colores distintos y uso real).
  Widget _fichaEstadisticas(
    BuildContext context,
    WidgetRef ref,
    ColorScheme esquema,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resumen de tu armario',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ref
            .watch(estadisticasInicioProvider)
            .when(
              loading: () => const SizedBox(
                height: 90,
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              error: (_, _) => Text(
                'Abre el armario para ver el detalle.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              data: (e) {
                if (e.total == 0) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'Aún no tienes prendas: añade la primera con una foto.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  );
                }
                return Row(
                  children: [
                    _ficha(
                      context,
                      '${e.total}',
                      'Prendas',
                      Icons.checkroom,
                      esquema,
                    ),
                    const SizedBox(width: 10),
                    _ficha(
                      context,
                      '${e.colores}',
                      'Colores',
                      Icons.palette_outlined,
                      esquema,
                    ),
                    const SizedBox(width: 10),
                    _ficha(
                      context,
                      '${(e.porcentajeUso * 100).round()}%',
                      'Uso',
                      Icons.star,
                      esquema,
                    ),
                  ],
                );
              },
            ),
      ],
    );
  }

  Widget _ficha(
    BuildContext context,
    String cifra,
    String texto,
    IconData icono,
    ColorScheme esquema,
  ) {
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: () => alCambiarPestana?.call(1),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icono, size: 24, color: esquema.primary),
                const SizedBox(height: 8),
                Text(
                  cifra,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  texto,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: esquema.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Últimas prendas añadidas, en una fila horizontal.
  Widget _anadidasRecientemente(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Añadidas recientemente',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Spacer(),
            TextButton(
              onPressed: () => alCambiarPestana?.call(1),
              child: const Text('Ver todas', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ref
            .watch(prendasRecientesProvider)
            .when(
              loading: () => const SizedBox(height: 130),
              error: (_, _) => const SizedBox.shrink(),
              data: (todas) {
                final recientes = todas.take(10).toList();
                if (recientes.isEmpty) return const SizedBox.shrink();
                return SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recientes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final p = recientes[i];
                      final ruta = p.thumbPath ?? p.fotoPath;
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ItemFormScreen(prendaId: p.id),
                          ),
                        ),
                        child: Container(
                          width: 108,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: ruta != null
                                      ? Image.file(
                                          File(ruta),
                                          fit: BoxFit.cover,
                                          cacheWidth: 260,
                                          errorBuilder: (_, _, _) => Icon(
                                            Icons.checkroom,
                                            color: colorDeHex(p.colorPrincipal),
                                          ),
                                        )
                                      : Icon(
                                          Icons.checkroom,
                                          color: colorDeHex(p.colorPrincipal),
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  p.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      ],
    );
  }

  // ----------------------------- METEOROLOGÍA ------------------------------

  Widget _tarjetaErrorMeteo(WidgetRef ref, {String? mensaje}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.cloud_off_outlined),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Meteorología no disponible',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              mensaje ??
                  'No se pudo obtener la previsión. Comprueba tu conexión.',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => ref.read(previsionProvider.notifier).refrescar(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------- MARCAR PRENDA -------------------------------

  /// Hoja para marcar una prenda como en uso, lavándose o no disponible.
  Future<void> _hojaMarcarPrenda(BuildContext context) async {
    final container = ProviderScope.containerOf(context);
    final repo = container.read(itemRepoProvider);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          builder: (context, controlador) {
            return StreamBuilder<List<Prenda>>(
              stream: repo.verPrendas(),
              builder: (context, snapshot) {
                final prendas = snapshot.data ?? const <Prenda>[];
                if (prendas.isEmpty) {
                  return const Center(child: Text('No hay prendas todavía.'));
                }
                return ListView(
                  controller: controlador,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Toca una prenda para cambiar su disponibilidad',
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    for (final p in prendas)
                      ListTile(
                        leading: const Icon(Icons.checkroom_outlined),
                        title: Text(p.nombre),
                        subtitle: Text(p.disponibilidad.etiqueta),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () async {
                          final nueva = await _elegirDisponibilidad(context, p);
                          if (nueva != null) {
                            await repo.cambiarDisponibilidad(p.id, nueva);
                            // Regenerar el outfit sin esa prenda si procede.
                            container.invalidate(outfitDiarioProvider);
                          }
                        },
                      ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }

  Future<Disponibilidad?> _elegirDisponibilidad(
    BuildContext context,
    Prenda p,
  ) async {
    return showDialog<Disponibilidad>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(p.nombre),
        children: [
          for (final d in Disponibilidad.values)
            SimpleDialogOption(
              onPressed: () => Navigator.of(context).pop(d),
              child: Row(
                children: [
                  if (p.disponibilidad == d) const Icon(Icons.check, size: 18),
                  const SizedBox(width: 8),
                  Text(d.etiqueta),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // ----------------------------- ACCESOS -----------------------------------

  Widget _acceso(
    BuildContext context,
    IconData icono,
    String titulo,
    String subtitulo,
    VoidCallback onTap,
  ) {
    final esquema = Theme.of(context).colorScheme;
    final radio = BorderRadius.circular(18);
    return Material(
      color: esquema.surfaceContainerHighest.withValues(alpha: 0.36),
      borderRadius: radio,
      child: InkWell(
        onTap: onTap,
        borderRadius: radio,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.champagne.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.champagne.withValues(alpha: 0.28),
                  ),
                ),
                child: Icon(icono, size: 20, color: AppTheme.champagne),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10.5,
                        height: 1.25,
                        color: esquema.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
