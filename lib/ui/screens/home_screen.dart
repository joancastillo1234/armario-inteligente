import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/seccion_outfit_diario.dart';
import '../widgets/tarjeta_meteo.dart';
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
        prevision.when(
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (_, _) => _tarjetaErrorMeteo(ref),
          data: (estado) {
            if (estado.datos == null) {
              return _tarjetaErrorMeteo(ref, mensaje: estado.error);
            }
            return TarjetaMeteo(
              resultado: estado.datos!,
              obsoleta: estado.obsoleta,
              onActualizar: () =>
                  ref.read(previsionProvider.notifier).refrescar(),
            );
          },
        ),
        const SizedBox(height: 20),
        _filaHero(context),
        const SizedBox(height: 8),
        const SeccionOutfitDiario(compacta: true),
        const SizedBox(height: 20),
        _fichaEstadisticas(context, ref),
        const SizedBox(height: 16),
        Text(
          'Accesos rápidos',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _acceso(context, Icons.add_a_photo_outlined, 'Añadir prenda',
                () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const ItemFormScreen()),
                    )),
            const SizedBox(width: 8),
            _acceso(context, Icons.checkroom_outlined, 'Mis conjuntos',
                () => alCambiarPestana?.call(2)),
            const SizedBox(width: 8),
            _acceso(context, Icons.calendar_month_outlined, 'Calendario',
                () => alCambiarPestana?.call(3)),
            const SizedBox(width: 8),
            _acceso(context, Icons.donut_small_outlined, 'Estadísticas',
                () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const RotacionScreen()),
                    )),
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

  // ------------------------------ Cabecera ---------------------------------

  /// Marca, saludo según la hora y fecha de hoy.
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.checkroom,
                size: 20, color: Theme.of(context).colorScheme.primary),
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
          ],
        ),
        const SizedBox(height: 10),
        Text(
          '$saludo.',
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 2),
        Text(
          fecha[0].toUpperCase() + fecha.substring(1),
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }

  /// Fila del héroe: título de la recomendación y marcado rápido de
  /// prendas no disponibles.
  Widget _filaHero(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            'Conjunto recomendado',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
        ),
        TextButton.icon(
          onPressed: () => _hojaMarcarPrenda(context),
          icon: const Icon(Icons.block_outlined, size: 16),
          label: const Text('No disponible', style: TextStyle(fontSize: 12)),
        ),
      ],
    );
  }

  // ---------------------------- Estadísticas --------------------------------

  /// Resumen visual del armario: total, colores distintos y uso real.
  Widget _fichaEstadisticas(BuildContext context, WidgetRef ref) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => alCambiarPestana?.call(1),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
          child: ref.watch(estadisticasInicioProvider).when(
                loading: () => const SizedBox(
                    height: 44,
                    child: Center(
                        child: SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                                strokeWidth: 2)))),
                error: (_, _) => Text(
                  'Abre el armario para ver el detalle.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                data: (e) {
                  if (e.total == 0) {
                    return Text(
                      'Aún no tienes prendas: añade la primera con una foto.',
                      style: Theme.of(context).textTheme.bodySmall,
                    );
                  }
                  return Row(
                    children: [
                      Expanded(
                          child: _dato(context, '${e.total}', 'Prendas')),
                      Expanded(
                          child: _dato(context, '${e.colores}', 'Colores')),
                      Expanded(
                          child: _dato(context,
                              '${(e.porcentajeUso * 100).round()}%', 'Uso')),
                    ],
                  );
                },
              ),
        ),
      ),
    );
  }

  Widget _dato(BuildContext context, String cifra, String texto) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(cifra,
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(width: 4),
            if (texto == 'Prendas')
              Icon(Icons.checkroom,
                  size: 18, color: Theme.of(context).colorScheme.primary),
            if (texto == 'Colores')
              Icon(Icons.palette_outlined,
                  size: 18, color: Theme.of(context).colorScheme.primary),
            if (texto == 'Uso')
              Icon(Icons.star,
                  size: 18, color: Theme.of(context).colorScheme.primary),
          ],
        ),
        const SizedBox(height: 2),
        Text(texto,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant)),
      ],
    );
  }

  /// Últimas prendas añadidas, en una fila horizontal.
  Widget _anadidasRecientemente(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text('Añadidas recientemente',
                style: Theme.of(context).textTheme.titleMedium),
            const Spacer(),
            TextButton(
              onPressed: () => alCambiarPestana?.call(1),
              child: const Text('Ver todas', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ref.watch(prendasRecientesProvider).when(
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
                              builder: (_) => ItemFormScreen(prendaId: p.id)),
                        ),
                        child: Container(
                          width: 108,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context)
                                  .colorScheme
                                  .outline
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                      top: Radius.circular(16)),
                                  child: ruta != null
                                      ? Image.file(
                                          File(ruta),
                                          fit: BoxFit.cover,
                                          cacheWidth: 260,
                                          errorBuilder: (_, _, _) => Icon(
                                              Icons.checkroom,
                                              color: colorDeHex(
                                                  p.colorPrincipal)),
                                        )
                                      : Icon(Icons.checkroom,
                                          color:
                                              colorDeHex(p.colorPrincipal)),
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
                                      fontWeight: FontWeight.w500),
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
                Text('Meteorología no disponible'),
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
      BuildContext context, Prenda p) async {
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
      BuildContext context, IconData icono, String texto, VoidCallback onTap) {
    final esquema = Theme.of(context).colorScheme;
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Column(
              children: [
                Icon(icono, size: 26, color: esquema.primary),
                const SizedBox(height: 6),
                Text(texto,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 12.5, fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
