import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/services/meteo_service.dart';
import '../../domain/models/enums.dart';
import '../../providers/outfit_diario_providers.dart';
import '../../providers/meteo_providers.dart';
import 'tarjeta_outfit.dart';

/// Sección del outfit recomendado para hoy, compartida por Inicio y
/// Conjuntos: selector de ocasión, tarjeta del conjunto, acciones de
/// aceptar/otra combinación y valoraciones que alimentan el motor.
class SeccionOutfitDiario extends ConsumerWidget {
  const SeccionOutfitDiario({super.key, this.compacta = false});

  /// En modo compacto (Inicio) se omite el selector de ocasión, que ya
  /// es accesible desde la pestaña de Conjuntos.
  final bool compacta;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final outfit = ref.watch(outfitDiarioProvider);
    return outfit.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(28),
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Padding(
        padding: const EdgeInsets.all(4),
        child: Text('No se pudo generar el outfit: $e'),
      ),
      data: (estado) => _contenido(context, ref, estado),
    );
  }

  Widget _contenido(
    BuildContext context,
    WidgetRef ref,
    EstadoOutfitDiario estado,
  ) {
    final notificador = ref.read(outfitDiarioProvider.notifier);

    // Ya hay outfit registrado hoy: confirmación verde + ficha.
    if (estado.aceptadoHoy != null) {
      final aceptado = estado.aceptadoHoy!;
      final formato = DateFormat('EEEE d MMMM', 'es');
      return Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppTheme.exito.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: AppTheme.exito, size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Outfit de hoy registrado · ${formato.format(aceptado.conjunto.fecha)}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TarjetaOutfit(
            porRol: aceptado.porRol,
            mostrarProbador: true,
            titulo: 'Tu outfit de hoy',
            pie: aceptado.conjunto.condicion.isEmpty
                ? null
                : 'Tiempo: ${aceptado.conjunto.condicion}',
          ),
        ],
      );
    }

    // No hay prendas suficientes: explica exactamente qué falta.
    if (estado.sugerido == null) {
      final faltan = estado.diagnostico;
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Icon(Icons.checkroom, size: 44),
              const SizedBox(height: 12),
              const Text(
                'Todavía no puedo cerrar un conjunto',
                textAlign: TextAlign.center,
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              for (final requisito in faltan)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '· ${requisito.mensaje}'
                    '${requisito.detalle == null ? '' : '. ${requisito.detalle}'}',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      );
    }

    // Outfit sugerido del día, con el hero de la referencia.
    final sugerido = estado.sugerido!;
    final prevision = ref.watch(previsionProvider).value?.datos;
    final chipMeteo = prevision == null
        ? null
        : '${prevision.actual.temperatura.toStringAsFixed(0)}° '
            '${MeteoService.descripcionCodigo(prevision.actual.codigo)}';
    return Column(
      children: [
        if (!compacta) ...[
          SelectorOcasion(
            actual: notificador.ocasion,
            alElegir: (o) => notificador.cambiarOcasion(o),
          ),
          const SizedBox(height: 8),
        ],
        TarjetaOutfit(
          porRol: sugerido.porRol,
          mostrarProbador: true,
          explicaciones: sugerido.explicaciones,
          pendientes: sugerido.pendientes,
          titulo: 'Perfecto para hoy',
          subtitulo: sugerido.explicaciones.isEmpty
              ? 'Elegido según el tiempo y tu rotación'
              : null,
          chip: chipMeteo,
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
                label: const Text(
                  'Otra combinación',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Valoraciones: alimentan el aprendizaje local del motor.
        Row(
          children: [
            Expanded(
              child: _botonValoracion(
                context,
                icono: Icons.favorite_outline,
                texto: 'Me gusta',
                alPulsar: () async {
                  await notificador.valorar(ValoracionOutfit.gusto);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Guardado: recomendaré combinaciones parecidas.')));
                  }
                },
              ),
            ),
            Expanded(
              child: _botonValoracion(
                context,
                icono: Icons.thumb_down_outlined,
                texto: 'No me gusta',
                alPulsar: () async {
                  await notificador.valorar(ValoracionOutfit.disgusto);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text(
                            'Guardado: evitaré combinaciones parecidas.')));
                  }
                },
              ),
            ),
            Expanded(
              child: _botonValoracion(
                context,
                icono: Icons.swap_horiz,
                texto: 'Cambié algo',
                alPulsar: () async {
                  await notificador.valorar(ValoracionOutfit.cambiado);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content: Text('Guardado: lo tendré en cuenta.')));
                  }
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
  /// Botón de valoración con etiqueta flexible: los textos largos se
  /// recortan sin desbordar en pantallas estrechas.
  Widget _botonValoracion(
    BuildContext context, {
    required IconData icono,
    required String texto,
    required Future<void> Function() alPulsar,
  }) {
    return TextButton(
      onPressed: alPulsar,
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        minimumSize: const Size(0, 40),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 17),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              texto,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11.5),
            ),
          ),
        ],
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
