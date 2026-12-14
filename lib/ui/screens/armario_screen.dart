import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/busqueda/busqueda_natural.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';
import '../widgets/dialogo_paleta.dart';
import '../widgets/prenda_card.dart';
import 'importar_screen.dart';
import 'item_form_screen.dart';

/// Ordenaciones disponibles para el armario.
enum OrdenArmario { recientes, nombre, categoria, masUsadas, menosUsadas }

/// Armario: cuadrícula con todas las prendas, búsqueda natural, filtros
/// combinables, filtro cromático y ordenación.
class ArmarioScreen extends ConsumerStatefulWidget {
  const ArmarioScreen({super.key});

  @override
  ConsumerState<ArmarioScreen> createState() => _ArmarioScreenState();
}

class _ArmarioScreenState extends ConsumerState<ArmarioScreen> {
  final _buscador = TextEditingController();
  Timer? _debounce;

  String _texto = '';
  Categoria? _categoria;
  Estacion? _estacion;
  Disponibilidad? _disponibilidad;
  Estilo? _estilo;
  Color? _colorFiltro;
  OrdenArmario _orden = OrdenArmario.recientes;

  // Interpretación de la última búsqueda natural (para mostrar chips).
  FiltrosBusqueda _interpretacion = FiltrosBusqueda();

