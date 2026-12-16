import 'dart:async';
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
import '../../data/services/clasificador_local.dart';
import '../../data/services/reconocimiento_service.dart';
import '../../domain/models/enums.dart';
import '../../providers/app_providers.dart';
import '../widgets/dialogo_paleta.dart';

/// Estado de procesado de cada fotografía del lote.
enum EstadoPendiente {
  esperando,
  preparando,
  analizandoIA,
  listo,
  error;

  bool get ocupado => this == esperando || this == preparando || this == analizandoIA;
}

/// Una fotografía del lote de importación con TODA su ficha editable.
///
/// Conserva todas las características que la IA obtuvo, no solo la
/// categoría: colores, estilo, formalidad, material, estaciones,
/// temperaturas y atributos físicos.
class _Pendiente {
  _Pendiente({required this.rutaOrigen, required this.nombre});

  /// Archivo original elegido por el usuario (solo lectura, nunca se borra
  /// desde aquí).
  final String rutaOrigen;

  /// Rutas de la foto optimizada y la miniatura, creadas al preparar la
  /// imagen.
  String fotoPath = '';
  String thumbPath = '';

  String nombre;
  String subcategoria = '';
  Categoria categoria = Categoria.otrosComplementos;
  Color principal = colorDeHex('#9E9E9E');
  final List<Color> secundarios = [];
  String material = '';
  String manga = '';
  String cuello = '';
  String corte = '';
  String ajuste = '';
  String longitud = '';
  String cierre = '';
  String estampado = '';
  String textura = '';
  String detalles = '';
  Estilo estilo = Estilo.casual;
  double formalidad = 2;
  Set<Estacion> estaciones = Estacion.values.toSet();
  double? tempMin;
  double? tempMax;
  double? confianzaIA;
  List<HipotesisPrenda> alternativas = const [];
  bool colorEditadoManual = false;

  /// Verdadero cuando el usuario escribió el nombre a mano; en ese caso el
  /// análisis nunca lo sobreescribe.
  bool nombreEditadoManual = false;

  EstadoPendiente estado = EstadoPendiente.esperando;
  String? error;

  String get nombreSeguro =>
      nombre.trim().isEmpty ? 'Prenda' : nombre.trim();
}

/// Importación por lotes de fotografías.
///
/// Cada imagen se prepara localmente (optimización + detección de color
/// con separación del fondo) y, si la IA está configurada, se analiza
/// automáticamente. Los resultados van a una ficha PENDIENTE completa que
/// el usuario revisa y edita; nada se guarda hasta que él lo decide, y
/// entonces el guardado es transaccional: o se guardan todas las prendas
/// del lote o ninguna.
class ImportarScreen extends ConsumerStatefulWidget {
  const ImportarScreen({super.key});

  @override
  ConsumerState<ImportarScreen> createState() => _ImportarScreenState();
}

