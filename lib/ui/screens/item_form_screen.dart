import 'dart:io';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../data/services/atributos_locales.dart';
import '../../data/services/clasificador_local.dart';
import '../../data/services/reconocimiento_service.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';
import '../widgets/dialogo_paleta.dart';
import '../widgets/seccion_prendas_parecidas.dart';

/// Ficha de una prenda: alta, edición, fotografía y clasificación.
///
/// La fotografía es protagonista y el análisis con IA (si está
/// configurada) se lanza SOLO al elegir la imagen; los resultados llegan
/// como sugerencias marcadas que el usuario puede modificar todos los
/// campos antes de guardar.
///
/// Ciclo de vida de las fotografías: sustituir o quitar la foto prepara
/// los cambios como PENDIENTES y no toca los archivos anteriores; estos
/// solo se eliminan cuando la base de datos confirma el guardado. Si el
/// usuario cancela, la ficha y sus archivos originales quedan intactos.
class ItemFormScreen extends ConsumerStatefulWidget {
  const ItemFormScreen({super.key, this.prendaId});

  final int? prendaId;

  @override
  ConsumerState<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends ConsumerState<ItemFormScreen> {
  final _claveForm = GlobalKey<FormState>();

  final _nombre = TextEditingController();
  final _subcategoria = TextEditingController();
  final _material = TextEditingController();
  final _tempMin = TextEditingController();
  final _tempMax = TextEditingController();
  final _manga = TextEditingController();
  final _cuello = TextEditingController();
  final _corte = TextEditingController();
  final _ajuste = TextEditingController();
  final _longitud = TextEditingController();
  final _cierre = TextEditingController();
  final _estampado = TextEditingController();
  final _textura = TextEditingController();
  final _detalles = TextEditingController();
  final _uso = TextEditingController();

  Categoria _categoria = Categoria.camisetas;
  Set<Estacion> _estaciones = Estacion.values.toSet();
  Estilo _estilo = Estilo.casual;
  double _formalidad = 2;
  Disponibilidad _disponibilidad = Disponibilidad.disponible;
  bool _favorita = false;
  bool _enDescarte = false;
  Color _colorPrincipal = colorDeHex('#9E9E9E');
  final List<Color> _secundarios = [];
  final List<String> _usos = [];

  // ---- Ciclo de vida de la fotografía -----------------------------------
  // _fotoOriginal/_thumbOriginal: archivos que referenciaba la ficha.
  // _fotoNueva/_thumbNueva: archivos nuevos PENDIENTES de guardar.
  // _fotoQuitada: el usuario quiere quitar la foto (pendiente también).
  String? _fotoOriginal;
  String? _thumbOriginal;
  String? _fotoNueva;
  String? _thumbNueva;
  bool _fotoQuitada = false;
  bool _guardado = false;

  // ---- Estado de la pantalla --------------------------------------------
  bool _tempsEditadas = false;
  bool _colorEditadoManual = false;
  bool _cargando = true;
  bool _guardando = false;
  bool _analizandoColores = false;

  // ---- IA ---------------------------------------------------------------
  bool _iaCargando = false;
  String? _errorIA;
  SugerenciaReconocimiento? _sugerencia;
  /// Campos rellenados por modelos de visión (clasificador local ONNX o
  /// proveedor externo de IA). Se distinguen de los rellenados por reglas
  /// locales deterministas (_camposReglaLocal) y del usuario.
  final Set<String> _camposIA = {};
  /// Campos rellenados por reglas locales deterministas (atributos_locales.dart).
  /// Se muestran al usuario como "estimado por reglas", no como detección IA.
  final Set<String> _camposReglaLocal = {};

  Prenda? _existente;

  @override
  void initState() {
    super.initState();
    _tempMin.text = _categoria.tempMinDefecto.toStringAsFixed(0);
    _tempMax.text = _categoria.tempMaxDefecto.toStringAsFixed(0);
    _cargar();
  }

  @override
  void dispose() {
    for (final c in [
      _nombre, _subcategoria, _material, _tempMin, _tempMax, _manga,
      _cuello, _corte, _ajuste, _longitud, _cierre, _estampado, _textura,
      _detalles, _uso,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _cargar() async {
    if (widget.prendaId == null) {
      setState(() => _cargando = false);
      return;
    }
    final prenda = await ref.read(itemRepoProvider).prendaPorId(widget.prendaId!);
    if (prenda == null) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    setState(() {
      _existente = prenda;
      _nombre.text = prenda.nombre;
      _subcategoria.text = prenda.subcategoria;
      _material.text = prenda.material ?? '';
      _manga.text = prenda.manga ?? '';
      _cuello.text = prenda.cuello ?? '';
      _corte.text = prenda.corte ?? '';
      _ajuste.text = prenda.ajuste ?? '';
      _longitud.text = prenda.longitud ?? '';
      _cierre.text = prenda.cierre ?? '';
      _estampado.text = prenda.estampado ?? '';
      _textura.text = prenda.textura ?? '';
      _detalles.text = prenda.detalles ?? '';
      _usos.addAll(_listaDeCsv(prenda.usos));
      _categoria = prenda.categoria;
      _estaciones = prenda.estaciones;
      _estilo = prenda.estilo;
      _formalidad = prenda.formalidad.toDouble();
      _disponibilidad = prenda.disponibilidad;
      _favorita = prenda.favorita;
      _enDescarte = prenda.enDescarte;
      _colorPrincipal = colorDeHex(prenda.colorPrincipal);
      _secundarios
        ..clear()
        ..addAll(coloresSecundariosDe(prenda.coloresSecundarios));
      _tempMin.text = prenda.tempMin?.toStringAsFixed(0) ?? '';
      _tempMax.text = prenda.tempMax?.toStringAsFixed(0) ?? '';
      _fotoOriginal = prenda.fotoPath;
      _thumbOriginal = prenda.thumbPath;
      _cargando = false;
    });
  }

  // ---------------------------- Construcción ------------------------------

  @override
  Widget build(BuildContext context) {
    final enEdicion = _existente != null;
    final esquema = Theme.of(context).colorScheme;
    final todasLasPrendas = ref.watch(prendasRecientesProvider).maybeWhen(
          data: (t) => t,
          orElse: () => const <Prenda>[],
        );

    return PopScope(
      onPopInvokedWithResult: (pop, _) {
        if (pop) _alSalir();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(enEdicion ? 'Editar prenda' : 'Nueva prenda'),
        ),
        body: _cargando
            ? const Center(child: CircularProgressIndicator())
            : Form(
                key: _claveForm,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 720),
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                    _seccionFoto(),
                    const SizedBox(height: 16),
                    _tarjeta('Identificación', Icons.label_outline, [
                      TextFormField(
                        controller: _nombre,
                        decoration: InputDecoration(
                          labelText: 'Nombre o descripción',
                          hintText: 'Ej.: Camisa azul de cuadros',
                          suffixIcon: _marcadorIA('nombre'),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Escribe un nombre'
                            : null,
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<Categoria>(
                        initialValue: _categoria,
                        decoration: InputDecoration(
                            labelText: 'Categoría',
                            suffixIcon: _marcadorIA('categoria')),
                        items: [
                          for (final c in Categoria.values)
                            DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                        ],
                        onChanged: (c) => _cambiarCategoria(c),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _subcategoria,
                        decoration: InputDecoration(
                          labelText: 'Subcategoría (opcional)',
                          hintText: 'Ej.: manga larga, vaquero, zapatilla…',
                          suffixIcon: _marcadorIA('subcategoria'),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ]),
                    const SizedBox(height: 14),
                    _tarjeta('Colores', Icons.palette_outlined, [
                      Row(
                        children: [
                          CirculoColor(color: _colorPrincipal, tamano: 42),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    'Principal · ${hexDeColor(_colorPrincipal)}',
                                    style: Theme.of(context)
                                        .textTheme
                                        .labelMedium),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: [
                                    OutlinedButton(
                                      onPressed: _elegirColorPrincipal,
                                      child: const Text('Elegir color'),
                                    ),
                                    if (_rutaEfectivaFoto != null)
                                      _analizandoColores
                                          ? const SizedBox(
                                              width: 24,
                                              height: 24,
                                              child:
                                                  CircularProgressIndicator(
                                                      strokeWidth: 2))
                                          : TextButton(
                                              onPressed: () =>
                                                  _detectarColoresDeFoto(
                                                      forzar: true),
                                              child: const Text(
                                                  'Detectar de la foto'),
                                            ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text('Colores secundarios',
                          style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final c in _secundarios)
                            GestureDetector(
                              onTap: () => _editarSecundario(c),
                              child: InputChip(
                                avatar: CirculoColor(color: c, tamano: 22),
                                label: Text(hexDeColor(c),
                                    style:
                                        const TextStyle(fontSize: 11)),
                                onDeleted: () =>
                                    setState(() => _secundarios.remove(c)),
                              ),
                            ),
                          OutlinedButton.icon(
                            onPressed: _anadirColorSecundario,
                            icon: const Icon(Icons.add, size: 18),
                            label: const Text('Añadir'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Toca un color para ajustarlo; añade todos los que '
                        'tenga la prenda.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ]),
                    const SizedBox(height: 14),
                    _tarjeta('Características', Icons.texture, [
                      _campoTexto(_manga, 'Tipo de manga',
                          'Ej.: manga corta, manga larga, sin mangas',
                          ia: 'manga'),
                      const SizedBox(height: 10),
                      _campoTexto(_cuello, 'Tipo de cuello',
                          'Ej.: redondo, cuello camisa, capucha', ia: 'cuello'),
                      const SizedBox(height: 10),
                      _campoTexto(_corte, 'Corte',
                          'Ej.: recto, slim, oversized', ia: 'corte'),
                      const SizedBox(height: 10),
                      _campoTexto(_ajuste, 'Ajuste',
                          'Ej.: ajustado, regular, holgado', ia: 'ajuste'),
                      const SizedBox(height: 10),
                      _campoTexto(_longitud, 'Longitud',
                          'Ej.: a la cadera, al tobillo', ia: 'longitud'),
                      const SizedBox(height: 10),
                      _campoTexto(_cierre, 'Tipo de cierre',
                          'Ej.: botones, cremallera, sin cierre', ia: 'cierre'),
                      const SizedBox(height: 10),
                      _campoTexto(_estampado, 'Estampado o patrón',
                          'Ej.: liso, cuadros, rayas, flores', ia: 'estampado'),
                      const SizedBox(height: 10),
                      _campoTexto(_textura, 'Textura aparente',
                          'Ej.: punto grueso, liso, ante', ia: 'textura'),
                      const SizedBox(height: 10),
                      _campoTexto(_material, 'Material (si se conoce)',
                          'Ej.: algodón, lana, ante…',
                          ia: 'material',
                          ayuda: 'La IA solo propone lo que parece a la '
                              'vista: confirma la composición si la conoces.'),
                    ]),
                    const SizedBox(height: 14),
                    _tarjeta('Clasificación', Icons.category_outlined, [
                      DropdownButtonFormField<Estilo>(
                        initialValue: _estilo,
                        decoration: InputDecoration(
                            labelText: 'Estilo',
                            suffixIcon: _marcadorIA('estilo')),
                        items: [
                          for (final e in Estilo.values)
                            DropdownMenuItem(value: e, child: Text(e.etiqueta)),
                        ],
                        onChanged: (e) => setState(() => _estilo = e!),
                      ),
                      const SizedBox(height: 14),
                      Text(
                          'Formalidad: ${_formalidad.round()} de 5'
                          '${_camposIA.contains('formalidad') ? '  · sugerido por IA' : ''}',
                          style: Theme.of(context).textTheme.labelMedium),
                      Slider(
                        value: _formalidad,
                        min: 1,
                        max: 5,
                        divisions: 4,
                        label: switch (_formalidad.round()) {
                          1 => 'Muy informal',
                          2 => 'Informal',
                          3 => 'Versátil',
                          4 => 'Formal',
                          _ => 'Muy formal',
                        },
                        onChanged: (v) => setState(() => _formalidad = v),
                      ),
                      const SizedBox(height: 8),
                      Text('Estaciones recomendadas',
                          style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final e in Estacion.values)
                            FilterChip(
                              label: Text(e.etiqueta),
                              selected: _estaciones.contains(e),
                              onSelected: (sel) => setState(() {
                                sel
                                    ? _estaciones.add(e)
                                    : _estaciones.remove(e);
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text('Uso en ocasiones',
                          style: Theme.of(context).textTheme.labelMedium),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          for (final u in _usos)
                            InputChip(
                              label: Text(u),
                              onDeleted: () => setState(() => _usos.remove(u)),
                            ),
                          SizedBox(
                            width: 190,
                            child: TextField(
                              controller: _uso,
                              decoration: const InputDecoration(
                                hintText: 'Ej.: oficina, paseo…',
                                isDense: true,
                              ),
                              onSubmitted: _anadirUso,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Añadir uso',
                            onPressed: () => _anadirUso(_uso.text),
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 14),
                    _tarjeta('Temperatura de uso (°C)', Icons.thermostat, [
                      Text(
                        'Rango cómodo para ponérsela. La IA propone una '
                        'estimación: ajústalo a tu gusto.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              controller: _tempMin,
                              decoration: const InputDecoration(
                                labelText: 'Mínima',
                                suffixText: '°C',
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _tempsEditadas = true,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _tempMax,
                              decoration: const InputDecoration(
                                labelText: 'Máxima',
                                suffixText: '°C',
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) => _tempsEditadas = true,
                            ),
                          ),
                        ],
                      ),
                    ]),
                    const SizedBox(height: 14),
                    _tarjeta('Estado', Icons.inventory_2_outlined, [
                      DropdownButtonFormField<Disponibilidad>(
                        initialValue: _disponibilidad,
                        decoration:
                            const InputDecoration(labelText: 'Disponibilidad'),
                        items: [
                          for (final d in Disponibilidad.values)
                            DropdownMenuItem(
                                value: d, child: Text(d.etiqueta)),
                        ],
                        onChanged: (d) => setState(() => _disponibilidad = d!),
                      ),
                      const SizedBox(height: 4),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Prenda favorita'),
                        subtitle: const Text(
                            'El motor la priorizará en las recomendaciones.'),
                        value: _favorita,
                        onChanged: (v) => setState(() => _favorita = v),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('No encaja con mi estilo'),
                        subtitle: const Text(
                            'Sigue en el armario, pero el motor no la usará.'),
                        value: _enDescarte,
                        onChanged: (v) => setState(() => _enDescarte = v),
                      ),
                      if (enEdicion) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Dada de alta el ${_fechaCorta(_existente!.fechaAlta)} · '
                          'usada ${_existente!.vecesUsado} ${_existente!.vecesUsado == 1 ? 'vez' : 'veces'}'
                          '${_existente!.ultimoUso != null ? ' · último uso: ${_fechaCorta(_existente!.ultimoUso!)}' : ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ]),
                    const SizedBox(height: 20),
                    if (_existente != null) ...[
                      SeccionPrendasParecidas(
                        referencia: _existente!,
                        todasLasPrendas: todasLasPrendas,
                      ),
                      const SizedBox(height: 16),
                    ],
                    FilledButton.icon(
                      onPressed: _guardando ? null : _guardar,
                      icon: _guardando
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.check),
                      label: const Text('Guardar prenda'),
                    ),
                    if (enEdicion) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: _guardando ? null : _eliminar,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: esquema.error,
                        ),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar prenda'),
                      ),
                    ],
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
          ),
        ),
    );
  }

  // ------------------------------ Secciones -------------------------------

  Widget _tarjeta(
      String titulo, IconData icono, List<Widget> contenido) {
    final conIA = _seccionConIA(titulo);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, size: 19,
                    color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(titulo,
                      style: Theme.of(context).textTheme.titleSmall),
                ),
                if (conIA)
                  Tooltip(
                    message: 'Campos sugeridos por la IA; puedes modificarlos',
                    child: Chip(
                      avatar: const Icon(Icons.auto_awesome,
                          size: 14),
                      label: const Text('IA',
                          style: TextStyle(fontSize: 11)),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      labelPadding:
                          const EdgeInsets.symmetric(horizontal: 2),
                      backgroundColor: Theme.of(context)
                          .colorScheme
                          .secondaryContainer,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            ...contenido,
          ],
        ),
      ),
    );
  }

  bool _seccionConIA(String titulo) => switch (titulo) {
        'Identificación' => _camposIA
            .intersection({'nombre', 'categoria', 'subcategoria'}).isNotEmpty,
        'Colores' => _camposIA.contains('colores'),
        'Características' => _camposIA.intersection({
            'manga', 'cuello', 'corte', 'ajuste', 'longitud', 'cierre',
            'estampado', 'textura', 'material',
          }).isNotEmpty,
        'Clasificación' => _camposIA.intersection({
            'estilo', 'formalidad', 'estaciones', 'usos',
          }).isNotEmpty,
        'Temperatura de uso (°C)' =>
          _camposIA.intersection({'temp_min', 'temp_max'}).isNotEmpty,
        _ => false,
      };

  Widget _marcadorIA(String campo) {
    if (!_camposIA.contains(campo)) return const SizedBox.shrink();
    return Tooltip(
      message: 'Sugerido por la IA',
      child: const Icon(Icons.auto_awesome, size: 16),
    );
  }

  Widget _campoTexto(
    TextEditingController controlador,
    String etiqueta,
    String pista, {
    String? ia,
    String? ayuda,
  }) {
    return TextFormField(
      controller: controlador,
      decoration: InputDecoration(
        labelText: etiqueta,
        hintText: pista,
        helperText: ayuda,
        isDense: true,
        suffixIcon: ia == null ? null : _marcadorIA(ia),
      ),
      textCapitalization: TextCapitalization.sentences,
    );
  }

  Widget _seccionFoto() {
    final ruta = _rutaEfectivaFoto;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: () => _elegirFoto(false),
                child: Container(
                  height: 260,
                  width: double.infinity,
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withValues(alpha: 0.4),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      ruta != null
                          ? Image.file(
                              File(ruta),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Center(
                                child: Icon(Icons.add_a_photo, size: 48),
                              ),
                            )
                          : const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_a_photo, size: 44),
                                  SizedBox(height: 8),
                                  Text('Toca para añadir una fotografía'),
                                ],
                              ),
                            ),
                      // Viñeta circular en los bordes para dar profundidad.
                      Positioned.fill(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              center: Alignment.center,
                              radius: 1.15,
                              colors: [
                                Colors.transparent,
                                Colors.transparent,
                                Colors.black.withValues(
                                  alpha: oscuro ? 0.45 : 0.15),
                              ],
                              stops: const [0.55, 0.80, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_iaCargando || _analizandoColores)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: Theme.of(context)
                          .colorScheme
                          .surface
                          .withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child:
                              CircularProgressIndicator(strokeWidth: 2),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _iaCargando
                              ? 'Identificando con IA…'
                              : 'Detectando colores…',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          // Aviso de resultado de IA o análisis local.
          if (_sugerencia != null) ...[
            Container(
              width: double.infinity,
              color: Theme.of(context)
                  .colorScheme
                  .primaryContainer
                  .withValues(alpha: 0.55),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(_sugerencia!.esLocal
                      ? Icons.phone_android
                      : Icons.auto_awesome, size: 17),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _sugerencia!.esLocal
                          ? 'Identificada en el dispositivo, sin conexión '
                              '(confianza ${(_sugerencia!.confianza * 100).round()}%). '
                              'Revisa y corrige lo que quieras.'
                          : 'Identificada con IA (confianza '
                              '${(_sugerencia!.confianza * 100).round()}%). '
                              'Los campos marcados son sugerencias: revísalos y '
                              'corrige lo que quieras antes de guardar.',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                  TextButton(
                    onPressed: _iaCargando
                        ? null
                        : () => _sugerencia!.esLocal
                            ? _analizarLocal()
                            : _analizarConIA(),
                    child: const Text('Repetir'),
                  ),
                ],
              ),
            ),
            // Hipótesis alternativas del clasificador local: un toque para
            // cambiar si la principal no acierta.
            if (_sugerencia!.esLocal &&
                _sugerencia!.alternativas.length > 1)
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                color: Theme.of(context)
                    .colorScheme
                    .surfaceContainerHighest
                    .withValues(alpha: 0.5),
                child: Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('¿No es ${_sugerencia!.subcategoria ?? 'eso'}?',
                        style: Theme.of(context).textTheme.labelSmall),
                    for (final alternativa in _sugerencia!.alternativas.skip(1))
                      ActionChip(
                        label: Text(
                            '${_mayuscula(alternativa.subcategoria.isNotEmpty ? alternativa.subcategoria : alternativa.categoria.etiqueta.toLowerCase())} '
                            '(${(alternativa.probabilidad * 100).round()}%)',
                            style: const TextStyle(fontSize: 11)),
                        onPressed: () =>
                            _elegirAlternativa(alternativa),
                      ),
                  ],
                ),
              ),
          ],
          if (_errorIA != null)
            Container(
              width: double.infinity,
              color: Theme.of(context)
                  .colorScheme
                  .errorContainer
                  .withValues(alpha: 0.55),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  Icon(Icons.error_outline,
                      size: 17,
                      color: Theme.of(context).colorScheme.onErrorContainer),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(_errorIA!,
                        style: const TextStyle(fontSize: 12)),
                  ),
                  TextButton(
                    onPressed:
                        _iaCargando ? null : () => _analizarConIA(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Wrap(
              spacing: 8,
              alignment: WrapAlignment.center,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _elegirFoto(false),
                  icon: const Icon(Icons.photo_library, size: 18),
                  label: const Text('Galería'),
                ),
                if (Platform.isAndroid)
                  OutlinedButton.icon(
                    onPressed: () => _elegirFoto(true),
                    icon: const Icon(Icons.photo_camera, size: 18),
                    label: const Text('Cámara'),
                  ),
                if (ruta != null && !_iaCargando)
                  OutlinedButton.icon(
                    onPressed: () async {
                      // El clasificador local SIEMPRE corre primero: sin
                      // conexión, sin clave.
                      await _analizarLocal();
                      // Si el usuario configuró su propia IA, se intenta como
                      // complemento opcional (nunca bloquea).
                      final config = ref.read(configIAProvider).value;
                      if (config != null && config.valida) {
                        await _analizarConIA();
                      }
                    },
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: const Text('Volver a analizar'),
                  ),
                if (ruta != null)
                  IconButton(
                    tooltip: 'Quitar foto',
                    onPressed: _quitarFoto,
                    icon: const Icon(Icons.delete_outline),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------- Rutas efectivas ----------------------------

  String? get _rutaEfectivaFoto =>
      _fotoQuitada ? null : (_fotoNueva ?? _fotoOriginal);
  String? get _thumbEfectiva =>
      _fotoQuitada ? null : (_thumbNueva ?? _thumbOriginal);

  /// ¿Hay cambios de foto pendientes de guardar?
  bool get _pendienteFoto =>
      _fotoNueva != null || _thumbNueva != null || _fotoQuitada;

  // ------------------------------ Foto ------------------------------------

  Future<void> _elegirFoto(bool desdeCamara) async {
    String? origen;
    try {
      if (desdeCamara) {
        final foto = await ImagePicker()
            .pickImage(source: ImageSource.camera, imageQuality: 90);
        origen = foto?.path;
      } else {
        final archivo = await FilePicker.pickFile(type: FileType.image);
        origen = archivo?.path;
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo elegir la imagen: $e')),
        );
      }
      return;
    }
    if (origen == null) return;

    setState(() => _guardando = true);
    try {
      final servicio = ref.read(imageServiceProvider);
      final nombreBase =
          _nombre.text.trim().isEmpty ? 'prenda' : _nombre.text.trim();
      final r = await servicio.preparar(origen, nombre: nombreBase);
      // Los archivos anteriores NO se borran: quedan como respaldo hasta
      // que el guardado confirme los nuevos.
      if (mounted) {
        setState(() {
          _fotoNueva = r.foto;
          _thumbNueva = r.miniatura;
          _fotoQuitada = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _guardando = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo procesar la imagen: $e')),
        );
      }
      return;
    }

    // Análisis: nunca bloquea ni muestra errores al usuario. Si el
    // clasificador local no reconoce la prenda, el usuario rellena a mano.
    // Si la IA externa falla (sin conexión, servidor caído), se ignora
    // silenciosamente: nunca se muestra el error de "no hay conexión con el
    // proveedor".
    await _detectarColoresDeFoto();
    await _analizarLocal();
    final config = ref.read(configIAProvider).value;
    if (config != null && config.valida) {
      await _analizarConIA(auto: true);
    }

    if (mounted) setState(() => _guardando = false);
  }

  /// Quita la foto como cambio pendiente: los archivos originales no se
  /// tocan hasta guardar.
  Future<void> _quitarFoto() async {
    // Si había una foto nueva pendiente, esos archivos ya no harán falta.
    final servicio = ref.read(imageServiceProvider);
    await servicio.borrar(_fotoNueva, _thumbNueva);
    setState(() {
      _fotoNueva = null;
      _thumbNueva = null;
      _fotoQuitada = _fotoOriginal != null;
      _sugerencia = null;
      _errorIA = null;
    });
  }

  /// Salida de la pantalla: si no se guardó, descartar los archivos nuevos
  /// pendientes para no dejar huérfanos. Los originales nunca se tocan.
  Future<void> _alSalir() async {
    if (_guardado || !_pendienteFoto) return;
    final servicio = ref.read(imageServiceProvider);
    await servicio.borrar(_fotoNueva, _thumbNueva);
  }

  // --------------------------- Colores locales ----------------------------

  /// Detección local de colores. No sobreescribe un color corregido a
  /// mano por el usuario, salvo que lo pida explícitamente desde el botón.
  Future<void> _detectarColoresDeFoto({bool forzar = false}) async {
    final ruta = _rutaEfectivaFoto;
    if (ruta == null) return;
    setState(() => _analizandoColores = true);
    final servicio = ref.read(imageServiceProvider);
    final analisis = await servicio.analizarColoresArchivo(ruta);
    if (!mounted) return;
    setState(() {
      _analizandoColores = false;
      if (analisis != null && (forzar || !_colorEditadoManual)) {
        _colorPrincipal = colorDeHex(analisis.$1);
        _secundarios
          ..clear()
          ..addAll(analisis.$2.map(colorDeHex).where(
                (c) => c != _colorPrincipal,
              ));
        if (!analisis.fondoSeparado) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text(
                'No pude separar la prenda del fondo: revisa el color '
                'detectado.'),
          ));
        }
      }
    });
  }

  // -------------------------------- IA ------------------------------------

  /// Análisis LOCAL con el modelo integrado (sin conexión, sin clave).
  ///
  /// Reconoce el tipo de prenda; los colores vienen del detector local y
  /// el nombre se compone con el color detectado. Nunca sobreescribe lo
  /// que el usuario haya editado a mano. Si el detector separó la prenda
  /// del fondo, el modelo clasifica SOLO el recorte de la prenda.
  Future<void> _analizarLocal() async {
    final ruta = _rutaEfectivaFoto;
    if (ruta == null) return;
    setState(() => _iaCargando = true);
    try {
      final clasificador = await ClasificadorLocal.cargar();
      if (clasificador == null) return;
      final bytes = await File(ruta).readAsBytes();

      // Clasificar el recorte de la prenda si hay recuadro disponible.
      Uint8List bytesParaClasificar = bytes;
      final servicio = ref.read(imageServiceProvider);
      final analisis = await servicio.analizarColoresArchivo(ruta);
      if (analisis != null && analisis.recto != null) {
        try {
          bytesParaClasificar =
              await servicio.recortarSegunRecto(bytes, analisis.recto!);
        } catch (_) {}
      }

      final sugerencia = await clasificador.analizar(bytesParaClasificar);
      if (!mounted) return;
      if (sugerencia == null) {
        // El clasificador local no reconoció la prenda: no molestamos al
        // usuario con mensajes. El formulario queda vacío para rellenar a
        // mano.
        return;
      }
      setState(() {
        _sugerencia = sugerencia;
        // Nombre compuesto: tipo + color detectado, solo si el usuario no
        // escribió uno y el nombre de la sugerencia parece legible (no un
        // nombre de archivo tipo hash, UUID o identificador interno).
        if (_nombre.text.trim().isEmpty) {
          final sugeridoNombre = sugerencia.nombre ?? '';
          if (!_esNombreHash(sugeridoNombre)) {
            final colorNombre = nombreDeColor(_colorPrincipal);
            _nombre.text = colorNombre == null
                ? sugeridoNombre
                : '$sugeridoNombre ${colorNombre.toLowerCase()}'.trim();
            if (_nombre.text.isNotEmpty) _camposIA.add('nombre');
          }
        }
        _aplicarSugerenciaLocal(sugerencia);
      });
    } catch (_) {
      // El análisis local nunca bloquea: si falla, se continúa a mano.
    } finally {
      if (mounted) setState(() => _iaCargando = false);
    }
  }

  /// El usuario elige una de las hipótesis alternativas del clasificador
  /// local: cambia categoría, subcategoría y nombre base en un toque.
  void _elegirAlternativa(HipotesisPrenda alternativa) {
    setState(() {
      _categoria = alternativa.categoria;
      if (alternativa.subcategoria.isNotEmpty) {
        _subcategoria.text = alternativa.subcategoria;
      }
      final colorNombre = nombreDeColor(_colorPrincipal);
      final base = alternativa.subcategoria.isNotEmpty
          ? alternativa.subcategoria
          : alternativa.categoria.etiqueta.toLowerCase();
      if (_nombre.text.trim().isEmpty || _camposIA.contains('nombre')) {
        if (!_esNombreHash(base)) {
          _nombre.text = colorNombre == null
              ? _mayusculaPrimera(base)
              : _mayusculaPrimera('$base ${colorNombre.toLowerCase()}');
        }
      }
      if (!_tempsEditadas) {
        _tempMin.text = _categoria.tempMinDefecto.toStringAsFixed(0);
        _tempMax.text = _categoria.tempMaxDefecto.toStringAsFixed(0);
      }
      _aplicarAtributosLocales();
    });
  }

  String _mayusculaPrimera(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';

  String _mayuscula(String s) => _mayusculaPrimera(s);

  /// Determina si un nombre sugerido por el clasificador parece un
  /// identificador interno (hash, UUID, nombre de archivo temporal) en
  /// lugar de un nombre legible para el usuario.
  ///
  /// Se considera hash si:
  /// - Empieza con "scaled" seguido de caracteres hexadecimales
  ///   (ej. "Scaled 8c70a52e 39e7 441a 8b79 8e").
  /// - Es un UUID (patrón 8-4-4-4-12 hex).
  /// - Está compuesto únicamente por caracteres hexadecimales y tiene
  ///   al menos 8 caracteres.
  ///
  /// No se consideran hash nombres legítimos que contengan letras A-F
  /// pero que no cumplan los patrones anteriores.
  static bool _esNombreHash(String nombre) {
    if (nombre.isEmpty) return false;
    final limpio = nombre.trim();

    // Patrón UUID: 8-4-4-4-12 hexadecimales (opcionalmente con guiones).
    final uuidRegex = RegExp(
      r'^[0-9a-f]{8}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{4}-?[0-9a-f]{12}$',
      caseSensitive: false,
    );
    if (uuidRegex.hasMatch(limpio)) return true;

    // Nombre tipo "Scaled <hex...>" (salida cruda de algunos modelos).
    final scaledRegex = RegExp(
      r'^scaled\s+[0-9a-f]+(\s+[0-9a-f]+)*$',
      caseSensitive: false,
    );
    if (scaledRegex.hasMatch(limpio)) return true;

    // Solo caracteres hexadecimales, al menos 8.
    final soloHex = limpio.replaceAll(RegExp(r'[^0-9a-fA-F]'), '');
    if (soloHex.length >= 8 && soloHex.length == limpio.length) {
      return true;
    }

    return false;
  }

  /// Aplica la sugerencia local: solo rellena campos vacíos y respeta las
  /// correcciones manuales.
  void _aplicarSugerenciaLocal(SugerenciaReconocimiento s) {
    if (s.categoria != null) {
      _categoria = s.categoria!;
      _camposIA.add('categoria');
    }
    if (s.subcategoria != null && _subcategoria.text.trim().isEmpty) {
      _subcategoria.text = s.subcategoria!;
      _camposIA.add('subcategoria');
    }
    if (!_tempsEditadas) {
      _tempMin.text = _categoria.tempMinDefecto.toStringAsFixed(0);
      _tempMax.text = _categoria.tempMaxDefecto.toStringAsFixed(0);
    }

    _aplicarAtributosLocales();
  }

  /// Motor local de atributos: completa los campos que quedan vacíos con
  /// el valor típico de esa prenda (material, cuello, corte, cierre,
  /// textura, estampado, estilo, formalidad y ocasiones). Todo queda
  /// marcado como sugerencia de reglas locales (no detección de visión) y
  /// es editable; nunca sobrescribe lo escrito.
  void _aplicarAtributosLocales() {
    final atributos = AtributosLocales.estimar(
      categoria: _categoria,
      subcategoria: _subcategoria.text.trim().toLowerCase(),
      tieneColoresSecundarios: _secundarios.isNotEmpty,
    );
    for (final entrada in atributos.entries) {
      switch (entrada.key) {
        case 'estilo':
          if (_camposReglaLocal.contains('estilo') || _estilo == Estilo.casual) {
            _estilo = entrada.value as Estilo;
            _camposReglaLocal.add('estilo');
          }
        case 'formalidad':
          if (!_camposReglaLocal.contains('formalidad')) {
            _formalidad = (entrada.value as int).toDouble();
            _camposReglaLocal.add('formalidad');
          }
        case 'usos':
          if (_usos.isEmpty) {
            _usos.addAll(entrada.value as List<String>);
            _camposReglaLocal.add('usos');
          }
        default:
          final campo = {
            'material': _material,
            'cuello': _cuello,
            'corte': _corte,
            'ajuste': _ajuste,
            'longitud': _longitud,
            'cierre': _cierre,
            'estampado': _estampado,
            'textura': _textura,
          }[entrada.key];
          if (campo != null && campo.text.trim().isEmpty) {
            campo.text = entrada.value as String;
            _camposReglaLocal.add(entrada.key);
          }
      }
    }
  }

  /// Analiza la prenda con la IA y aplica los resultados como sugerencias.
  ///
  /// Se lanza automáticamente al añadir o cambiar la foto y puede
  /// repetirse manualmente. La IA externa es solo un complemento: nunca
  /// muestra un banner rojo de error que interrumpa el formulario. En modo
  /// automático no avisa nada; en modo manual usa un snackbar discreto con
  /// opción de reintento.
  Future<void> _analizarConIA({bool auto = false}) async {
    final ruta = _rutaEfectivaFoto;
    if (ruta == null) return;
    final config = ref.read(configIAProvider).value;
    if (config == null || !config.valida) {
      if (!auto && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('La IA no está configurada. Actívala en Ajustes → '
              'Identificación con IA.'),
          duration: Duration(seconds: 4),
        ));
      }
      return;
    }

    setState(() {
      _iaCargando = true;
    });
    try {
      final sugerencia = await ref.read(reconocimientoProvider).analizar(
            rutaFoto: ruta,
            config: config,
            nombrePista: _nombre.text,
          );
      if (!mounted) return;
      setState(() {
        _iaCargando = false;
        _sugerencia = sugerencia;
        _aplicarSugerencia(sugerencia);
      });
    } on ErrorIA catch (e) {
      if (!mounted) return;
      setState(() {
        _iaCargando = false;
      });
      // La IA externa es solo un complemento: nunca mostramos un banner rojo
      // que interrumpa el formulario. Si es una petición manual, avisamos de
      // forma discreta con un snackbar que ofrece reintento.
      if (!auto && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${e.titulo}: ${e.mensaje}'),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => _analizarConIA(),
          ),
          duration: const Duration(seconds: 6),
        ));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _iaCargando = false;
      });
      if (!auto && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error inesperado: $e'),
          action: SnackBarAction(
            label: 'Reintentar',
            onPressed: () => _analizarConIA(),
          ),
          duration: const Duration(seconds: 6),
        ));
      }
    }
  }

  void _aplicarSugerencia(SugerenciaReconocimiento s) {
    if (s.nombre != null && _nombre.text.trim().isEmpty) {
      if (!_esNombreHash(s.nombre!)) {
        _nombre.text = s.nombre!;
        _camposIA.add('nombre');
      }
    }
    if (s.categoria != null) {
      _categoria = s.categoria!;
      _camposIA.add('categoria');
    }
    if (s.subcategoria != null) {
      _subcategoria.text = s.subcategoria!;
      _camposIA.add('subcategoria');
    }
    if (s.colorPrincipal?.hex != null && !_colorEditadoManual) {
      _colorPrincipal = colorDeHex(s.colorPrincipal!.hex!);
      _camposIA.add('colores');
    }
    if (s.coloresSecundarios.isNotEmpty && !_colorEditadoManual) {
      final nuevos = <Color>[];
      for (final c in s.coloresSecundarios) {
        if (c.hex == null) continue;
        final color = colorDeHex(c.hex!);
        if (color != _colorPrincipal && !nuevos.contains(color)) {
          nuevos.add(color);
        }
      }
      if (nuevos.isNotEmpty) {
        _secundarios
          ..clear()
          ..addAll(nuevos.take(4));
        _camposIA.add('colores');
      }
    }
    if (s.manga != null) {
      _manga.text = s.manga!;
      _camposIA.add('manga');
    }
    if (s.cuello != null) {
      _cuello.text = s.cuello!;
      _camposIA.add('cuello');
    }
    if (s.corte != null) {
      _corte.text = s.corte!;
      _camposIA.add('corte');
    }
    if (s.ajuste != null) {
      _ajuste.text = s.ajuste!;
      _camposIA.add('ajuste');
    }
    if (s.longitud != null) {
      _longitud.text = s.longitud!;
      _camposIA.add('longitud');
    }
    if (s.cierre != null) {
      _cierre.text = s.cierre!;
      _camposIA.add('cierre');
    }
    if (s.estampado != null) {
      _estampado.text = s.estampado!;
      _camposIA.add('estampado');
    }
    if (s.textura != null) {
      _textura.text = s.textura!;
      _camposIA.add('textura');
    }
    if (s.detalles != null) {
      _detalles.text = s.detalles!;
      _camposIA.add('detalles');
    }
    if (s.material != null) {
      _material.text = s.material!;
      _camposIA.add('material');
    }
    if (s.estilo != null) {
      _estilo = s.estilo!;
      _camposIA.add('estilo');
    }
    if (s.formalidad != null) {
      _formalidad = s.formalidad!.toDouble();
      _camposIA.add('formalidad');
    }
    if (s.estaciones.isNotEmpty) {
      _estaciones = s.estaciones;
      _camposIA.add('estaciones');
    }
    if (s.usos.isNotEmpty) {
      _usos
        ..clear()
        ..addAll(s.usos.take(5));
      _camposIA.add('usos');
    }
    // Temperaturas solo si el usuario no las editó ya.
    if (!_tempsEditadas) {
      var aplicadas = false;
      if (s.tempMin != null) {
        _tempMin.text = s.tempMin!.toStringAsFixed(0);
        aplicadas = true;
      } else if (s.categoria != null) {
        _tempMin.text =
            s.categoria!.tempMinDefecto.toStringAsFixed(0);
        aplicadas = true;
      }
      if (s.tempMax != null) {
        _tempMax.text = s.tempMax!.toStringAsFixed(0);
        aplicadas = true;
      } else if (s.categoria != null) {
        _tempMax.text =
            s.categoria!.tempMaxDefecto.toStringAsFixed(0);
        aplicadas = true;
      }
      if (aplicadas) {
        _camposIA.addAll({'temp_min', 'temp_max'});
      }
    }
  }

  // --------------------------- Colores / usos -----------------------------

  Future<void> _elegirColorPrincipal() async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => DialogoPaleta(
        colorInicial: _colorPrincipal,
        titulo: 'Color principal',
      ),
    );
    if (elegido != null && mounted) {
      setState(() {
        _colorPrincipal = elegido;
        _colorEditadoManual = true;
      });
    }
  }

  Future<void> _anadirColorSecundario() async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => DialogoPaleta(
        colorInicial: _colorPrincipal,
        titulo: 'Color secundario',
      ),
    );
    if (elegido != null && mounted) {
      setState(() {
        _secundarios.add(elegido);
        _colorEditadoManual = true;
      });
    }
  }

  Future<void> _editarSecundario(Color actual) async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => DialogoPaleta(
        colorInicial: actual,
        titulo: 'Ajustar color secundario',
      ),
    );
    if (elegido != null && mounted) {
      setState(() {
        final i = _secundarios.indexOf(actual);
        if (i >= 0) {
          _secundarios[i] = elegido;
        } else {
          _secundarios.add(elegido);
        }
        _colorEditadoManual = true;
      });
    }
  }

  void _anadirUso(String texto) {
    final t = texto.trim();
    if (t.isEmpty || _usos.contains(t)) return;
    setState(() {
      _usos.add(t);
      _uso.clear();
    });
  }

  void _cambiarCategoria(Categoria? c) {
    if (c == null) return;
    setState(() => _categoria = c);
    if (!_tempsEditadas && !_camposIA.contains('temp_min')) {
      setState(() {
        _tempMin.text = c.tempMinDefecto.toStringAsFixed(0);
        _tempMax.text = c.tempMaxDefecto.toStringAsFixed(0);
      });
    }
  }

  // ------------------------------ Guardado --------------------------------

  Future<void> _guardar() async {
    if (!_claveForm.currentState!.validate()) return;
    setState(() => _guardando = true);

    final repo = ref.read(itemRepoProvider);
    final tempMin = double.tryParse(_tempMin.text.trim().replaceAll(',', '.'));
    final tempMax = double.tryParse(_tempMax.text.trim().replaceAll(',', '.'));

    try {
      if (_existente != null) {
        final p = _existente!;
        await repo.actualizar(p.copyWith(
          nombre: _nombre.text.trim(),
          categoria: _categoria,
          subcategoria: _subcategoria.text.trim(),
          colorPrincipal: hexDeColor(_colorPrincipal),
          coloresSecundarios:
              _secundarios.map(hexDeColor).join(','),
          estaciones: _estaciones.isEmpty
              ? Estacion.values.toSet()
              : _estaciones,
          tempMin: Value(tempMin),
          tempMax: Value(tempMax),
          estilo: _estilo,
          formalidad: _formalidad.round(),
          material: Value(
              _material.text.trim().isEmpty ? null : _material.text.trim()),
          disponibilidad: _disponibilidad,
          favorita: _favorita,
          enDescarte: _enDescarte,
          fotoPath: Value(_rutaEfectivaFoto),
          thumbPath: Value(_thumbEfectiva),
          manga: Value(_vacioANull(_manga.text)),
          cuello: Value(_vacioANull(_cuello.text)),
          corte: Value(_vacioANull(_corte.text)),
          ajuste: Value(_vacioANull(_ajuste.text)),
          longitud: Value(_vacioANull(_longitud.text)),
          cierre: Value(_vacioANull(_cierre.text)),
          estampado: Value(_vacioANull(_estampado.text)),
          textura: Value(_vacioANull(_textura.text)),
          detalles: Value(_vacioANull(_detalles.text)),
          usos: Value(_usos.isEmpty ? null : _usos.join(',')),
          confianzaIA: Value(_sugerencia?.confianza),
        ));
      } else {
        await repo.insertar(ItemsCompanion.insert(
          nombre: _nombre.text.trim(),
          categoria: _categoria,
          colorPrincipal: hexDeColor(_colorPrincipal),
          subcategoria: Value(_subcategoria.text.trim()),
          coloresSecundarios:
              Value(_secundarios.map(hexDeColor).join(',')),
          estaciones: Value(_estaciones.isEmpty
              ? Estacion.values.toSet()
              : _estaciones),
          tempMin: Value(tempMin),
          tempMax: Value(tempMax),
          estilo: Value(_estilo),
          formalidad: Value(_formalidad.round()),
          material: Value(
              _material.text.trim().isEmpty ? null : _material.text.trim()),
          disponibilidad: Value(_disponibilidad),
          favorita: Value(_favorita),
          enDescarte: Value(_enDescarte),
          fotoPath: Value(_rutaEfectivaFoto),
          thumbPath: Value(_thumbEfectiva),
          manga: Value(_vacioANull(_manga.text)),
          cuello: Value(_vacioANull(_cuello.text)),
          corte: Value(_vacioANull(_corte.text)),
          ajuste: Value(_vacioANull(_ajuste.text)),
          longitud: Value(_vacioANull(_longitud.text)),
          cierre: Value(_vacioANull(_cierre.text)),
          estampado: Value(_vacioANull(_estampado.text)),
          textura: Value(_vacioANull(_textura.text)),
          detalles: Value(_vacioANull(_detalles.text)),
          usos: Value(_usos.isEmpty ? null : _usos.join(',')),
          confianzaIA: Value(_sugerencia?.confianza),
        ));
      }

      // Guardado confirmado: ahora sí se pueden eliminar los archivos que
      // la ficha ya no usa (los sustituidos o los de la foto quitada).
      _guardado = true;
      if (_pendienteFoto || _fotoOriginal != null) {
        final sustituidos = _fotoNueva != null || _fotoQuitada;
        if (sustituidos) {
          await ref
              .read(imageServiceProvider)
              .borrar(_fotoOriginal, _thumbOriginal);
        }
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  Future<void> _eliminar() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar prenda?'),
        content: Text(
            'Se eliminará «${_existente?.nombre}» de tu armario y su '
            'fotografía. Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmado != true || _existente == null) return;

    try {
      // Primero la base de datos (transaccional, con sus referencias);
      // los archivos solo se borran si la base de datos confirmó.
      final rutas = await ref
          .read(itemRepoProvider)
          .eliminarConReferencias(_existente!.id);
      if (rutas != null) {
        await ref.read(imageServiceProvider).borrar(rutas.foto, rutas.miniatura);
      }
      _guardado = true;
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo eliminar: $e')),
        );
      }
    }
  }

  // ------------------------------ Utiles ----------------------------------

  String? _vacioANull(String t) => t.trim().isEmpty ? null : t.trim();

  List<String> _listaDeCsv(String? csv) =>
      (csv ?? '').split(',').where((s) => s.trim().isNotEmpty).toList();

  String _fechaCorta(DateTime f) => '${f.day}/${f.month}/${f.year}';
}
