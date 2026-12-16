import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/seccion_outfit_diario.dart';
import '../widgets/tarjeta_outfit.dart';

/// Pestaña central: recomendación del día, conjuntos registrados y
/// favoritos marcados con «Me gusta».
class ConjuntosScreen extends ConsumerStatefulWidget {
  const ConjuntosScreen({super.key});

  @override
  ConsumerState<ConjuntosScreen> createState() => _ConjuntosScreenState();
}

class _ConjuntosScreenState extends ConsumerState<ConjuntosScreen> {
  int _pestana = 0;

  static const _nombres = ['Recomendados', 'Guardados', 'Favoritos'];

  @override
  Widget build(BuildContext context) {
    // En pantallas anchas, columna editorial centrada.
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.tokens.anchoContenido),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            Text(
              'Conjuntos',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontFamily: 'Outfit',
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
            ),
            const SizedBox(height: 12),
            _PestanasPildora(
              nombres: _nombres,
              seleccionada: _pestana,
              alElegir: (i) => setState(() => _pestana = i),
            ),
            const SizedBox(height: 16),
            switch (_pestana) {
              0 => const _Recomendados(),
              1 => const _Guardados(),
              _ => const _Favoritos(),
            },
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}

// ------------------------------ Recomendados -------------------------------

class _Recomendados extends ConsumerWidget {
  const _Recomendados();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SeccionOutfitDiario(),
        const SizedBox(height: 20),
        _seccionPlanificados(context, ref),
      ],
    );
  }

  /// Outfits planificados para días futuros (desde Calendario).
  Widget _seccionPlanificados(BuildContext context, WidgetRef ref) {
    return ref
        .watch(planificadosProvider)
        .when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (planificados) {
            if (planificados.isEmpty) return const SizedBox.shrink();
            final formato = DateFormat('EEEE d MMMM', 'es');
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Planificados',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                for (final c in planificados) ...[
                  TarjetaOutfit(
                    porRol: c.porRol,
                    pie: 'Para el ${formato.format(c.conjunto.fecha)}',
                    mostrarProbador: true,
                  ),
                  const SizedBox(height: 8),
                ],
              ],
            );
          },
        );
  }
}

// -------------------------------- Guardados --------------------------------

class _Guardados extends ConsumerWidget {
  const _Guardados();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(historialProvider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) => const Text(
            'No se pudo cargar el historial de conjuntos registrados.',
          ),
          data: (conjuntos) {
            if (conjuntos.isEmpty) {
              return _vacio(
                context,
                icono: Icons.checkroom_outlined,
                titulo: 'Todavía no hay conjuntos guardados',
                texto:
                    'Cuando aceptes una recomendación con «Me pongo esto», '
                    'aparecerá aquí con su fecha y el tiempo de ese día.',
              );
            }
            final formato = DateFormat('EEEE d MMMM', 'es');
            return Column(
              children: [
                for (final c in conjuntos)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                formato.format(c.conjunto.fecha),
                                style: Theme.of(context).textTheme.labelMedium
                                    ?.copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Eliminar registro',
                              icon: const Icon(Icons.delete_outline, size: 20),
                              onPressed: () => _confirmarEliminar(
                                context,
                                ref,
                                c.conjunto.id,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        TarjetaOutfit(
                          porRol: c.porRol,
                          pie: [
                            if (c.conjunto.condicion.isNotEmpty)
                              'Tiempo: ${c.conjunto.condicion}',
                            if (c.conjunto.tempReal != null)
                              '${c.conjunto.tempReal!.toStringAsFixed(0)} °C',
                          ].join(' · '),
                          mostrarProbador: true,
                        ),
                      ],
                    ),
                  ),
              ],
            );
          },
        );
  }

  Future<void> _confirmarEliminar(
    BuildContext context,
    WidgetRef ref,
    int conjuntoId,
  ) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar este registro?'),
        content: const Text(
          'Se quita de tu historial. Las prendas no se borran del armario.',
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
      await ref.read(outfitRepoProvider).eliminar(conjuntoId);
    }
  }
}