class _ImportarScreenState extends ConsumerState<ImportarScreen> {
  final List<_Pendiente> _pendientes = [];
  bool _procesando = false;
  bool _guardando = false;
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _refrescarConteo();
  }

  Future<void> _refrescarConteo() async {
    final total = await ref.read(itemRepoProvider).contar();
    if (mounted) setState(() => _total = total);
  }

  /// Visor de escaneado de la referencia: fotografía de la prenda en curso,
  /// esquinas de encuadre en melocotón, progreso y características ya
  /// detectadas por el modelo local.
  Widget _visorEscaner(
    BuildContext context, {
    required bool enProceso,
    required int listas,
  }) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final item = _pendientes.isEmpty ? null : _pendientes.first;
    final foto = item?.fotoPath;
    final tieneFoto = foto != null && foto.isNotEmpty;
    final progreso =
        _pendientes.isEmpty ? 0.0 : (listas / _pendientes.length).clamp(0.0, 1.0);

    final detectadas = <String>[];
    if (item != null && item.estado != EstadoPendiente.esperando) {
      if (item.categoria != Categoria.otrosComplementos) {
        detectadas.add(item.categoria.etiqueta);
      }
      final color = nombreDeColor(item.principal);
      if (color != null) detectadas.add(color);
      if (item.material.trim().isNotEmpty) detectadas.add(item.material.trim());
      if (item.estilo != Estilo.casual) detectadas.add(item.estilo.etiqueta);
    }

    return Container(
      height: 232,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0xFF191B20),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: oscuro ? AppTheme.borde : Colors.black.withValues(alpha: 0.08),
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (tieneFoto)
            Image.file(
              File(foto),
              fit: BoxFit.cover,
              cacheWidth: 900,
              errorBuilder: (_, _, _) => _fondoVisor(),
            )
          else
            _fondoVisor(),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.25),
                  Colors.black.withValues(alpha: 0.55),
                  Colors.black.withValues(alpha: 0.82),
                ],
                stops: const [0.0, 0.55, 1.0],
              ),
            ),
          ),
          Positioned.fill(child: _marcoEscaner()),
          Positioned(
            top: 12,
            right: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: AppTheme.melocoton.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppTheme.melocoton.withValues(alpha: 0.45),
                ),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 12, color: AppTheme.melocoton),
                  SizedBox(width: 4),
                  Text(
                    'IA local',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.melocoton,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            top: enProceso ? 70 : 82,
            child: Column(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.melocoton.withValues(alpha: 0.18),
                    border: Border.all(
                      color: AppTheme.melocoton.withValues(alpha: 0.4),
                    ),
                  ),
                  child: const Icon(
                    Icons.center_focus_strong,
                    size: 22,
                    color: AppTheme.melocoton,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  enProceso
                      ? 'Analizando tu prenda...'
                      : tieneFoto
                      ? 'Prenda lista para revisar'
                      : 'Encuadra la prenda',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                if (enProceso) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: LinearProgressIndicator(
                      value: progreso,
                      minHeight: 4,
                      backgroundColor: Colors.white.withValues(alpha: 0.14),
                      valueColor:
                          const AlwaysStoppedAnimation(AppTheme.melocoton),
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (detectadas.isNotEmpty)
            Positioned(
              left: 14,
              right: 14,
              bottom: 12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Características detectadas:',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      for (final texto in detectadas.take(3))
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 9, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            texto,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _fondoVisor() {
    return Container(
      color: const Color(0xFF191B20),
      alignment: Alignment.center,
      child: Icon(
        Icons.checkroom,
        size: 72,
        color: AppTheme.melocoton.withValues(alpha: 0.18),
      ),
    );
  }

  /// Esquinas de encuadre del escáner (trazo fino melocotón).
  Widget _marcoEscaner() {
    Widget esquina({
      required Alignment alignment,
      required BorderRadius radius,
      required Border border,
    }) {
      return Align(
        alignment: alignment,
        child: Container(
          width: 28,
          height: 28,
          margin: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: border,
          ),
        ),
      );
    }

    const color = AppTheme.melocoton;
    return IgnorePointer(
      child: Stack(
        children: [
          esquina(
            alignment: Alignment.topLeft,
            radius: const BorderRadius.only(topLeft: Radius.circular(8)),
            border: const Border(
              top: BorderSide(color: color, width: 2),
              left: BorderSide(color: color, width: 2),
            ),
          ),
          esquina(
            alignment: Alignment.topRight,
            radius: const BorderRadius.only(topRight: Radius.circular(8)),
            border: const Border(
              top: BorderSide(color: color, width: 2),
              right: BorderSide(color: color, width: 2),
            ),
          ),
          esquina(
            alignment: Alignment.bottomLeft,
            radius: const BorderRadius.only(bottomLeft: Radius.circular(8)),
            border: const Border(
              bottom: BorderSide(color: color, width: 2),
              left: BorderSide(color: color, width: 2),
            ),
          ),
          esquina(
            alignment: Alignment.bottomRight,
            radius: const BorderRadius.only(bottomRight: Radius.circular(8)),
            border: const Border(
              bottom: BorderSide(color: color, width: 2),
              right: BorderSide(color: color, width: 2),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final enProceso = _procesando || _guardando;
    final listas = _pendientes.where((x) => x.estado == EstadoPendiente.listo).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Añadir prenda',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontFamily: 'Outfit',
                fontWeight: FontWeight.w700,
              ),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _visorEscaner(context, enProceso: enProceso, listas: listas),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: enProceso ? null : _elegirFotos,
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 14),
                        ),
                        icon: const Icon(Icons.photo_library, size: 18),
                        label: const Text(
                          'Elegir fotos',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                    if (Platform.isAndroid) ...[
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: enProceso ? null : _hacerFoto,
                        icon: const Icon(Icons.photo_camera, size: 18),
                        label: const Text('Cámara'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'Prendas en el armario: $_total de 1 000.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  'Cada foto se identifica en tu dispositivo con el modelo '
                  'local (ONNX), sin conexión ni clave API. Revisa cada '
                  'ficha antes de guardar.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (_procesando && _pendientes.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Analizando… $listas de ${_pendientes.length} listas '
                      '(puedes ir editando las que ya están).',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _pendientes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.photo_library_outlined,
                              size: 56, color: esquema.onSurfaceVariant),
                          const SizedBox(height: 16),
                          const Text(
                            'Selecciona una o varias fotografías',
                            style: TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Se optimizarán, se detectará su color y, si '
                            'tienes la IA activada, se identificarán '
                            'automáticamente. Revisa cada ficha y guarda '
                            'cuando quieras.',
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 96),
                    itemCount: _pendientes.length,
                    itemBuilder: (context, i) {
                      final item = _pendientes[i];
                      return _fila(item, i);
                    },
                  ),
          ),
        ],
      ),
      bottomNavigationBar: _pendientes.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: FilledButton.icon(
                  onPressed:
                      (enProceso || _pendientes.any((x) => x.estado.ocupado))
                          ? null
                          : _guardarTodo,
                  icon: _guardando
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(
                      'Guardar ${_pendientes.where((x) => x.estado != EstadoPendiente.error).length} prendas'),
                ),
              ),
            ),
    );
  }

  // ------------------------------- Filas ----------------------------------

  Widget _fila(_Pendiente item, int indice) {
    final esquema = Theme.of(context).colorScheme;
    final enProceso = _procesando || _guardando;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ExpansionTile(
        initiallyExpanded: item.estado == EstadoPendiente.error,
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            children: [
              Image.file(
                File(item.thumbPath),
                width: 56,
                height: 56,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 56,
                  height: 56,
                  color: item.principal.withValues(alpha: 0.2),
                  child: Icon(Icons.checkroom, color: item.principal),
                ),
              ),
              if (item.estado.ocupado)
                Container(
                  width: 56,
                  height: 56,
                  color: Colors.black38,
                  child: const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                          strokeWidth: 2, color: Colors.white),
                    ),
                  ),
                ),
              if (item.estado == EstadoPendiente.listo)
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Icon(Icons.check_circle,
                      size: 18, color: esquema.primary),
                ),
            ],
          ),
        ),
        title: Text(
          item.nombreSeguro,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        subtitle: Text(
          switch (item.estado) {
            EstadoPendiente.esperando => 'En cola…',
            EstadoPendiente.preparando => 'Preparando imagen…',
            EstadoPendiente.analizandoIA => 'Analizando en el dispositivo…',
            EstadoPendiente.listo =>
              '${item.categoria.etiqueta}'
              '${item.confianzaIA != null ? ' · local ${(_confianza(item) * 100).round()}%' : ''}'
              '${item.error != null ? ' · revisar' : ''}',
            EstadoPendiente.error => item.error ?? 'Error al procesar',
          },
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 12,
            color: item.estado == EstadoPendiente.error
                ? esquema.error
                : esquema.onSurfaceVariant,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.estado == EstadoPendiente.error)
              IconButton(
                tooltip: 'Reintentar',
                icon: const Icon(Icons.refresh),
                onPressed: () => _reintentar(item),
              ),
            IconButton(
              tooltip: 'Quitar de la lista',
              icon: const Icon(Icons.close, size: 20),
              onPressed: enProceso
                  ? null
                  : () => setState(() {
                        _pendientes.removeAt(indice);
                      }),
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
            child: Column(
              children: [
                if (item.error != null &&
                    item.estado != EstadoPendiente.error) ...[
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: esquema.tertiaryContainer.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.error!,
                      style: TextStyle(
                        fontSize: 12,
                        color: esquema.onTertiaryContainer,
                      ),
                    ),
                  ),
                ],
                TextFormField(
                  initialValue: item.nombre,
                  enabled: !item.estado.ocupado,
                  decoration: const InputDecoration(
                      labelText: 'Nombre', isDense: true),
                  onChanged: (v) {
                    item.nombre = v;
                    item.nombreEditadoManual = true;
                  },
                ),
                const SizedBox(height: 8),
                TextFormField(
                  initialValue: item.subcategoria,
                  enabled: !item.estado.ocupado,
                  decoration: const InputDecoration(
                    labelText: 'Subcategoría (opcional)',
                    isDense: true,
                  ),
                  onChanged: (v) => item.subcategoria = v,
                ),
                if (item.alternativas.length > 1) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text('¿Otra cosa?',
                          style: Theme.of(context).textTheme.labelSmall),
                      for (final alternativa in item.alternativas.skip(1))
                        ActionChip(
                          label: Text(
                              '${alternativa.subcategoria.isNotEmpty ? alternativa.subcategoria : alternativa.categoria.etiqueta.toLowerCase()} '
                              '(${(alternativa.probabilidad * 100).round()}%)',
                              style: const TextStyle(fontSize: 11)),
                          onPressed: () => setState(() {
                            item.categoria = alternativa.categoria;
                            if (alternativa.subcategoria.isNotEmpty) {
                              item.subcategoria = alternativa.subcategoria;
                            }
                            final colorNombre =
                                nombreDeColor(item.principal);
                            final base = alternativa.subcategoria.isNotEmpty
                                ? alternativa.subcategoria
                                : alternativa.categoria.etiqueta
                                    .toLowerCase();
                            item.nombre = colorNombre == null
                                ? base
                                : '$base ${colorNombre.toLowerCase()}';
                          }),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 8),
                DropdownButtonFormField<Categoria>(
                  initialValue: item.categoria,
                  enabled: !item.estado.ocupado,
                  decoration: const InputDecoration(
                      labelText: 'Categoría', isDense: true),
                  isExpanded: true,
                  items: [
                    for (final c in Categoria.values)
                      DropdownMenuItem(value: c, child: Text(c.etiqueta)),
                  ],
                  onChanged: (c) => setState(() {
                    if (c != null) {
                      item.categoria = c;
                      item.tempMin ??= null;
                    }
                  }),
                ),
                const SizedBox(height: 10),
                _coloresFila(item),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<Estilo>(
                        initialValue: item.estilo,
                        enabled: !item.estado.ocupado,
                        decoration: const InputDecoration(
                            labelText: 'Estilo', isDense: true),
                        items: [
                          for (final e in Estilo.values)
                            DropdownMenuItem(
                                value: e, child: Text(e.etiqueta)),
                        ],
                        onChanged: (e) => setState(() {
                          if (e != null) item.estilo = e;
                        }),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        initialValue: item.material,
                        enabled: !item.estado.ocupado,
                        decoration: const InputDecoration(
                          labelText: 'Material',
                          isDense: true,
                        ),
                        onChanged: (v) => item.material = v,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text('Estaciones',
                    style: Theme.of(context).textTheme.labelSmall),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final e in Estacion.values)
                      FilterChip(
                        label: Text(e.etiqueta,
                            style: const TextStyle(fontSize: 12)),
                        selected: item.estaciones.contains(e),
                        onSelected: item.estado.ocupado
                            ? null
                            : (sel) => setState(() {
                                  sel
                                      ? item.estaciones.add(e)
                                      : item.estaciones.remove(e);
                                }),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue:
                            item.tempMin?.toStringAsFixed(0) ?? '',
                        enabled: !item.estado.ocupado,
                        decoration: const InputDecoration(
                          labelText: 'Temp. mín (°C)',
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (v) =>
                            item.tempMin = double.tryParse(
                                v.trim().replaceAll(',', '.')),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        initialValue:
                            item.tempMax?.toStringAsFixed(0) ?? '',
                        enabled: !item.estado.ocupado,
                        decoration: const InputDecoration(
                          labelText: 'Temp. máx (°C)',
                          isDense: true,
                        ),
                        keyboardType: TextInputType.number,
                        onChanged: (v) =>
                            item.tempMax = double.tryParse(
                                v.trim().replaceAll(',', '.')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'Temperatura por defecto de la categoría: '
                  '${item.categoria.tempMinDefecto.toStringAsFixed(0)}–'
                  '${item.categoria.tempMaxDefecto.toStringAsFixed(0)} °C '
                  '(se usará si dejas los campos vacíos).',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  double _confianza(_Pendiente item) => item.confianzaIA ?? 0;

  Widget _coloresFila(_Pendiente item) {
    return Row(
      children: [
        CirculoColor(color: item.principal, tamano: 28),
        const SizedBox(width: 4),
        for (final c in item.secundarios.take(4)) ...[
          const SizedBox(width: 4),
          CirculoColor(color: c, tamano: 20),
        ],
        const Spacer(),
        IconButton(
          tooltip: 'Cambiar color principal',
          icon: const Icon(Icons.palette_outlined, size: 20),
          onPressed: item.estado.ocupado ? null : () => _elegirPrincipal(item),
        ),
        IconButton(
          tooltip: 'Añadir color secundario',
          icon: const Icon(Icons.add_circle_outline, size: 20),
          onPressed: item.estado.ocupado ? null : () => _elegirSecundario(item),
        ),
      ],
    );
  }

  Future<void> _elegirPrincipal(_Pendiente item) async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => DialogoPaleta(
          colorInicial: item.principal, titulo: 'Color principal'),
    );
    if (elegido != null) {
      setState(() {
        item.principal = elegido;
        item.colorEditadoManual = true;
      });
    }
  }

  Future<void> _elegirSecundario(_Pendiente item) async {
    final elegido = await showDialog<Color>(
      context: context,
      builder: (_) => DialogoPaleta(
          colorInicial: item.principal, titulo: 'Color secundario'),
    );
    if (elegido != null) {
      setState(() {
        item.secundarios.add(elegido);
        item.colorEditadoManual = true;
      });
    }
  }

  // --------------------------- Captura y proceso --------------------------

  Future<void> _elegirFotos() async {
    try {
      final archivos = await FilePicker.pickFiles(type: FileType.image);
      final rutas =
          archivos.map((f) => f.path).whereType<String>().toList();
      await _procesar(rutas);
    } catch (e) {
      _error('No se pudo elegir las imágenes: $e');
    }
  }

  Future<void> _hacerFoto() async {
    try {
      final foto = await ImagePicker()
          .pickImage(source: ImageSource.camera, imageQuality: 90);
      if (foto == null) return;
      await _procesar([foto.path]);
    } catch (e) {
      _error('No se pudo hacer la foto: $e');
    }
  }

  Future<void> _procesar(List<String> rutas) async {
    if (rutas.isEmpty) return;

    final cupo = 1000 - _total - _pendientes.length;
    if (cupo <= 0) {
      _error('El armario está lleno (máximo 1 000 prendas).');
      return;
    }
    final aceptadas = rutas.take(cupo).toList();

    // Solo clasificador local (ONNX): sin conexión, sin clave,
    // sin proveedor externo.
    setState(() => _procesando = true);

    // Añadir todas las entradas en cola y procesarlas una a una para que
    // la interfaz siga viva y el usuario vea el progreso de cada foto.
    final nuevos = <_Pendiente>[];
    for (final ruta in aceptadas) {
      final item = _Pendiente(
        rutaOrigen: ruta,
        nombre: 'Prenda ${_pendientes.length + nuevos.length + 1}',
      );
      item.estado = EstadoPendiente.preparando;
      item.error = null;
      nuevos.add(item);
    }
    if (mounted) setState(() => _pendientes.addAll(nuevos));

    for (final item in nuevos) {
      await _procesarItem(item);
    }

    await _refrescarConteo();
    if (mounted) setState(() => _procesando = false);
  }

  /// Prepara y analiza UNA fotografía con el pipeline único local (ONNX),
  /// actualizando su estado en pantalla.
  Future<void> _procesarItem(_Pendiente item) async {
    void refrescar() {
      if (mounted) setState(() {});
    }

    try {
      refrescar();
      final servicio = ref.read(imageServiceProvider);

      // 1. Optimizar y crear miniatura.
      final r = await servicio.preparar(item.rutaOrigen, nombre: item.nombre);
      item.fotoPath = r.foto;
      item.thumbPath = r.miniatura;
      item.estado = EstadoPendiente.analizandoIA;
      refrescar();

      // 2. Pipeline único: segmentación + paleta + corte + CLIP + nombre.
      final bytes = await servicio.leerBytes(r.foto);
      final pipeline =
          await AnalisisPrendaService(servicio).analizar(bytes);
      final colores = pipeline.colores;
      if (!item.colorEditadoManual) {
        item.principal = colorDeHex(colores.$1);
        item.secundarios
          ..clear()
          ..addAll(colores.$2.map(colorDeHex).take(3));
      }

      switch (pipeline.reconocimiento) {
        case final AnalisisLocalOk ok:
          final sugerencia = SugerenciaReconocimiento()
            ..esLocal = true
            ..categoria = ok.categoria
            ..subcategoria = ok.subcategoria
            ..nombre = ok.nombre
            ..confianza = ok.confianza
            ..alternativas = ok.alternativas;
          _aplicarSugerencia(item, sugerencia);
          item.confianzaIA = ok.confianza;
          item.alternativas = ok.alternativas;
          // Nombre combinado: solo si la detección es fiable y el usuario
          // no lo ha editado a mano.
          if (!item.nombreEditadoManual &&
              ok.fiable &&
              pipeline.nombreSugerido != null) {
            item.nombre = _mayuscula(pipeline.nombreSugerido!);
          }
          item.error = !ok.fiable
              ? (ok.ambiguo
                  ? 'Dos tipos muy parecidos: elige el correcto antes de '
                      'guardar.'
                  : 'Confianza baja (${(ok.confianza * 100).round()}%): '
                      'revisa el tipo antes de guardar.')
              : null;
        case final AnalisisLocalSinCoincidencia sin:
          item.error = 'No identificada con seguridad '
              '(${(sin.confianzaMaxima * 100).round()}% máx.). '
              'Elige el tipo a mano.';
          item.alternativas = sin.alternativas;
        case final AnalisisLocalError error:
          item.estado = EstadoPendiente.error;
          item.error = error.mensaje +
              (error.detalle == null ? '' : ' (${error.detalle})');
          refrescar();
          return;
        case null:
          item.estado = EstadoPendiente.error;
          item.error = 'El modelo local no está disponible: '
              'revisa la instalación de la app.';
          refrescar();
          return;
      }
      // Atributos inferidos por reglas, solo donde el usuario no escribió.
      _aplicarAtributos(item, pipeline.atributos);
      if (!colores.fondoSeparado) {
        item.error = 'No pude separar la prenda del fondo: '
            'revisa el color y el tipo detectados.';
      }
      item.estado = EstadoPendiente.listo;
      refrescar();
    } catch (e) {
      item.estado = EstadoPendiente.error;
      item.error = 'No se pudo procesar la imagen: $e';
      refrescar();
    }
  }

  /// Rellena los atributos inferidos por reglas locales, sin pisar lo que
  /// el usuario haya corregido a mano.
  void _aplicarAtributos(_Pendiente item, Map<String, Object> atributos) {
    void poner(String clave, void Function(Object) aplicar) {
      final valor = atributos[clave];
      if (valor == null) return;
      aplicar(valor);
    }

    poner('material', (v) => item.material = v as String);
    poner('manga', (v) => item.manga = v as String);
    poner('cuello', (v) => item.cuello = v as String);
    poner('corte', (v) => item.corte = v as String);
    poner('ajuste', (v) => item.ajuste = v as String);
    poner('longitud', (v) => item.longitud = v as String);
    poner('cierre', (v) => item.cierre = v as String);
    poner('estampado', (v) => item.estampado = v as String);
    poner('textura', (v) => item.textura = v as String);
    poner('estilo', (v) => item.estilo = v as Estilo);
    poner('formalidad', (v) => item.formalidad = (v as int).toDouble());
  }

  /// Aplica una sugerencia IA a la ficha pendiente, campo a campo.
  void _aplicarSugerencia(_Pendiente item, SugerenciaReconocimiento s) {
    item.confianzaIA = s.confianza;
    if (s.nombre != null) item.nombre = s.nombre!;
    if (s.categoria != null) item.categoria = s.categoria!;
    if (s.subcategoria != null) item.subcategoria = s.subcategoria!;
    if (s.colorPrincipal?.hex != null && !item.colorEditadoManual) {
      item.principal = colorDeHex(s.colorPrincipal!.hex!);
    }
    if (s.coloresSecundarios.isNotEmpty && !item.colorEditadoManual) {
      for (final c in s.coloresSecundarios) {
        if (c.hex == null) continue;
        final color = colorDeHex(c.hex!);
        if (color != item.principal && !item.secundarios.contains(color)) {
          item.secundarios.add(color);
        }
        if (item.secundarios.length >= 3) break;
      }
    }
    if (s.material != null) item.material = s.material!;
    if (s.manga != null) item.manga = s.manga!;
    if (s.cuello != null) item.cuello = s.cuello!;
    if (s.corte != null) item.corte = s.corte!;
    if (s.ajuste != null) item.ajuste = s.ajuste!;
    if (s.longitud != null) item.longitud = s.longitud!;
    if (s.cierre != null) item.cierre = s.cierre!;
    if (s.estampado != null) item.estampado = s.estampado!;
    if (s.textura != null) item.textura = s.textura!;
    if (s.detalles != null) item.detalles = s.detalles!;
    if (s.estilo != null) item.estilo = s.estilo!;
    if (s.formalidad != null) item.formalidad = s.formalidad!.toDouble();
    if (s.estaciones.isNotEmpty) item.estaciones = s.estaciones;
    if (s.tempMin != null) item.tempMin = s.tempMin;
    if (s.tempMax != null) item.tempMax = s.tempMax;
  }

  /// Reintenta una fotografía que falló, con el clasificador local (ONNX).
  Future<void> _reintentar(_Pendiente item) async {
    if (item.estado.ocupado) return;
    item.estado = EstadoPendiente.preparando;
    item.error = null;
    setState(() {});
    await _procesarItem(item);
  }

  // ------------------------------ Guardado --------------------------------

  /// Guarda TODAS las fichas listas en una única transacción: o se guardan
  /// todas o no se guarda ninguna. Así no hay guardados parciales
  /// silenciosos ni duplicados al reintentar.
  Future<void> _guardarTodo() async {
    final guardables = _pendientes
        .where((x) => x.estado != EstadoPendiente.error && !x.estado.ocupado)
        .toList();
    if (guardables.isEmpty) return;

    setState(() => _guardando = true);
    try {
      final lote = <ItemsCompanion>[];
      for (final item in guardables) {
        final tempMin = item.tempMin ?? item.categoria.tempMinDefecto;
        final tempMax = item.tempMax ?? item.categoria.tempMaxDefecto;
        lote.add(ItemsCompanion.insert(
          nombre: item.nombreSeguro,
          categoria: item.categoria,
          colorPrincipal: hexDeColor(item.principal),
          subcategoria: Value(item.subcategoria.trim()),
          coloresSecundarios:
              Value(item.secundarios.map(hexDeColor).join(',')),
          estaciones: Value(item.estaciones.isEmpty
              ? Estacion.values.toSet()
              : item.estaciones),
          tempMin: Value(tempMin),
          tempMax: Value(tempMax),
          estilo: Value(item.estilo),
          formalidad: Value(item.formalidad.round()),
          material: Value(item.material.trim().isEmpty ? null : item.material.trim()),
          disponibilidad: const Value(Disponibilidad.disponible),
          fotoPath: Value(item.fotoPath),
          thumbPath: Value(item.thumbPath),
          manga: Value(item.manga.trim().isEmpty ? null : item.manga.trim()),
          cuello: Value(item.cuello.trim().isEmpty ? null : item.cuello.trim()),
          corte: Value(item.corte.trim().isEmpty ? null : item.corte.trim()),
          ajuste: Value(item.ajuste.trim().isEmpty ? null : item.ajuste.trim()),
          longitud:
              Value(item.longitud.trim().isEmpty ? null : item.longitud.trim()),
          cierre: Value(item.cierre.trim().isEmpty ? null : item.cierre.trim()),
          estampado: Value(
              item.estampado.trim().isEmpty ? null : item.estampado.trim()),
          textura:
              Value(item.textura.trim().isEmpty ? null : item.textura.trim()),
          detalles: Value(
              item.detalles.trim().isEmpty ? null : item.detalles.trim()),
          confianzaIA: Value(item.confianzaIA),
        ));
      }

      await ref.read(itemRepoProvider).insertarVarias(lote);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                '${lote.length} prendas guardadas en el armario.'),
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      _error(
          'No se pudo guardar el lote. No se guardó ninguna prenda y no se '
          'ha perdido nada: revisa e inténtalo de nuevo. Detalle: $e');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _error(String mensaje) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(mensaje)));
  }

  String _mayuscula(String s) =>
      s.isEmpty ? s : '${s[0].toUpperCase()}${s.substring(1)}';
}
