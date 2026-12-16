import 'dart:convert';
import 'dart:io';
import 'package:drift/drift.dart' show Value;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../data/services/analisis_prenda_service.dart';
import '../../data/services/atributos_locales.dart';
import '../../data/services/clasificador_local.dart';
import '../../data/services/image_service.dart';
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

  // ---- Metadatos de sastrería y capas (editables) ------------------------
  String? _estructura; // estructurada | semiestructurada | fluida | null
  int? _aislamiento; // 0..4
  int? _nivelCapa; // 1..4
  String? _rolEstructural;
  String? _solapa;
  String? _modoUso;
  bool _estacionesEditadas = false;

  /// Origen (detectado/estimado/regla/usuario) y confianza por atributo.
  final Map<String, String> _origenes = {};
  final Map<String, double> _confianzas = {};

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

  /// Nombre escrito por el usuario: el análisis jamás lo sobreescribe.
  bool _nombreEditadoManual = false;

  /// Última paleta detectada, para mostrarla con presencia y confianza.
  List<MuestraColor> _paletaMuestras = const [];

  /// Último resultado del pipeline, para poder regenerar el nombre sin
  /// volver a ejecutar el modelo.
  ResultadoAnalisisPrenda? _ultimoPipeline;

  // ---- IA ---------------------------------------------------------------
  bool _iaCargando = false;
  SugerenciaReconocimiento? _sugerencia;
  /// Resultado tipado del último análisis local (éxito, baja confianza o
  /// error explicable). Nunca se oculta un fallo.
  ResultadoAnalisisLocal? _resultadoAnalisis;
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
    _nombre.addListener(_marcarNombreManual);
    _cargar();
  }

  /// Cualquier edición del campo nombre marca que es del usuario; el
  /// análisis posterior no debe pisarla.
  void _marcarNombreManual() {
    if (_nombre.text.trim().isNotEmpty) _nombreEditadoManual = true;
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
      _estructura = prenda.estructura;
      _aislamiento = prenda.aislamiento;
      _nivelCapa = prenda.nivelCapa;
      _rolEstructural = prenda.rolEstructural;
      _solapa = prenda.solapa;
      _modoUso = prenda.modoUso;
      _estacionesEditadas = true;
      _origenes.clear();
      _confianzas.clear();
      _camposIA.clear();
      _camposReglaLocal.clear();
      _leerMapaOrigenes(prenda.origenAtributos, prenda.confianzaAtributos);
      // Los datos ya guardados se tratan como escritos por el usuario si no
      // consta otro origen: un nuevo análisis no debe pisarlos sin permiso.
      void legado(String campo, bool tieneValor) {
        if (tieneValor && !_origenes.containsKey(campo)) {
          _registrarUsuario(campo);
        }
      }

      legado('nombre', prenda.nombre.trim().isNotEmpty);
      legado('categoria', true);
      legado('subcategoria', prenda.subcategoria.trim().isNotEmpty);
      legado('colorPrincipal', true);
      legado('coloresSecundarios', prenda.coloresSecundarios.isNotEmpty);
      legado('material', (prenda.material ?? '').trim().isNotEmpty);
      legado('manga', (prenda.manga ?? '').trim().isNotEmpty);
      legado('cuello', (prenda.cuello ?? '').trim().isNotEmpty);
      legado('corte', (prenda.corte ?? '').trim().isNotEmpty);
      legado('ajuste', (prenda.ajuste ?? '').trim().isNotEmpty);
      legado('longitud', (prenda.longitud ?? '').trim().isNotEmpty);
      legado('cierre', (prenda.cierre ?? '').trim().isNotEmpty);
      legado('estampado', (prenda.estampado ?? '').trim().isNotEmpty);
      legado('textura', (prenda.textura ?? '').trim().isNotEmpty);
      legado('usos', prenda.usos != null && prenda.usos!.trim().isNotEmpty);
      legado('estilo', true);
      legado('formalidad', true);
      legado('estaciones', true);
      legado('tempMin', prenda.tempMin != null);
      legado('tempMax', prenda.tempMax != null);
      legado('estructura', _estructura != null);
      legado('aislamiento', _aislamiento != null);
      legado('nivelCapa', _nivelCapa != null);
      legado('rolEstructural', _rolEstructural != null);
      legado('solapa', _solapa != null);
      legado('modoUso', _modoUso != null);
      _tempsEditadas = prenda.tempMin != null || prenda.tempMax != null;
      _colorEditadoManual = true;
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

  /// Reconstruye los mapas de origen/confianza guardados en la ficha.
  void _leerMapaOrigenes(String? origenJson, String? confianzaJson) {
    try {
      if (origenJson != null && origenJson.trim().isNotEmpty) {
        final mapa = jsonDecode(origenJson);
        if (mapa is Map) {
          for (final e in mapa.entries) {
            final clave = e.key.toString();
            final valor = e.value.toString();
            _origenes[clave] = valor;
            if (valor == OrigenAtributo.regla.name) {
              _camposReglaLocal.add(clave);
            } else if (valor == OrigenAtributo.detectado.name ||
                valor == OrigenAtributo.estimado.name) {
              _camposIA.add(clave);
            }
          }
        }
      }
    } catch (_) {}
    try {
      if (confianzaJson != null && confianzaJson.trim().isNotEmpty) {
        final mapa = jsonDecode(confianzaJson);
        if (mapa is Map) {
          for (final e in mapa.entries) {
            if (e.value is num) {
              _confianzas[e.key.toString()] =
                  (e.value as num).toDouble().clamp(0.0, 1.0);
            }
          }
        }
      }
    } catch (_) {}
  }

  /// Registra el origen de un atributo sin abrir un setState (se llama
  /// dentro de setState o de callbacks de edición).
  void _registrarOrigen(
    String campo,
    OrigenAtributo origen, {
    double? confianza,
  }) {
    _origenes[campo] = origen.name;
    if (confianza != null) {
      _confianzas[campo] = confianza.clamp(0.0, 1.0);
    }
    if (origen == OrigenAtributo.regla) {
      _camposReglaLocal.add(campo);
      _camposIA.remove(campo);
    } else if (origen == OrigenAtributo.detectado ||
        origen == OrigenAtributo.estimado) {
      _camposIA.add(campo);
      _camposReglaLocal.remove(campo);
    } else {
      _camposIA.remove(campo);
      _camposReglaLocal.remove(campo);
    }
  }

  /// Una edición del usuario invalida cualquier sugerencia previa: a partir
  /// de aquí la IA o las reglas no pueden pisar ese campo.
  void _registrarUsuario(String campo) {
    _registrarOrigen(campo, OrigenAtributo.usuario, confianza: 1.0);
  }

  void _marcarUsuario(String campo) {
    if (_origenes[campo] == OrigenAtributo.usuario.name) return;
    if (!mounted) return;
    setState(() => _registrarUsuario(campo));
  }

  String? _origenDe(String campo) =>
      _origenes[campo] ??
      (_camposIA.contains(campo)
          ? OrigenAtributo.detectado.name
          : (_camposReglaLocal.contains(campo)
              ? OrigenAtributo.regla.name
              : null));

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
          title: Text(enEdicion ? _existente!.nombre : 'Nueva prenda'),
          actions: [
            if (enEdicion)
              IconButton(
                tooltip:
                    _favorita ? 'Quitar de favoritas' : 'Marcar como favorita',
                onPressed: () => setState(() => _favorita = !_favorita),
                icon: Icon(
                  _favorita ? Icons.favorite : Icons.favorite_border,
                  color: _favorita ? AppTheme.melocoton : null,
                ),
              ),
          ],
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
                    if (enEdicion) ...[
                      _resumenDetalles(context),
                      const SizedBox(height: 16),
                    ],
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
                      if (_ultimoPipeline?.nombreSugerido != null) ...[
                        const SizedBox(height: 6),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _regenerarNombre,
                            icon: const Icon(Icons.refresh, size: 18),
                            label: const Text('Regenerar nombre'),
                          ),
                        ),
                      ],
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
                        onChanged: (_) => _marcarUsuario('subcategoria'),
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
                                            ),                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      if (_paletaMuestras.isNotEmpty) ...[
                        Text('Paleta detectada',
                            style: Theme.of(context).textTheme.labelMedium),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            for (final m in _paletaMuestras)
                              Tooltip(
                                message:
                                    '${m.nombre} · ${(m.porcentaje * 100).round()}% · '
                                    'confianza ${(m.confianza * 100).round()}%',
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CirculoColor(color: m.color, tamano: 34),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${(m.porcentaje * 100).round()}%',
                                      style: Theme.of(context)
                                          .textTheme
                                          .labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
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
                                onDeleted: () => setState(() {
                                  _secundarios.remove(c);
                                  _registrarUsuario('coloresSecundarios');
                                }),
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
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String?>(
                        initialValue: _estructura,
                        decoration: InputDecoration(
                          labelText: 'Estructura aparente',
                          suffixIcon: _marcadorIA('estructura'),
                        ),
                        items: const [
                          DropdownMenuItem<String?>(
                              value: null, child: Text('Sin definir')),
                          DropdownMenuItem<String?>(
                              value: 'estructurada',
                              child: Text('Estructurada')),
                          DropdownMenuItem<String?>(
                              value: 'semiestructurada',
                              child: Text('Semiestructurada')),
                          DropdownMenuItem<String?>(
                              value: 'fluida', child: Text('Fluida')),
                        ],
                        onChanged: (v) => setState(() {
                          _estructura = v;
                          _registrarUsuario('estructura');
                        }),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        'Grosor o aislamiento: '
                        '${_aislamiento == null ? 'sin definir' : '${_aislamiento! + 1} de 5'}'
                        '${_marcadorTexto('aislamiento')}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Slider(
                        value: (_aislamiento ?? 1).toDouble(),
                        min: 0,
                        max: 4,
                        divisions: 4,
                        label: switch (_aislamiento) {
                          0 => 'Muy ligero',
                          1 => 'Ligero',
                          2 => 'Medio',
                          3 => 'Grueso',
                          _ => 'Mucho abrigo',
                        },
                        onChanged: (v) => setState(() {
                          _aislamiento = v.round();
                          _registrarUsuario('aislamiento');
                        }),
                      ),
                      Text(
                        'Nivel de capa: '
                        '${_nivelCapa == null ? 'sin definir' : _nivelCapa == 1 ? '1 · base' : _nivelCapa == 2 ? '2 · intermedia' : _nivelCapa == 3 ? '3 · exterior ligera' : '4 · abrigo'}'
                        '${_marcadorTexto('nivelCapa')}',
                        style: Theme.of(context).textTheme.labelMedium,
                      ),
                      Wrap(
                        spacing: 6,
                        children: [
                          ChoiceChip(
                            label: const Text('Auto'),
                            selected: _nivelCapa == null,
                            onSelected: (_) => setState(() {
                              _nivelCapa = null;
                              _registrarUsuario('nivelCapa');
                            }),
                          ),
                          for (var n = 1; n <= 4; n++)
                            ChoiceChip(
                              label: Text('N$n'),
                              selected: _nivelCapa == n,
                              onSelected: (_) => setState(() {
                                _nivelCapa = n;
                                _registrarUsuario('nivelCapa');
                              }),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<String?>(
                        initialValue: _rolEstructural,
                        decoration: InputDecoration(
                          labelText: 'Rol estructural',
                          suffixIcon: _marcadorIA('rolEstructural'),
                        ),
                        items: const [
                          DropdownMenuItem<String?>(
                              value: null, child: Text('Sin definir')),
                          DropdownMenuItem(
                              value: 'camiseta', child: Text('Camiseta')),
                          DropdownMenuItem(
                              value: 'camisa', child: Text('Camisa')),
                          DropdownMenuItem(value: 'polo', child: Text('Polo')),
                          DropdownMenuItem(
                              value: 'jersey', child: Text('Jersey')),
                          DropdownMenuItem(
                              value: 'cardigan', child: Text('Cárdigan')),
                          DropdownMenuItem(
                              value: 'sudadera', child: Text('Sudadera')),
                          DropdownMenuItem(
                              value: 'chaqueta', child: Text('Chaqueta')),
                          DropdownMenuItem(
                              value: 'cazadora', child: Text('Cazadora')),
                          DropdownMenuItem(
                              value: 'blazer', child: Text('Blazer')),
                          DropdownMenuItem(
                              value: 'abrigo', child: Text('Abrigo')),
                          DropdownMenuItem(
                              value: 'pantalon', child: Text('Pantalón')),
                          DropdownMenuItem(
                              value: 'bermuda', child: Text('Bermuda')),
                          DropdownMenuItem(
                              value: 'deportiva',
                              child: Text('Ropa deportiva')),
                          DropdownMenuItem(
                              value: 'calzado', child: Text('Calzado')),
                          DropdownMenuItem(
                              value: 'reloj', child: Text('Reloj')),
                          DropdownMenuItem(
                              value: 'cinturon', child: Text('Cinturón')),
                          DropdownMenuItem(
                              value: 'sombrero', child: Text('Sombrero')),
                          DropdownMenuItem(
                              value: 'gorra', child: Text('Gorra')),
                          DropdownMenuItem(
                              value: 'bufanda', child: Text('Bufanda')),
                          DropdownMenuItem(
                              value: 'guantes', child: Text('Guantes')),
                          DropdownMenuItem(
                              value: 'gafas', child: Text('Gafas')),
                          DropdownMenuItem(
                              value: 'complemento',
                              child: Text('Complemento')),
                        ],
                        onChanged: (v) => setState(() {
                          _rolEstructural = v;
                          _registrarUsuario('rolEstructural');
                        }),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String?>(
                              initialValue: _solapa,
                              decoration: InputDecoration(
                                labelText: 'Solapa',
                                suffixIcon: _marcadorIA('solapa'),
                              ),
                              items: const [
                                DropdownMenuItem<String?>(
                                    value: null, child: Text('Sin definir')),
                                DropdownMenuItem(
                                    value: 'si', child: Text('Con solapa')),
                                DropdownMenuItem(
                                    value: 'no', child: Text('Sin solapa')),
                              ],
                              onChanged: (v) => setState(() {
                                _solapa = v;
                                _registrarUsuario('solapa');
                              }),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String?>(
                              initialValue: _modoUso,
                              decoration: InputDecoration(
                                labelText: 'Modo de uso',
                                suffixIcon: _marcadorIA('modoUso'),
                              ),
                              items: const [
                                DropdownMenuItem<String?>(
                                    value: null, child: Text('Sin definir')),
                                DropdownMenuItem(
                                    value: 'abierta',
                                    child: Text('Abierta')),
                                DropdownMenuItem(
                                    value: 'cerrada',
                                    child: Text('Cerrada')),
                                DropdownMenuItem(
                                    value: 'ambas', child: Text('Ambas')),
                              ],
                              onChanged: (v) => setState(() {
                                _modoUso = v;
                                _registrarUsuario('modoUso');
                              }),
                            ),
                          ),
                        ],
                      ),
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
                        onChanged: (e) => setState(() {
                          _estilo = e!;
                          _registrarUsuario('estilo');
                        }),
                      ),
                      const SizedBox(height: 14),
                      Text(
                          'Formalidad: ${_formalidad.round()} de 5'
                          '${_marcadorTexto('formalidad')}',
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
                        onChanged: (v) => setState(() {
                          _formalidad = v;
                          _registrarUsuario('formalidad');
                        }),
                      ),
                      const SizedBox(height: 8),
                      Text(
                          'Estaciones recomendadas${_marcadorTexto('estaciones')}',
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
                                _estacionesEditadas = true;
                                _registrarUsuario('estaciones');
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
                              decoration: InputDecoration(
                                labelText: 'Mínima',
                                suffixText: '°C',
                                suffixIcon: _marcadorIA('tempMin'),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) {
                                _tempsEditadas = true;
                                _marcarUsuario('tempMin');
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextFormField(
                              controller: _tempMax,
                              decoration: InputDecoration(
                                labelText: 'Máxima',
                                suffixText: '°C',
                                suffixIcon: _marcadorIA('tempMax'),
                              ),
                              keyboardType: TextInputType.number,
                              onChanged: (_) {
                                _tempsEditadas = true;
                                _marcarUsuario('tempMax');
                              },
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
        'Colores' => _camposIA.intersection(
            {'colorPrincipal', 'coloresSecundarios', 'colores'}).isNotEmpty,
        'Características' => _camposIA.intersection({
            'manga', 'cuello', 'corte', 'ajuste', 'longitud', 'cierre',
            'estampado', 'textura', 'material', 'estructura', 'aislamiento',
            'nivelCapa',
          }).isNotEmpty,
        'Clasificación' => _camposIA.intersection({
            'estilo', 'formalidad', 'estaciones', 'usos',
          }).isNotEmpty,
        'Temperatura de uso (°C)' =>
          _camposIA.intersection({'tempMin', 'tempMax', 'temp_min',
              'temp_max'}).isNotEmpty,
        _ => false,
      };

  OrigenAtributo? _origenAtributoDe(String campo) =>
      OrigenAtributo.desdeClave(_origenDe(campo));

  /// Texto breve de procedencia y confianza para cabeceras de sección.
  String _marcadorTexto(String campo) {
    final origen = _origenAtributoDe(campo);
    if (origen == null || origen == OrigenAtributo.usuario) return '';
    final conf = _confianzas[campo];
    final pct = conf == null ? '' : ' · ${(conf * 100).round()}%';
    return '  · ${origen.etiqueta}$pct';
  }

  Widget _marcadorIA(String campo) {
    final origen = _origenAtributoDe(campo);
    if (origen == null || origen == OrigenAtributo.usuario) {
      return const SizedBox.shrink();
    }
    final conf = _confianzas[campo];
    final pct = conf == null ? '' : ' · ${(conf * 100).round()}% de confianza';
    return Tooltip(
      message: '${origen.etiqueta}$pct (editable)',
      child: Icon(
        switch (origen) {
          OrigenAtributo.detectado => Icons.auto_awesome,
          OrigenAtributo.estimado => Icons.help_outline,
          OrigenAtributo.regla => Icons.auto_fix_high,
          OrigenAtributo.usuario => Icons.edit,
        },
        size: 16,
      ),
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
      onChanged: ia == null ? null : (_) => _marcarUsuario(ia),
    );
  }

  /// Resumen de la ficha: temporada, estilo, formalidad y colores reales.
  /// No inventa campos: solo muestra lo que ya tiene la prenda.
  Widget _resumenDetalles(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final temporadas = _estaciones.length == Estacion.values.length
        ? 'Todas'
        : Estacion.values
            .where(_estaciones.contains)
            .map((e) => e.etiqueta)
            .join(' · ');

    return _tarjeta('Detalles', Icons.info_outline, [
      _filaResumen(
        context,
        icono: Icons.wb_sunny_outlined,
        etiqueta: 'Temporada',
        valor: temporadas.isEmpty ? 'Sin definir' : temporadas,
      ),
      const SizedBox(height: 8),
      _filaResumen(
        context,
        icono: Icons.style_outlined,
        etiqueta: 'Estilo',
        valor: '${_estilo.etiqueta} · formalidad ${_formalidad.round()}/5',
      ),
      if (_material.text.trim().isNotEmpty) ...[
        const SizedBox(height: 8),
        _filaResumen(
          context,
          icono: Icons.texture,
          etiqueta: 'Material',
          valor: _material.text.trim(),
        ),
      ],
      const SizedBox(height: 14),
      Text('Colores', style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: 8),
      Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          for (final c in [_colorPrincipal, ..._secundarios])
            Tooltip(
              message: hexDeColor(c),
              child: CirculoColor(color: c, tamano: 26),
            ),
        ],
      ),
      if (_detalles.text.trim().isNotEmpty) ...[
        const SizedBox(height: 14),
        Text('Notas', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 4),
        Text(
          _detalles.text.trim(),
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: esquema.onSurfaceVariant),
        ),
      ],
    ]);
  }

  Widget _filaResumen(
    BuildContext context, {
    required IconData icono,
    required String etiqueta,
    required String valor,
  }) {
    final esquema = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 17, color: esquema.onSurfaceVariant),
        const SizedBox(width: 8),
        SizedBox(
          width: 92,
          child: Text(
            etiqueta,
            style: TextStyle(
              fontSize: 12.5,
              color: esquema.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _chipFicha(String texto, IconData icono, {Color? colorPunto}) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final esquema = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: oscuro ? AppTheme.chipInactivo : const Color(0xFFF1EDE6),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: oscuro ? AppTheme.borde : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (colorPunto != null)
            Container(
              width: 11,
              height: 11,
              decoration: BoxDecoration(
                color: colorPunto,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 1,
                ),
              ),
            )
          else
            Icon(icono, size: 13, color: esquema.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(
            texto,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: esquema.onSurface,
            ),
          ),
        ],
      ),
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
                  height: 286,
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
                              ? 'Analizando en el dispositivo…'
                              : 'Detectando colores…',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          // Chips editoriales de la ficha (categoría, color, material).
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _chipFicha(_categoria.etiqueta, Icons.checkroom),
                if (nombreDeColor(_colorPrincipal) != null)
                  _chipFicha(
                    nombreDeColor(_colorPrincipal)!,
                    Icons.circle,
                    colorPunto: _colorPrincipal,
                  ),
                if (_material.text.trim().isNotEmpty)
                  _chipFicha(_material.text.trim(), Icons.texture),
                _chipFicha(_estilo.etiqueta, Icons.style_outlined),
              ],
            ),
          ),
          // Resultado del análisis local: éxito, confianza baja o error.
          ..._bannerAnalisis(context),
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
                      // Solo clasificador local (ONNX): sin conexión,
                      // sin clave, sin proveedor externo.
                      await _analizarPrenda();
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

    // Análisis local real, con el pipeline único (segmentación + paleta +
    // recorte + CLIP + nombre). Si el modelo no puede cargarse o la
    // inferencia falla, el aviso tipado de `_bannerAnalisis` lo explica y
    // permite reintentar; nunca se simula un resultado.
    await _analizarPrenda();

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
    });
  }

  /// Salida de la pantalla: si no se guardó, descartar los archivos nuevos
  /// pendientes para no dejar huérfanos. Los originales nunca se tocan.
  Future<void> _alSalir() async {
    if (_guardado || !_pendienteFoto) return;
    final servicio = ref.read(imageServiceProvider);
    await servicio.borrar(_fotoNueva, _thumbNueva);
  }

  // ------------------------------ Análisis --------------------------------

  /// Detección local de colores (solo paleta, sin re-clasificar el tipo).
  /// No sobreescribe un color corregido a mano, salvo que se pida con
  /// [forzar].
  Future<void> _detectarColoresDeFoto({bool forzar = false}) async {
    final ruta = _rutaEfectivaFoto;
    if (ruta == null) return;
    setState(() => _analizandoColores = true);
    try {
      final servicio = ref.read(imageServiceProvider);
      final bytes = await servicio.leerBytes(ruta);
      final analisis = await servicio.analizarColoresEnAislado(bytes);
      if (!mounted) return;
      setState(() {
        _analizandoColores = false;
        if (forzar || !_colorEditadoManual) {
          _colorPrincipal = colorDeHex(analisis.$1);
          _secundarios
            ..clear()
            ..addAll(analisis.$2.map(colorDeHex).take(3));
          _paletaMuestras = analisis.paleta;
          final confPrincipal = analisis.paleta.isEmpty
              ? 0.4
              : analisis.paleta.first.confianza;
          _registrarOrigen(
            'colorPrincipal',
            analisis.fondoSeparado &&
                    confPrincipal >= 0.5 &&
                    analisis.paleta.first.porcentaje >= 0.25
                ? OrigenAtributo.detectado
                : OrigenAtributo.estimado,
            confianza: confPrincipal,
          );
          if (_secundarios.isNotEmpty) {
            _registrarOrigen(
              'coloresSecundarios',
              analisis.fondoSeparado
                  ? OrigenAtributo.detectado
                  : OrigenAtributo.estimado,
              confianza: analisis.paleta.length > 1
                  ? analisis.paleta[1].confianza
                  : 0.4,
            );
          }
          if (!analisis.fondoSeparado) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'No pude separar la prenda del fondo: revisa el color '
                  'detectado.'),
            ));
          }
        }
      });
    } catch (_) {
      if (mounted) setState(() => _analizandoColores = false);
    }
  }

  /// Pipeline único de análisis de la fotografía actual.
  ///
  /// Lee la imagen una sola vez y, en aislados: separa la prenda del fondo,
  /// calcula la paleta con presencia y confianza, recorta la prenda,
  /// clasifica el recorte con el modelo local, infiere atributos por reglas
  /// y compone un nombre solo con lo fiable. Nunca sobreescribe lo que el
  /// usuario haya editado a mano.
  Future<void> _analizarPrenda() async {
    final ruta = _rutaEfectivaFoto;
    if (ruta == null) return;
    setState(() {
      _iaCargando = true;
      _resultadoAnalisis = null;
      _sugerencia = null;
      _analizandoColores = true;
    });
    // Deja que Flutter pinte el estado de carga antes de la inferencia.
    await Future<void>.delayed(const Duration(milliseconds: 16));
    try {
      final servicio = ref.read(imageServiceProvider);
      final bytes = await servicio.leerBytes(ruta);
      final pipeline = await AnalisisPrendaService(servicio).analizar(bytes);
      if (!mounted) return;
      setState(() {
        _ultimoPipeline = pipeline;
        _resultadoAnalisis = pipeline.reconocimiento;
        _paletaMuestras = pipeline.colores.paleta;
        if (!_colorEditadoManual) {
          _colorPrincipal = colorDeHex(pipeline.colores.$1);
          _secundarios
            ..clear()
            ..addAll(pipeline.colores.$2.map(colorDeHex).take(3));
          final origenColor =
              pipeline.origenesAtributos['colorPrincipal'] ??
                  (pipeline.colores.fondoSeparado
                      ? OrigenAtributo.detectado
                      : OrigenAtributo.estimado);
          _registrarOrigen(
            'colorPrincipal',
            origenColor,
            confianza: pipeline.confianzasAtributos['colorPrincipal'],
          );
          if (_secundarios.isNotEmpty) {
            _registrarOrigen(
              'coloresSecundarios',
              pipeline.origenesAtributos['coloresSecundarios'] ??
                  origenColor,
              confianza:
                  pipeline.confianzasAtributos['coloresSecundarios'],
            );
          }
          if (!pipeline.colores.fondoSeparado) {
            _analizandoColores = false;
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text(
                  'No pude separar la prenda del fondo: revisa el color '
                  'detectado.'),
            ));
          }
        }
        final resultado = pipeline.reconocimiento;
        if (resultado is AnalisisLocalOk) {
          final sugerencia = SugerenciaReconocimiento()
            ..esLocal = true
            ..categoria = resultado.categoria
            ..subcategoria = resultado.subcategoria
            ..nombre = resultado.nombre
            ..confianza = resultado.confianza
            ..alternativas = resultado.alternativas;
          _sugerencia = sugerencia;
          // Nombre compuesto por el pipeline: tipo + color, solo con
          // detección fiable y nunca sobre un nombre escrito a mano.
          if (!_nombreEditadoManual && pipeline.nombreSugerido != null) {
            _nombre.text = _mayusculaPrimera(pipeline.nombreSugerido!);
            _campoIA('nombre');
            _registrarOrigen(
              'nombre',
              OrigenAtributo.detectado,
              confianza: resultado.confianza,
            );
          }
          _aplicarSugerenciaLocal(sugerencia);
          _aplicarAtributosPipeline(
            pipeline.atributos,
            origenes: pipeline.origenesAtributos,
            confianzas: pipeline.confianzasAtributos,
          );
        } else {
          // Sin coincidencia o error: no se conserva una confianza antigua
          // que ya no corresponde a esta foto.
          _sugerencia = null;
        }
        _analizandoColores = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _resultadoAnalisis = AnalisisLocalError(
          tipo: TipoErrorAnalisis.inferenciaFallida,
          mensaje: 'El análisis local no pudo completarse.',
          detalle: '$e',
        );
        _analizandoColores = false;
      });
    } finally {
      if (mounted) setState(() => _iaCargando = false);
    }
  }

  /// Regenera el nombre a partir del último pipeline, sin volver a ejecutar
  /// el modelo. Solo se ofrece cuando hay base fiable.
  void _regenerarNombre() {
    final pipeline = _ultimoPipeline;
    if (pipeline == null || pipeline.nombreSugerido == null) return;
    setState(() {
      _nombreEditadoManual = false;
      _nombre.text = _mayusculaPrimera(pipeline.nombreSugerido!);
      final r = pipeline.reconocimiento;
      _registrarOrigen(
        'nombre',
        OrigenAtributo.detectado,
        confianza: r is AnalisisLocalOk ? r.confianza : 0.5,
      );
    });
  }

  /// Aplica los atributos inferidos por reglas locales, sin pisar campos
  /// que el usuario ya haya corregido.
  void _aplicarAtributosPipeline(
    Map<String, Object> atributos, {
    Map<String, OrigenAtributo> origenes = const {},
    Map<String, double> confianzas = const {},
  }) {
    void origenDe(String clave) {
      final o = origenes[clave] ?? OrigenAtributo.regla;
      _registrarOrigen(clave, o, confianza: confianzas[clave]);
    }

    bool esUsuario(String clave) =>
        _origenes[clave] == OrigenAtributo.usuario.name;

    void poner(String clave, void Function(Object) aplicar) {
      final valor = atributos[clave];
      if (valor == null) return;
      if (esUsuario(clave)) return;
      aplicar(valor);
    }

    void texto(String clave, TextEditingController control) {
      poner(clave, (v) {
        if (control.text.trim().isEmpty) {
          control.text = v as String;
          origenDe(clave);
        }
      });
    }

    texto('material', _material);
    texto('manga', _manga);
    texto('cuello', _cuello);
    texto('corte', _corte);
    texto('ajuste', _ajuste);
    texto('longitud', _longitud);
    texto('cierre', _cierre);
    texto('estampado', _estampado);
    texto('textura', _textura);
    poner('rolEstructural', (v) {
      _rolEstructural = v as String;
      origenDe('rolEstructural');
    });
    poner('estructura', (v) {
      _estructura = v as String;
      origenDe('estructura');
    });
    poner('aislamiento', (v) {
      _aislamiento = v as int;
      origenDe('aislamiento');
    });
    poner('nivelCapa', (v) {
      _nivelCapa = v as int;
      origenDe('nivelCapa');
    });
    poner('solapa', (v) {
      _solapa = v as String;
      origenDe('solapa');
    });
    poner('modoUso', (v) {
      _modoUso = v as String;
      origenDe('modoUso');
    });
    poner('estaciones', (v) {
      if (_estacionesEditadas) return;
      _estaciones = (v as Set<Estacion>).toSet();
      origenDe('estaciones');
    });
    poner('tempMin', (v) {
      if (_tempsEditadas) return;
      _tempMin.text = (v as num).toStringAsFixed(0);
      origenDe('tempMin');
    });
    poner('tempMax', (v) {
      if (_tempsEditadas) return;
      _tempMax.text = (v as num).toStringAsFixed(0);
      origenDe('tempMax');
    });
    poner('estilo', (v) {
      _estilo = v as Estilo;
      origenDe('estilo');
    });
    poner('formalidad', (v) {
      _formalidad = (v as int).toDouble();
      origenDe('formalidad');
    });
  }

  /// Marca un campo como sugerido por IA sin tocar su origen explícito.
  void _campoIA(String campo) => _camposIA.add(campo);

  /// Aviso explícito del resultado del análisis local: éxito con confianza,
  /// sugerencia débil o error con posibilidad de reintentar. Nunca se oculta
  /// un fallo ni se simula un acierto.
  List<Widget> _bannerAnalisis(BuildContext context) {
    final r = _resultadoAnalisis;
    if (r == null || _iaCargando) return const [];
    final cs = Theme.of(context).colorScheme;
    final tt = Theme.of(context).textTheme;

    Widget contenedor({
      required Color fondo,
      required Color texto,
      required Widget hijo,
    }) =>
        Container(
          width: double.infinity,
          color: fondo,
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: texto),
            child: IconTheme.merge(
              data: IconThemeData(color: texto, size: 18),
              child: hijo,
            ),
          ),
        );

    Widget chip(HipotesisPrenda h) => ActionChip(
          visualDensity: VisualDensity.compact,
          label: Text(
            '${_mayuscula(h.subcategoria.isNotEmpty ? h.subcategoria : h.categoria.etiqueta.toLowerCase())}'
            ' · ${(h.probabilidad * 100).round()}%',
          ),
          onPressed: () => _elegirAlternativa(h),
        );

    switch (r) {
      case final AnalisisLocalOk ok:
        final fiable = ok.fiable;
        return [
          contenedor(
            fondo: fiable
                ? cs.primaryContainer.withValues(alpha: 0.6)
                : cs.tertiaryContainer.withValues(alpha: 0.75),
            texto: fiable ? cs.onPrimaryContainer : cs.onTertiaryContainer,
            hijo: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(fiable ? Icons.verified : Icons.help_outline),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        fiable
                            ? 'Detectado en el dispositivo: '
                                '${_mayuscula(ok.subcategoria)} · '
                                '${(ok.confianza * 100).round()}%'
                            : ok.ambiguo
                                ? 'Dos tipos muy parecidos: '
                                    '${_mayuscula(ok.subcategoria)} frente a '
                                    '${_mayuscula(ok.alternativas[1].subcategoria)}'
                                : 'Sugerencia con confianza baja: '
                                    '${_mayuscula(ok.subcategoria)} · '
                                    '${(ok.confianza * 100).round()}%',
                        style: tt.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text('${ok.latencia.inMilliseconds} ms',
                        style: tt.labelSmall),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  fiable
                      ? 'Origen A · modelo local, sin conexión. Revisa y '
                          'corrige lo que quieras.'
                      : ok.ambiguo
                          ? 'Origen A · modelo local. Las dos opciones se '
                              'parecen mucho: confirma cuál es la correcta.'
                          : 'Origen A · modelo local. La confianza es baja: '
                              'confirma o elige otra opción.',
                  style: tt.labelSmall,
                ),
                if (ok.alternativas.length > 1) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('¿No es ${ok.subcategoria}?',
                          style: tt.labelSmall),
                      for (final a in ok.alternativas.skip(1)) chip(a),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ];

      case final AnalisisLocalSinCoincidencia sin:
        return [
          contenedor(
            fondo: cs.surfaceContainerHighest,
            texto: cs.onSurface,
            hijo: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.search_off),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'No he podido identificar la prenda con seguridad',
                        style: tt.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text('${(sin.confianzaMaxima * 100).round()}% máx.',
                        style: tt.labelSmall),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'El modelo local se ejecutó correctamente, pero ninguna '
                  'categoría supera el umbral. Elige el tipo o rellénalo a mano:',
                  style: tt.labelSmall,
                ),
                if (sin.alternativas.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final a in sin.alternativas) chip(a),
                    ],
                  ),
                ],
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: _analizarPrenda,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reintentar'),
                  ),
                ),
              ],
            ),
          ),
        ];

      case final AnalisisLocalError error:
        return [
          contenedor(
            fondo: cs.errorContainer,
            texto: cs.onErrorContainer,
            hijo: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.error_outline),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Análisis local: ${error.mensaje}',
                        style: tt.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                if (error.detalle != null && error.detalle!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(error.detalle!, style: tt.labelSmall),
                ],
                const SizedBox(height: 4),
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: error.reintentable ? _analizarPrenda : null,
                      icon: const Icon(Icons.refresh, size: 16),
                      label: const Text('Reintentar'),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Puedes seguir rellenando la prenda a mano.',
                        style: tt.labelSmall,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ];
    }
  }

  /// El usuario elige una de las hipótesis alternativas del clasificador
  /// local: cambia categoría, subcategoría y nombre base en un toque.
  void _elegirAlternativa(HipotesisPrenda alternativa) {
    setState(() {
      _categoria = alternativa.categoria;
      _registrarUsuario('categoria');
      if (alternativa.subcategoria.isNotEmpty) {
        _subcategoria.text = alternativa.subcategoria;
        _registrarUsuario('subcategoria');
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
    final origenIA = s.esLocal && s.confianza >= 0.5
        ? OrigenAtributo.detectado
        : OrigenAtributo.estimado;
    if (s.categoria != null &&
        _origenes['categoria'] != OrigenAtributo.usuario.name) {
      _categoria = s.categoria!;
      _registrarOrigen('categoria', origenIA, confianza: s.confianza);
    }
    if (s.subcategoria != null &&
        _subcategoria.text.trim().isEmpty &&
        _origenes['subcategoria'] != OrigenAtributo.usuario.name) {
      _subcategoria.text = s.subcategoria!;
      _registrarOrigen(
        'subcategoria',
        origenIA,
        confianza: (s.confianza - 0.05).clamp(0.0, 1.0),
      );
    }
    if (!_tempsEditadas &&
        _origenes['tempMin'] != OrigenAtributo.usuario.name) {
      _tempMin.text = _categoria.tempMinDefecto.toStringAsFixed(0);
    }
    if (!_tempsEditadas &&
        _origenes['tempMax'] != OrigenAtributo.usuario.name) {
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
    final confianzas = AtributosLocales.confianzas(
      categoria: _categoria,
      subcategoria: _subcategoria.text.trim().toLowerCase(),
    );
    bool esUsuario(String clave) =>
        _origenes[clave] == OrigenAtributo.usuario.name;
    void regla(String clave) => _registrarOrigen(
          clave,
          OrigenAtributo.regla,
          confianza: confianzas[clave],
        );

    for (final entrada in atributos.entries) {
      final clave = entrada.key;
      if (esUsuario(clave)) continue;
      switch (clave) {
        case 'estilo':
          _estilo = entrada.value as Estilo;
          regla('estilo');
        case 'formalidad':
          _formalidad = (entrada.value as int).toDouble();
          regla('formalidad');
        case 'usos':
          if (_usos.isEmpty) {
            _usos.addAll(entrada.value as List<String>);
            regla('usos');
          }
        case 'estaciones':
          if (!_estacionesEditadas) {
            _estaciones = (entrada.value as Set<Estacion>).toSet();
            regla('estaciones');
          }
        case 'tempMin':
          if (!_tempsEditadas) {
            _tempMin.text = (entrada.value as num).toStringAsFixed(0);
            regla('tempMin');
          }
        case 'tempMax':
          if (!_tempsEditadas) {
            _tempMax.text = (entrada.value as num).toStringAsFixed(0);
            regla('tempMax');
          }
        case 'rolEstructural':
          _rolEstructural = entrada.value as String;
          regla('rolEstructural');
        case 'estructura':
          _estructura = entrada.value as String;
          regla('estructura');
        case 'aislamiento':
          _aislamiento = entrada.value as int;
          regla('aislamiento');
        case 'nivelCapa':
          _nivelCapa = entrada.value as int;
          regla('nivelCapa');
        case 'solapa':
          _solapa = entrada.value as String;
          regla('solapa');
        case 'modoUso':
          _modoUso = entrada.value as String;
          regla('modoUso');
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
          }[clave];
          if (campo != null && campo.text.trim().isEmpty) {
            campo.text = entrada.value as String;
            regla(clave);
          }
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
        _registrarUsuario('colorPrincipal');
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
        _registrarUsuario('coloresSecundarios');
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
        _registrarUsuario('coloresSecundarios');
      });
    }
  }

  void _anadirUso(String texto) {
    final t = texto.trim();
    if (t.isEmpty || _usos.contains(t)) return;
    setState(() {
      _usos.add(t);
      _uso.clear();
      _registrarUsuario('usos');
    });
  }

  void _cambiarCategoria(Categoria? c) {
    if (c == null) return;
    setState(() {
      _categoria = c;
      _registrarUsuario('categoria');
    });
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
          nivelCapa: Value(_nivelCapa),
          rolEstructural: Value(_rolEstructural),
          estructura: Value(_estructura),
          aislamiento: Value(_aislamiento),
          solapa: Value(_solapa),
          modoUso: Value(_modoUso),
          origenAtributos: Value(
              _origenes.isEmpty ? null : jsonEncode(_origenes)),
          confianzaAtributos: Value(
              _confianzas.isEmpty ? null : jsonEncode(_confianzas)),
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
          nivelCapa: Value(_nivelCapa),
          rolEstructural: Value(_rolEstructural),
          estructura: Value(_estructura),
          aislamiento: Value(_aislamiento),
          solapa: Value(_solapa),
          modoUso: Value(_modoUso),
          origenAtributos: Value(
              _origenes.isEmpty ? null : jsonEncode(_origenes)),
          confianzaAtributos: Value(
              _confianzas.isEmpty ? null : jsonEncode(_confianzas)),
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