// -------------------------------- Favoritos --------------------------------

/// Conjuntos valorados con «Me gusta», reconstruidos con las prendas
/// actuales del armario (el rol se deriva de la categoría de cada una).
final favoritosProvider =
    StreamProvider.autoDispose<List<Map<Rol, List<Prenda>>>>((ref) async* {
      final repo = ref.watch(outfitRepoProvider);
      await for (final valoraciones in repo.verValoraciones()) {
        final gustos = valoraciones
            .where((v) => v.valoracion == ValoracionOutfit.gusto)
            .toList();
        final prendas =
            ref.read(prendasRecientesProvider).value ?? const <Prenda>[];
        final porId = {for (final p in prendas) p.id: p};
        final conjuntos = <Map<Rol, List<Prenda>>>[];
        final vistos = <Set<int>>{};
        for (final v in gustos) {
          final ids = v.idsPrendas
              .split(',')
              .map((s) => int.tryParse(s.trim()))
              .whereType<int>()
              .toSet();
          if (ids.isEmpty || vistos.contains(ids)) continue;
          vistos.add(ids);
          final porRol = <Rol, List<Prenda>>{};
          for (final id in ids) {
            final p = porId[id];
            if (p == null) continue;
            porRol.putIfAbsent(p.categoria.rol, () => []).add(p);
          }
          if (porRol.isNotEmpty) conjuntos.add(porRol);
        }
        yield conjuntos;
      }
    });

class _Favoritos extends ConsumerWidget {
  const _Favoritos();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(favoritosProvider)
        .when(
          loading: () => const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) =>
              const Text('No se pudo cargar la lista de conjuntos favoritos.'),
          data: (favoritos) {
            if (favoritos.isEmpty) {
              return _vacio(
                context,
                icono: Icons.favorite_outline,
                titulo: 'Sin favoritos todavía',
                texto:
                    'Pulsa «Me gusta» en una recomendación y el conjunto '
                    'se guardará aquí para consultar cuando quieras.',
              );
            }
            return Column(
              children: [
                for (final porRol in favoritos) ...[
                  TarjetaOutfit(porRol: porRol, mostrarProbador: true),
                  const SizedBox(height: 10),
                ],
              ],
            );
          },
        );
  }
}

// --------------------------- Pestañas píldora ----------------------------

/// Pestañas segmentadas de la referencia: contenedor píldora pizarra y la
/// pestaña activa en melocotón sólido con texto oscuro.
class _PestanasPildora extends StatelessWidget {
  const _PestanasPildora({
    required this.nombres,
    required this.seleccionada,
    required this.alElegir,
  });

  final List<String> nombres;
  final int seleccionada;
  final ValueChanged<int> alElegir;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final esquema = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: oscuro ? AppTheme.superficieAlt : const Color(0xFFF1EDE6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: oscuro ? AppTheme.borde : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        children: [
          for (var i = 0; i < nombres.length; i++)
            Expanded(
              child: InkWell(
                onTap: () => alElegir(i),
                borderRadius: BorderRadius.circular(999),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: seleccionada == i
                        ? AppTheme.melocoton
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    nombres[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: seleccionada == i
                          ? const Color(0xFF1A1512)
                          : esquema.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// --------------------------- Estado vacío común ----------------------------

Widget _vacio(
  BuildContext context, {
  required IconData icono,
  required String titulo,
  required String texto,
}) {
  final cs = Theme.of(context).colorScheme;
  return Card(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.champagne.withValues(alpha: 0.14),
              border: Border.all(
                color: AppTheme.champagne.withValues(alpha: 0.35),
              ),
            ),
            child: Icon(icono, size: 30, color: AppTheme.champagne),
          ),
          const SizedBox(height: 14),
          Text(
            titulo,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 6),
          Text(
            texto,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: cs.onSurfaceVariant, height: 1.45),
          ),
        ],
      ),
    ),
  );
}