  @override
  void dispose() {
    _buscador.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _cambiarTexto(String v) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      setState(() {
        _texto = v;
        _interpretacion = interpretarBusqueda(v);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(itemRepoProvider);
    final esquema = Theme.of(context).colorScheme;
    final hayFiltros =
        _categoria != null ||
        _estacion != null ||
        _disponibilidad != null ||
        _estilo != null ||
        _colorFiltro != null;

    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 2),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Mi Armario',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                    ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _buscador,
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, size: 20),
                      hintText: 'Buscar prendas…',
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(
                          color: esquema.outline.withValues(alpha: 0.35),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(999),
                        borderSide: BorderSide(
                          color: esquema.outline.withValues(alpha: 0.35),
                        ),
                      ),
                      filled: true,
                      fillColor: Theme.of(context).brightness == Brightness.dark
                          ? AppTheme.chipInactivo
                          : const Color(0xFFF1EDE6),
                      suffixIcon: _texto.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _buscador.clear();
                                setState(() {
                                  _texto = '';
                                  _interpretacion = FiltrosBusqueda();
                                });
                              },
                            )
                          : null,
                    ),
                    onChanged: _cambiarTexto,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Filtrar y ordenar',
                  onPressed: () => _hojaOrden(context),
                  icon: Badge(
                    isLabelVisible: hayFiltros,
                    child: const Icon(Icons.tune),
                  ),
                ),
              ],
            ),
          ),
          // Chips de la interpretación de búsqueda natural.
          if (!_interpretacion.vacia)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    for (final e in _interpretacion.etiquetas)
                      Chip(
                        label: Text(e, style: const TextStyle(fontSize: 11)),
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                  ],
                ),
              ),
            ),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              children: [
                _chipCategoria(null, esquema),
                for (final c in Categoria.values) _chipCategoria(c, esquema),
              ],
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                for (final e in Estacion.values) _chipEstacion(e, esquema),
                const SizedBox(width: 8),
                for (final e in Estilo.values) _chipEstilo(e, esquema),
                const SizedBox(width: 8),
                for (final d in Disponibilidad.values.skip(1))
                  _chipDisponibilidad(d, esquema),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Prenda>>(
              stream: repo.verPrendas(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                var prendas = snapshot.data ?? const <Prenda>[];

                // Filtros estructurales + búsqueda natural, en memoria
                // (instantáneo hasta 1.000 prendas).
                if (_categoria != null) {
                  prendas = prendas
                      .where((p) => p.categoria == _categoria)
                      .toList();
                }
                if (_estacion != null) {
                  prendas = prendas
                      .where((p) => p.estaciones.contains(_estacion))
                      .toList();
                }
                if (_disponibilidad != null) {
                  prendas = prendas
                      .where((p) => p.disponibilidad == _disponibilidad)
                      .toList();
                }
                if (_estilo != null) {
                  prendas = prendas.where((p) => p.estilo == _estilo).toList();
                }
                if (_colorFiltro != null) {
                  prendas = prendas
                      .where(
                        (p) =>
                            coloresParecidos(
                              _colorFiltro!,
                              colorDeHex(p.colorPrincipal),
                            ) ||
                            coloresSecundariosDe(p.coloresSecundarios)
                                .any((c) => coloresParecidos(_colorFiltro!, c)),
                      )
                      .toList();
                }
                if (_texto.trim().isNotEmpty) {
                  if (!_interpretacion.vacia) {
                    prendas = prendas
                        .where((p) => cumpleFiltros(p, _interpretacion))
                        .toList();
                  } else {
                    final t = _texto.trim().toLowerCase();
                    prendas = prendas
                        .where(
                          (p) =>
                              p.nombre.toLowerCase().contains(t) ||
                              p.subcategoria.toLowerCase().contains(t),
                        )
                        .toList();
                  }
                }
                prendas = _ordenar(prendas);

                if (prendas.isEmpty) {
                  return _estadoVacio(esquema);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 12, 2),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              prendas.length == 1
                                  ? '1 prenda'
                                  : '${prendas.length} prendas',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleSmall
                                  ?.copyWith(
                                    fontFamily: 'Outfit',
                                    fontWeight: FontWeight.w700,
                                    color: esquema.onSurface,
                                  ),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: () => _hojaOrden(context),
                            icon: const Icon(Icons.swap_vert, size: 16),
                            label: const Text(
                              'Ordenar',
                              style: TextStyle(fontSize: 12),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        gridDelegate:
                            const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: prendas.length,
                        itemBuilder: (context, i) {
                          final prenda = prendas[i];
                          return PrendaCard(
                            prenda: prenda,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    ItemFormScreen(prendaId: prenda.id),
                              ),
                            ),
                            onLongPress: () =>
                                _hojaDisponibilidad(context, ref, prenda),
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<Prenda> _ordenar(List<Prenda> prendas) {
    final lista = [...prendas];
    switch (_orden) {
      case OrdenArmario.recientes:
        lista.sort((a, b) => b.fechaAlta.compareTo(a.fechaAlta));
      case OrdenArmario.nombre:
        lista.sort((a, b) => a.nombre.compareTo(b.nombre));
      case OrdenArmario.categoria:
        lista
          ..sort((a, b) => a.nombre.compareTo(b.nombre))
          ..sort((a, b) => a.categoria.index.compareTo(b.categoria.index));
      case OrdenArmario.masUsadas:
        lista.sort((a, b) => b.vecesUsado.compareTo(a.vecesUsado));
      case OrdenArmario.menosUsadas:
        lista.sort((a, b) => a.vecesUsado.compareTo(b.vecesUsado));
    }
    return lista;
  }

  Widget _chipCategoria(Categoria? c, ColorScheme esquema) {
    final seleccionada = _categoria == c;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(c?.etiqueta ?? 'Todas'),
        selected: seleccionada,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          setState(() => _categoria = seleccionada ? null : c);
        },
      ),
    );
  }

  Widget _chipEstacion(Estacion e, ColorScheme esquema) {
    final seleccionada = _estacion == e;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(e.etiqueta),
        selected: seleccionada,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          setState(() => _estacion = seleccionada ? null : e);
        },
      ),
    );
  }

  Widget _chipEstilo(Estilo e, ColorScheme esquema) {
    final seleccionado = _estilo == e;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(e.etiqueta),
        selected: seleccionado,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          setState(() => _estilo = seleccionado ? null : e);
        },
      ),
    );
  }

  Widget _chipDisponibilidad(Disponibilidad d, ColorScheme esquema) {
    final seleccionada = _disponibilidad == d;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(d.etiqueta),
        selected: seleccionada,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          setState(() => _disponibilidad = seleccionada ? null : d);
        },
      ),
    );
  }

  /// Hoja de ordenación y filtro cromático.
  Future<void> _hojaOrden(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: StatefulBuilder(
          builder: (context, setEstadoHoja) => ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            children: [
              Text(
                'Ordenar por',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 8),
              RadioGroup<OrdenArmario>(
                groupValue: _orden,
                onChanged: (v) {
                  final orden = v;
                  if (orden == null) return;
                  Navigator.of(context).pop();
                  setState(() => _orden = orden);
                },
                child: Column(
                  children: [
                    for (final orden in OrdenArmario.values)
                      RadioListTile<OrdenArmario>(
                        dense: true,
                        value: orden,
                        title: Text(switch (orden) {
                          OrdenArmario.recientes => 'Más recientes',
                          OrdenArmario.nombre => 'Nombre (A-Z)',
                          OrdenArmario.categoria => 'Por categoría',
                          OrdenArmario.masUsadas => 'Más usadas',
                          OrdenArmario.menosUsadas => 'Menos usadas (rotación)',
                        }),
                      ),
                  ],
                ),
              ),
              const Divider(),
              Text(
                'Filtro por color',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final (_, valor) in paletaBase)
                    GestureDetector(
                      onTap: () {
                        Navigator.of(context).pop();
                        setState(
                          () => _colorFiltro =
                              _colorFiltro == colorDePaleta(valor)
                              ? null
                              : colorDePaleta(valor),
                        );
                      },
                      child: CirculoColor(
                        color: colorDePaleta(valor),
                        tamano: 30,
                        seleccionado: _colorFiltro == colorDePaleta(valor),
                      ),
                    ),
                  const SizedBox(width: 8),
                  OutlinedButton.icon(
                    onPressed: () async {
                      final elegido = await showDialog<Color>(
                        context: context,
                        builder: (_) => DialogoPaleta(
                          colorInicial:
                              _colorFiltro ?? colorDePaleta(0xFF1976D2),
                          titulo: 'Filtrar por un color exacto',
                        ),
                      );
                      if (elegido != null && context.mounted) {
                        Navigator.of(context).pop();
                        setState(() => _colorFiltro = elegido);
                      }
                    },
                    icon: const Icon(Icons.colorize, size: 18),
                    label: const Text('Cualquier color'),
                  ),
                  if (_colorFiltro != null)
                    TextButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() => _colorFiltro = null);
                      },
                      icon: const Icon(Icons.close, size: 16),
                      label: const Text('Quitar filtro'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _estadoVacio(ColorScheme esquema) {
    final conFiltros =
        _texto.isNotEmpty ||
        _categoria != null ||
        _estacion != null ||
        _disponibilidad != null ||
        _estilo != null ||
        _colorFiltro != null;
    final tokens = context.tokens;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: esquema.surface,
              borderRadius: BorderRadius.circular(tokens.radioTarjetaGrande),
              border: Border.all(
                color: esquema.outlineVariant.withValues(alpha: 0.45),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.champagne.withValues(alpha: 0.14),
                    border: Border.all(
                      color: AppTheme.champagne.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Icon(
                    conFiltros ? Icons.search_off : Icons.checkroom,
                    size: 38,
                    color: AppTheme.champagne,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  conFiltros ? 'Sin resultados' : 'Tu armario está vacío',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  conFiltros
                      ? 'Ninguna prenda coincide con estos filtros. '
                            'Prueba a quitar alguno o busca de otra forma.'
                      : 'Añade tu primera prenda con una foto: el modelo '
                            'local reconocerá el tipo y el color sin conexión.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: esquema.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                if (conFiltros)
                  OutlinedButton.icon(
                    onPressed: () {
                      _buscador.clear();
                      setState(() {
                        _texto = '';
                        _interpretacion = FiltrosBusqueda();
                        _categoria = null;
                        _estacion = null;
                        _disponibilidad = null;
                        _estilo = null;
                        _colorFiltro = null;
                      });
                    },
                    icon: const Icon(Icons.filter_alt_off_outlined),
                    label: const Text('Quitar filtros'),
                  )
                else ...[
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ItemFormScreen()),
                    ),
                    icon: const Icon(Icons.add_a_photo_outlined),
                    label: const Text('Añadir prenda'),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const ImportarScreen()),
                    ),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Importar fotografías'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Hoja inferior para cambiar rápidamente la disponibilidad de una prenda.
Future<void> _hojaDisponibilidad(
  BuildContext context,
  WidgetRef ref,
  Prenda prenda,
) async {
  final repo = ref.read(itemRepoProvider);
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              prenda.nombre,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 4),
          for (final d in Disponibilidad.values)
            ListTile(
              leading: Icon(switch (d) {
                Disponibilidad.disponible => Icons.check_circle_outline,
                Disponibilidad.enUso => Icons.accessibility_new,
                Disponibilidad.lavandose => Icons.local_laundry_service,
                Disponibilidad.noDisponible => Icons.block,
              }),
              title: Text(d.etiqueta),
              trailing: prenda.disponibilidad == d
                  ? const Icon(Icons.check)
                  : null,
              onTap: () {
                repo.cambiarDisponibilidad(prenda.id, d);
                Navigator.of(context).pop();
              },
            ),
          const Divider(height: 24),
          ListTile(
            leading: Icon(
              prenda.favorita ? Icons.favorite : Icons.favorite_outline,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: Text(
              prenda.favorita ? 'Quitar de favoritas' : 'Marcar como favorita',
            ),
            subtitle: const Text(
              'El motor la priorizará en las recomendaciones',
            ),
            onTap: () {
              repo.cambiarFavorita(prenda.id, !prenda.favorita);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: Icon(
              prenda.enDescarte ? Icons.style : Icons.style_outlined,
              color: prenda.enDescarte
                  ? Theme.of(context).colorScheme.error
                  : null,
            ),
            title: Text(
              prenda.enDescarte
                  ? 'Volver a usar en recomendaciones'
                  : 'No encaja con mi estilo',
            ),
            subtitle: const Text('Excluida del motor; sigue en el armario'),
            onTap: () {
              repo.cambiarEnDescarte(prenda.id, !prenda.enDescarte);
              Navigator.of(context).pop();
            },
          ),
          ListTile(
            leading: Icon(
              Icons.edit_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            title: const Text('Editar ficha'),
            onTap: () {
              Navigator.of(context).pop();
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ItemFormScreen(prendaId: prenda.id),
                ),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}
