import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/tarjeta_meteo.dart';
import '../widgets/tarjeta_outfit.dart';
import 'historial_screen.dart';
import 'importar_screen.dart';
import 'item_form_screen.dart';
import 'maleta_screen.dart';

/// Pantalla principal: meteorología del día y outfit recomendado.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.alCambiarPestana});

  /// Permite a los accesos rápidos cambiar la pestaña activa del shell.
  final void Function(int indice)? alCambiarPestana;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prevision = ref.watch(previsionProvider);
    final outfit = ref.watch(outfitDiarioProvider);

    return ListView(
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
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(
              'Outfit de hoy',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: () => _hojaMarcarPrenda(context, ref),
              icon: const Icon(Icons.block_outlined, size: 18),
              label: const Text('Prenda no disponible',
                  style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        outfit.when(
          loading: () => const Card(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            ),
          ),
          error: (e, _) => Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text('No se pudo generar el outfit: $e'),
            ),
          ),
          data: (estado) => _seccionOutfit(context, ref, estado),
        ),
        const SizedBox(height: 16),
        Text(
          'Accesos rápidos',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _acceso(context, Icons.checkroom, 'Armario',
                () => alCambiarPestana?.call(1)),
            const SizedBox(width: 8),
            _acceso(context, Icons.add_a_photo, 'Añadir prenda',
                () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const ItemFormScreen()),
                    )),
            const SizedBox(width: 8),
            _acceso(context, Icons.luggage_outlined, 'Maleta',
                () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const MaletaScreen()),
                    )),
            const SizedBox(width: 8),
            _acceso(context, Icons.history, 'Historial',
                () => Navigator.of(context).push(
                      MaterialPageRoute(
                          builder: (_) => const HistorialScreen()),
                    )),
            const SizedBox(width: 8),
            _acceso(context, Icons.calendar_month_outlined, 'Calendario',
                () => alCambiarPestana?.call(3)),
          ],
        ),
        const SizedBox(height: 20),
        _resumenInventario(context, ref),
        const SizedBox(height: 20),
        _anadidasRecientemente(context, ref),
        const SizedBox(height: 24),
      ],
    );
  }

  // ---------------------------- Inventario --------------------------------

  /// Saludo según la hora y fecha de hoy, con la voz editorial.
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
        Text(
          fecha[0].toUpperCase() + fecha.substring(1),
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.4,
              ),
        ),
        const SizedBox(height: 2),
        Text(
          saludo,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
      ],
    );
  }

  /// Resumen compacto y útil del armario: total, disponibles y reparto
  /// por categorías principales.
  Widget _resumenInventario(BuildContext context, WidgetRef ref) {
    final esquema = Theme.of(context).colorScheme;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => alCambiarPestana?.call(1),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.door_sliding,
                      size: 19, color: esquema.primary),
                  const SizedBox(width: 8),
                  Text('Tu armario',
                      style: Theme.of(context).textTheme.titleSmall),
                  const Spacer(),
                  const Icon(Icons.chevron_right, size: 20),
                ],
              ),
              const SizedBox(height: 10),
              ref.watch(resumenArmarioProvider).when(
                    loading: () => const SizedBox(
                        height: 40,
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
                    data: (resumen) {
                      final (total, disponibles) = resumen;
                      if (total == 0) {
                        return Text(
                          'Aún no tienes prendas: añade la primera con una foto.',
                          style: Theme.of(context).textTheme.bodySmall,
                        );
                      }
                      return Row(
                        children: [
                          _datoInventario(context, '$total', 'prendas'),
                          const SizedBox(width: 16),
                          _datoInventario(
                              context, '$disponibles', 'disponibles'),
                          const SizedBox(width: 16),
                          _datoInventario(
                              context, '${total - disponibles}', 'ocupadas'),
                        ],
                      );
                    },
                  ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _datoInventario(BuildContext context, String cifra, String texto) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(cifra,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.w700)),
        Text(texto,
            style: Theme.of(context)
                .textTheme
                .labelSmall
                ?.copyWith(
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
              height: 132,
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
                      width: 104,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .surfaceContainerLow,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Theme.of(context)
                              .colorScheme
                              .outline
                              .withValues(alpha: 0.35),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(14)),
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
                              style:
                                  const TextStyle(fontSize: 11),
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

  // ------------------------------- OUTFIT ---------------------------------

  Widget _seccionOutfit(
    BuildContext context,
    WidgetRef ref,
    EstadoOutfitDiario estado,
  ) {
    final notificador = ref.read(outfitDiarioProvider.notifier);

    // Ya hay outfit registrado hoy.
    if (estado.aceptadoHoy != null) {
      final aceptado = estado.aceptadoHoy!;
      final formato = DateFormat('EEEE d MMMM', 'es');
      return Column(
        children: [
          Card(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Icon(Icons.check_circle,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Outfit de hoy registrado · ${formato.format(aceptado.conjunto.fecha)}'
                      '${aceptado.conjunto.tempReal != null ? ' · ${aceptado.conjunto.tempReal!.toStringAsFixed(0)}°C' : ''}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          TarjetaOutfit(
            porRol: aceptado.porRol,
            pie: aceptado.conjunto.condicion.isEmpty
                ? null
                : 'Tiempo: ${aceptado.conjunto.condicion}',
          ),
        ],
      );
    }

    // No hay prendas suficientes.
    if (estado.sugerido == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.checkroom, size: 44),
              const SizedBox(height: 12),
              const Text(
                'Necesitas al menos una prenda de la parte superior, una '
                'inferior y calzado disponibles para crear outfits.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                      builder: (_) => const ImportarScreen()),
                ),
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Importar fotografías'),
              ),
            ],
          ),
        ),
      );
    }

    // Outfit sugerido del día.
    final sugerido = estado.sugerido!;
    return Column(
      children: [
        SelectorOcasion(
          actual: notificador.ocasion,
          alElegir: (o) => notificador.cambiarOcasion(o),
        ),
        const SizedBox(height: 8),
        TarjetaOutfit(
          porRol: sugerido.porRol,
          explicaciones: sugerido.explicaciones,
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () async {
                  await notificador.aceptar();
                },
                icon: const Icon(Icons.check),
                label: const Text('Me pongo esto'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => notificador.otraCombinacion(),
                icon: const Icon(Icons.shuffle),
                label: const Text('Otra combinación'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Valoraciones: alimentan el aprendizaje local del motor.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            TextButton.icon(
              onPressed: () async {
                await notificador.valorar(ValoracionOutfit.gusto);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Guardado: recomendaré combinaciones parecidas.')));
                }
              },
              icon: const Icon(Icons.favorite_outline, size: 18),
              label: const Text('Me gusta', style: TextStyle(fontSize: 12)),
            ),
            TextButton.icon(
              onPressed: () async {
                await notificador.valorar(ValoracionOutfit.disgusto);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text(
                          'Guardado: evitaré combinaciones parecidas.')));
                }
              },
              icon: const Icon(Icons.thumb_down_outlined, size: 18),
              label: const Text('No me gusta', style: TextStyle(fontSize: 12)),
            ),
            TextButton.icon(
              onPressed: () async {
                await notificador.valorar(ValoracionOutfit.cambiado);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Guardado: lo tendré en cuenta.')));
                }
              },
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: const Text('Cambié algo', style: TextStyle(fontSize: 12)),
            ),
          ],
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
  Future<void> _hojaMarcarPrenda(BuildContext context, WidgetRef ref) async {
    final repo = ref.read(itemRepoProvider);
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
                            ref.invalidate(outfitDiarioProvider);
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
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icono, size: 28, color: esquema.primary),
                const SizedBox(height: 6),
                Text(texto, style: const TextStyle(fontSize: 13)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selector de la ocasión del día (normal, formal, paseo, deporte).
class SelectorOcasion extends StatelessWidget {
  const SelectorOcasion({super.key, required this.actual, this.alElegir});

  final Ocasion actual;
  final ValueChanged<Ocasion>? alElegir;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      children: [
        for (final o in Ocasion.values)
          ChoiceChip(
            label: Text(o.etiqueta, style: const TextStyle(fontSize: 12)),
            selected: actual == o,
            onSelected: (_) => alElegir?.call(o),
          ),
      ],
    );
  }
}
