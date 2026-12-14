import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';
import '../../domain/utils/duplicados.dart';
import '../../providers/app_providers.dart';
import '../widgets/dialogo_paleta.dart';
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

    return Scaffold(
      appBar: AppBar(title: const Text('Estad\u00edsticas')),
      body: ListView(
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
                  // Resumen general con círculo de uso como en la referencia.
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
                              Expanded(
                                child: Text(
                                  'Resumen del armario',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${e.total} prendas',
                                style: TextStyle(
                                    color: esquema.onSurfaceVariant,
                                    fontSize: 13),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Círculo grande de uso del armario (referencia: 87%).
                          Row(
                            children: [
                              SizedBox(
                                width: 110,
                                height: 110,
                                child: Stack(
                                  children: [
                                    CircularProgressIndicator(
                                      value: e.total == 0 ? 0 : e.usadas / e.total,
                                      strokeWidth: 10,
                                      backgroundColor: esquema.onSurface
                                          .withValues(alpha: 0.12),
                                      color: AppTheme.exito,
                                    ),
                                    Center(
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '${(e.total == 0 ? 0 : e.usadas * 100 / e.total).round()}%',
                                            style: const TextStyle(
                                              fontFamily: 'Outfit',
                                              fontWeight: FontWeight.w800,
                                              fontSize: 26,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Uso del armario',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: esquema.onSurfaceVariant,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    _lineaDato(
                                      context,
                                      Icons.fiber_new_outlined,
                                      '${e.sinEstrenar} sin estrenar',
                                    ),
                                    const SizedBox(height: 9),
                                    _lineaDato(
                                      context,
                                      Icons.event_available_outlined,
                                      '${e.menosDeUnaSemana} usadas esta semana',
                                    ),
                                    const SizedBox(height: 9),
                                    _lineaDato(
                                      context,
                                      Icons.checkroom_outlined,
                                      '${e.outfitsDistintos} outfits distintos',
                                    ),
                                  ],
                                ),
                              ),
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
  
                  // Lavandería: prendas marcadas como «Lavándose» con
                  // retorno rápido a disponible.
                  if (e.lavandose.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.local_laundry_service,
                                    size: 18,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary),
                                const SizedBox(width: 8),
                                Text('Lavandería',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall),
                              ],
                            ),
                            const SizedBox(height: 4),
                            for (final p in e.lavandose)
                              ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: const Icon(Icons.check_circle_outline,
                                    size: 20),
                                title: Text(p.nombre,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 13)),
                                subtitle: const Text('Lavándose',
                                    style: TextStyle(fontSize: 11)),
                                trailing: TextButton(
                                  onPressed: () async {
                                    await ref
                                        .read(itemRepoProvider)
                                        .cambiarDisponibilidad(
                                            p.id, Disponibilidad.disponible);
                                    setState(() {});
                                  },
                                  child: const Text('Ya está limpia'),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
  
                  // Filtros por categoría y temporada, como píldoras.
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _pildoraFiltro<Categoria?>(
                        context,
                        valor: _categoria,
                        etiqueta: 'Todas las categorías',
                        elementos: [
                          const DropdownMenuItem(
                              value: null, child: Text('Todas las categorías')),
                          for (final c in Categoria.values)
                            DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                        ],
                        alCambiar: (c) => setState(() => _categoria = c),
                      ),
                      _pildoraFiltro<Estacion?>(
                        context,
                        valor: _estacion,
                        etiqueta: 'Todas las temporadas',
                        elementos: [
                          const DropdownMenuItem(
                              value: null, child: Text('Todas las temporadas')),
                          for (final s in Estacion.values)
                            DropdownMenuItem(
                                value: s, child: Text(s.etiqueta)),
                        ],
                        alCambiar: (s) => setState(() => _estacion = s),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
  
                  // Prendas sin estrenar.
                  if (e.sinEstrenarLista.isNotEmpty) ...[
                    _tituloLista(
                        'Sin estrenar', Icons.new_releases_outlined,
                        conteo: e.sinEstrenarLista.length),
                    _filaPrendas(e.sinEstrenarLista),
                  ],
  
                  // Menos usadas.
                  if (e.menosUsadas.isNotEmpty) ...[
                    _tituloLista('Las menos usadas', Icons.trending_down,
                        conteo: e.menosUsadas.length),
                    _filaPrendas(e.menosUsadas),
                  ],
  
                  // Mucho tiempo sin usar.
                  if (e.sinUsarHaceMucho.isNotEmpty) ...[
                    _tituloLista('Hace mucho que no se usan', Icons.schedule,
                        conteo: e.sinUsarHaceMucho.length),
                    _filaPrendas(e.sinUsarHaceMucho),
                  ],
  
                  // Las más usadas: útil para detectar concentración de uso.
                  if (e.masUsadas.isNotEmpty) ...[
                    _tituloLista('Las que más usas', Icons.trending_up,
                        conteo: e.masUsadas.take(8).length),
                    _filaPrendas(e.masUsadas.take(8).toList()),
                  ],
  
                  // Colores predominantes del armario.
                  if (e.coloresPredominantes.isNotEmpty) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.palette_outlined,
                                    size: 18,
                                    color: Theme.of(context)
                                        .colorScheme
                                        .secondary),
                                const SizedBox(width: 8),
                                Text('Colores predominantes',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleSmall),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 10,
                              runSpacing: 6,
                              children: [
                                for (final entrada
                                    in e.coloresPredominantes)
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CirculoColor(
                                        color: colorDeNombre(entrada.key) ??
                                            Colors.grey,
                                        tamano: 18,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                          '${entrada.key} (${entrada.value})',
                                          style: const TextStyle(
                                              fontSize: 12)),
                                    ],
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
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
      ),
    );
  }

  Widget _tituloLista(String texto, IconData icono, {int? conteo}) {
    final esquema = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
      child: Row(
        children: [
          Icon(icono, size: 18, color: esquema.primary),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      texto,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.w700,
                            color: esquema.onSurface,
                          ),
                    ),
                    if (conteo != null && conteo > 0) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: esquema.primaryContainer
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: esquema.primary
                                .withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '$conteo',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: esquema.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _filaPrendas(List<Prenda> prendas) {
    return SizedBox(
      height: 176,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: prendas.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final p = prendas[i];
          return SizedBox(
            width: 132,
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

  Widget _lineaDato(BuildContext context, IconData icono, String texto) {
    final esquema = Theme.of(context).colorScheme;
    return Row(
      children: [
        Icon(icono, size: 16, color: AppTheme.exito),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            texto,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              height: 1.2,
              color: esquema.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  /// Filtro desplegable con aspecto de píldora (como la referencia).
  Widget _pildoraFiltro<T>(
    BuildContext context, {
    required T valor,
    required String etiqueta,
    required List<DropdownMenuItem<T>> elementos,
    required ValueChanged<T?> alCambiar,
  }) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final esquema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: oscuro ? AppTheme.chipInactivo : const Color(0xFFF1EDE6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: oscuro ? AppTheme.borde : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: valor,
          hint: Text(
            etiqueta,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: esquema.onSurfaceVariant,
            ),
          ),
          icon: Icon(Icons.keyboard_arrow_down,
              size: 18, color: esquema.onSurfaceVariant),
          dropdownColor: oscuro ? AppTheme.superficie : Colors.white,
          borderRadius: BorderRadius.circular(16),
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: esquema.onSurface,
          ),
          items: elementos,
          onChanged: alCambiar,
        ),
      ),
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
    final lavandose = todas
        .where((p) => p.disponibilidad == Disponibilidad.lavandose)
        .toList();

    // Colores predominantes del armario (agrupados por tono parecido).
    final conteoColor = <String, int>{};
    for (final p in todas) {
      final nombre = nombreDeColor(colorDeHex(p.colorPrincipal));
      if (nombre != null) {
        conteoColor[nombre] = (conteoColor[nombre] ?? 0) + 1;
      }
    }
    final coloresOrdenados = conteoColor.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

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
      masUsadas: [...todas]
        ..sort((a, b) => b.vecesUsado.compareTo(a.vecesUsado))
      ..removeWhere((p) => p.vecesUsado == 0),
      lavandose: lavandose,
      coloresPredominantes: coloresOrdenados.take(6).toList(),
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
    required this.masUsadas,
    required this.lavandose,
    required this.coloresPredominantes,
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
  final List<Prenda> masUsadas;
  final List<Prenda> lavandose;
  final List<MapEntry<String, int>> coloresPredominantes;
}
