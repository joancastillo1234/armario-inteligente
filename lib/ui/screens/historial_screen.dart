import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/repositories/outfit_repository.dart';
import '../../providers/app_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/tarjeta_outfit.dart';

/// Historial de outfits utilizados.
class HistorialScreen extends ConsumerWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final historial = ref.watch(historialProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Historial')),
      body: historial.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('No se pudo cargar: $e')),
        data: (lista) {
          if (lista.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer
                            .withValues(alpha: 0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.history, size: 56),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Aún no hay outfits en el historial',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Cuando aceptes un outfit desde Inicio, quedará '
                      'registrado aquí con su fecha y el tiempo que hacía.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Theme.of(context).colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: lista.length,
            itemBuilder: (context, i) {
              final conjunto = lista[i];
              return _tarjeta(context, ref, conjunto);
            },
          );
        },
      ),
    );
  }

  Widget _tarjeta(
      BuildContext context, WidgetRef ref, ConjuntoConPrendas conjunto) {
    final formato = DateFormat('EEEE, d \'de\' MMMM yyyy', 'es');
    final fecha = conjunto.conjunto.fecha;
    final esquema = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formato.format(fecha),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                ),
                if (conjunto.conjunto.tempReal != null)
                  Text(
                    '${conjunto.conjunto.tempReal!.toStringAsFixed(0)}°C',
                    style: TextStyle(color: esquema.onSurfaceVariant),
                  ),
                IconButton(
                  tooltip: 'Eliminar del historial',
                  icon: const Icon(Icons.delete_outline, size: 20),
                  onPressed: () => _confirmarEliminar(context, ref, conjunto),
                ),
              ],
            ),
            if (conjunto.conjunto.condicion.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  conjunto.conjunto.condicion,
                  style: TextStyle(
                      fontSize: 12, color: esquema.onSurfaceVariant),
                ),
              ),
            TarjetaOutfit(porRol: conjunto.porRol, mostrarProbador: true),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmarEliminar(
    BuildContext context,
    WidgetRef ref,
    ConjuntoConPrendas conjunto,
  ) async {
    final salida = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar registro?'),
        content: const Text(
            'Se quitará este outfit del historial (las estadísticas de uso '
            'de las prendas no se deshacen).'),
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
    if (salida == true) {
      await ref
          .read(outfitRepoProvider)
          .eliminar(conjunto.conjunto.id);
      ref.invalidate(historialProvider);
    }
  }
}
