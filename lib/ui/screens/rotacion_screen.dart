import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';
import '../../domain/utils/duplicados.dart';
import '../../providers/app_providers.dart';
import '../widgets/prenda_card.dart';
import 'item_form_screen.dart';

/// Rotación del armario: aprovechamiento del inventario y estadísticas.
class RotacionScreen extends ConsumerStatefulWidget {
  const RotacionScreen({super.key});

  @override
  ConsumerState<RotacionScreen> createState() => _RotacionScreenState();
}

class _RotacionScreenState extends ConsumerState<RotacionScreen> {
  Categoria? _categoria;
  Estacion? _estacion;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        FutureBuilder<_Estadisticas>(
          future: _calcular(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              );
            }
            final e = snapshot.data;
            if (e == null) {
              return const Text('No se pudieron calcular las estadísticas.');
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Resumen general.
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.donut_small),
                            const SizedBox(width: 8),
                            const Text('Resumen del armario',
                                style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16)),
                            const Spacer(),
                            Text(
                              '${e.total} prendas',
                              style: TextStyle(
                                  color: esquema.onSurfaceVariant,
                                  fontSize: 13),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: LinearProgressIndicator(
                                  value: e.total == 0 ? 0 : e.usadas / e.total,
                                  minHeight: 10,
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Text(
                              '${(e.total == 0 ? 0 : e.usadas * 100 / e.total).toStringAsFixed(0)}% utilizadas',
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment:
                              MainAxisAlignment.spaceAround,
                          children: [
                            _datoResumen(
                                '${e.sinEstrenar}', 'sin estrenar'),
                            _datoResumen(
                                '${e.outfitsDistintos}', 'outfits distintos'),
                            _datoResumen(
                                '${e.menosDeUnaSemana}', 'usadas esta semana'),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Posibles duplicados: misma categoría, nombre y color
                // parecidos. El usuario decide si son el mismo artículo.
                if (e.duplicados.isNotEmpty) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.copy_all_rounded,
                                  size: 18,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .secondary),
                              const SizedBox(width: 8),
                              Text('Posibles duplicados',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Prendas con nombre y color muy parecidos: '
                            'revísalas por si son la misma.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 6),
                          for (final (a, b, s) in e.duplicados.take(5))
                            ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: const Icon(Icons.compare, size: 20),
                              title: Text(
                                '${a.nombre} ↔ ${b.nombre}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                              subtitle: Text(
                                  'semejanza ${(s * 100).round()}%',
                                  style: const TextStyle(fontSize: 11)),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) =>
                                      ItemFormScreen(prendaId: a.id),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Filtros por categoría y temporada.
                Wrap(
                  spacing: 8,
                  children: [
                    DropdownButton<Categoria?>(
                      value: _categoria,
                      hint: const Text('Todas las categorías'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Todas las categorías')),
                        for (final c in Categoria.values)
                          DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                      ],
                      onChanged: (c) => setState(() => _categoria = c),
                    ),
                    DropdownButton<Estacion?>(
                      value: _estacion,
                      hint: const Text('Todas las temporadas'),
                      items: [
                        const DropdownMenuItem(
                            value: null, child: Text('Todas las temporadas')),
                        for (final s in Estacion.values)
                          DropdownMenuItem(
                              value: s, child: Text(s.etiqueta)),
                      ],
                      onChanged: (s) => setState(() => _estacion = s),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Prendas sin estrenar.
                if (e.sinEstrenarLista.isNotEmpty) ...[
                  _tituloLista(
                      'Sin estrenar (${e.sinEstrenarLista.length})',
                      Icons.new_releases_outlined),
                  _filaPrendas(e.sinEstrenarLista),
                ],

                // Menos usadas.
                if (e.menosUsadas.isNotEmpty) ...[
                  _tituloLista('Las menos usadas', Icons.trending_down),
                  _filaPrendas(e.menosUsadas),
                ],

                // Mucho tiempo sin usar.
                if (e.sinUsarHaceMucho.isNotEmpty) ...[
                  _tituloLista(
                      'Hace mucho que no se usan', Icons.schedule),
                  _filaPrendas(e.sinUsarHaceMucho),
                ],

                if (e.sinEstrenarLista.isEmpty &&
                    e.menosUsadas.isEmpty &&
                    e.total == 0)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Añade prendas al armario para ver aquí cómo de '
                        'bien estás aprovechando tu ropa.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _tituloLista(String texto, IconData icono) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
      child: Row(
        children: [
          Icon(icono, size: 18),
          const SizedBox(width: 6),
          Text(texto,
              style:
                  const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _filaPrendas(List<Prenda> prendas) {
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: prendas.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final p = prendas[i];
          return SizedBox(
            width: 120,
            child: PrendaCard(
              prenda: p,
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                builder: (_) => ItemFormScreen(prendaId: p.id),
              )),
            ),
          );
        },
      ),
    );
  }

  Widget _datoResumen(String valor, String etiqueta) {
    return Column(
      children: [
        Text(valor,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
        Text(etiqueta,
            style: const TextStyle(fontSize: 11), textAlign: TextAlign.center),
      ],
    );
  }

  Future<_Estadisticas> _calcular() async {
    final itemRepo = ref.read(itemRepoProvider);
    final outfitRepo = ref.read(outfitRepoProvider);

    final todas = await itemRepo.verPrendas(
      categoria: _categoria,
      estacion: _estacion,
    ).first;

    final usadas = todas.where((p) => p.vecesUsado > 0).length;
    final sinEstrenar =
        todas.where((p) => p.vecesUsado == 0).toList();
    final menosUsadas = [...todas]
      ..sort((a, b) => a.vecesUsado.compareTo(b.vecesUsado));
    final sinUsarHaceMucho = [...todas]..sort((a, b) {
        final ua = a.ultimoUso;
        final ub = b.ultimoUso;
        if (ua == null && ub == null) return 0;
        if (ua == null) return -1;
        if (ub == null) return 1;
        return ua.compareTo(ub);
      });

    final outfitsDistintos = await outfitRepo.contarDistintos();
    final haceUnaSemana = DateTime.now().subtract(const Duration(days: 7));
    final usadasRecientes =
        todas.where((p) => p.ultimoUso != null && p.ultimoUso!.isAfter(haceUnaSemana)).length;

    return _Estadisticas(
      total: todas.length,
      usadas: usadas,
      sinEstrenar: sinEstrenar.length,
      outfitsDistintos: outfitsDistintos,
      menosDeUnaSemana: usadasRecientes,
      sinEstrenarLista: sinEstrenar.take(10).toList(),
      menosUsadas: menosUsadas
          .where((p) => p.vecesUsado > 0)
          .take(10)
          .toList(),
      sinUsarHaceMucho: sinUsarHaceMucho
          .where((p) => p.vecesUsado > 0)
          .take(10)
          .toList(),
      duplicados: posiblesDuplicados(todas),
    );
  }
}

class _Estadisticas {
  const _Estadisticas({
    required this.total,
    required this.usadas,
    required this.sinEstrenar,
    required this.outfitsDistintos,
    required this.menosDeUnaSemana,
    required this.sinEstrenarLista,
    required this.menosUsadas,
    required this.sinUsarHaceMucho,
    required this.duplicados,
  });

  final int total;
  final int usadas;
  final int sinEstrenar;
  final int outfitsDistintos;
  final int menosDeUnaSemana;
  final List<Prenda> sinEstrenarLista;
  final List<Prenda> menosUsadas;
  final List<Prenda> sinUsarHaceMucho;
  final List<ParDuplicado> duplicados;
}
