import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../data/database/app_database.dart';
import '../../data/services/prenda_online_service.dart';
import '../../domain/avatar/ajuste_talla.dart';
import '../../domain/avatar/composicion_probador.dart';
import '../../domain/avatar/medidas.dart';
import '../../domain/models/enums.dart';
import '../../data/repositories/avatar_repository.dart'
    show AvatarConConfianza;
import '../../providers/app_providers.dart';
import '../widgets/avatar_foto_view.dart';
import '../widgets/prenda_vestida.dart';
import 'avatar_screen.dart';

/// PROBADOR: ve el conjunto seleccionado sobre TU cuerpo real (la foto
/// que subiste) y prueba prendas de una tienda online con una talla
/// concreta, para ver si quedaría ajustada, bien o muy grande.
///
/// Es una SIMULACIÓN 2D orientativa, no un render fotorrealista: la
/// prenda se coloca sobre la zona del cuerpo que le corresponde usando
/// la pose detectada en tu foto, y el tamaño se ajusta según la holgura
/// estimada. Las etiquetas «estimado» son siempre visibles.
class ProbadorScreen extends ConsumerStatefulWidget {
  const ProbadorScreen({
    super.key,
    this.porRol,
    this.titulo,
  });

  /// Conjunto seleccionado (desde Conjuntos) o null para empezar vacío.
  final Map<Rol, List<Prenda>>? porRol;
  final String? titulo;

  @override
  ConsumerState<ProbadorScreen> createState() => _ProbadorScreenState();
}

class _ProbadorScreenState extends ConsumerState<ProbadorScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this);

  // ---- Prenda online -------------------------------------------------------
  final _controladorUrl = TextEditingController();
  bool _cargandoUrl = false;
  String? _errorUrl;
  PrendaOnline? _prendaOnline;
  String? _rutaImagenOnline;

  // Tipo de prenda del enlace y talla probada.
  bool _esPantalon = false;
  String? _tallaElegida;
  double? _medidaPrendaCm;

  ResultadoAjuste? _ajuste;

  /// Capa de visualización activa (prenda recortada real, color, textura o
  /// colores por nivel de capa).
  ModoVistaPrenda _modoVista = ModoVistaPrenda.prenda;

  @override
  void dispose() {
    _tabs.dispose();
    _controladorUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final avatar = ref.watch(avatarProvider);
    final prendas = _prendasDeOutfit();
    ref.listen(avatarProvider, (anterior, siguiente) {
      if (siguiente.hasValue && mounted) {
        setState(() => _recalcularAjuste(siguiente.value));
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Probador'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Mi conjunto'),
            Tab(text: 'Prenda online'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _tabConjunto(context, avatar.value, prendas),
          _tabOnline(context, avatar.value),
        ],
      ),
    );
  }

  List<Prenda> _prendasDeOutfit() {
    final porRol = widget.porRol;
    if (porRol == null) return const [];
    // De dentro hacia fuera: así el jersey tapa la camisa y el abrigo tapa
    // al jersey al pintarlos sobre la foto.
    return ordenPintadoPrendas(porRol);
  }

  // ------------------------------ Tab 1: conjunto ---------------------------

  Widget _tabConjunto(
    BuildContext context,
    AvatarConConfianza? avatar,
    List<Prenda> prendas,
  ) {
    final cuerpo = _vistaCuerpo(
      context,
      avatar: avatar,
      prendas: prendas,
      pie: prendas.isEmpty
          ? 'Elige un conjunto en la pestaña Conjuntos y pulsa '
              '«Probar en mi cuerpo».'
          : 'Simulación 2D orientativa: cada prenda se recorta de su foto '
              '(segmentación local aproximada) y se viste por capas sobre tu '
              'cuerpo. No es un render fotorrealista.',
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _bannerEstimacion(context),
        const SizedBox(height: 12),
        if (avatar == null || !avatar.tieneFotos) _tarjetaSinFoto(context),
        if (avatar == null || !avatar.tieneFotos) const SizedBox(height: 12),
        cuerpo,
        const SizedBox(height: 14),
        if (prendas.isNotEmpty) ...[
          Text('Prendas del conjunto', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final p in prendas)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: _miniatura(p),
                title: Text(p.nombre),
                subtitle: Text(p.categoria.etiqueta),
              ),
            ),
        ],
        const SizedBox(height: 20),
      ],
    );
  }

  Widget _miniatura(Prenda p) {
    final ruta = p.thumbPath ?? p.fotoPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: ruta != null
          ? Image.file(File(ruta), width: 46, height: 46, fit: BoxFit.cover)
          : Container(
              width: 46,
              height: 46,
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              child: const Icon(Icons.checkroom, size: 20),
            ),
    );
  }

  // ------------------------------ Tab 2: online -----------------------------

  Widget _tabOnline(BuildContext context, AvatarConConfianza? avatar) {
    final tallas = _esPantalon
        ? ['30', '32', '34', '36', '38', '40', '42', '44', '46', '48']
        : const ['XS', 'S', 'M', 'L', 'XL', 'XXL'];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _bannerEstimacion(context),
        const SizedBox(height: 12),
        Text(
          'Prueba una prenda de una tienda',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 4),
        const Text(
          'Pega el enlace del producto: descargo su foto y su nombre para '
          'colocarla sobre tu cuerpo. Si la tienda bloquea la descarga, '
          'puedes subir una captura o foto de la prenda.',
          style: TextStyle(fontSize: 12.5),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _controladorUrl,
                keyboardType: TextInputType.url,
                decoration: const InputDecoration(
                  labelText: 'Enlace del producto',
                  hintText: 'https://…',
                  prefixIcon: Icon(Icons.link),
                ),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              onPressed: _cargandoUrl ? null : () => _cargarUrl(),
              child: _cargandoUrl
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Cargar'),
            ),
          ],
        ),
        if (_errorUrl != null) ...[
          const SizedBox(height: 8),
          Text(
            _errorUrl!,
            style: TextStyle(
              fontSize: 12.5,
              color: Theme.of(context).colorScheme.error,
            ),
          ),
        ],
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _elegirFotoPropia,
            icon: const Icon(Icons.photo_library_outlined, size: 18),
            label: const Text('Subir foto o captura de la prenda'),
          ),
        ),
        const SizedBox(height: 12),
        if (_prendaOnline != null) ...[
          Text(
            _prendaOnline!.titulo,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: 10),
        ],
        // Cuerpo con la prenda online superpuesta.
        _vistaCuerpo(
          context,
          avatar: avatar,
          prendas: const [],
          prendaOnlineRuta: _rutaImagenOnline,
          categoriaOnline: _esPantalon ? Categoria.pantalones : Categoria.chaquetas,
          escalaOnline: _ajuste?.escalaVisual,
          pie: _rutaImagenOnline == null
              ? 'Aún no hay prenda cargada.'
              : 'Simulación 2D orientativa con la talla ${_tallaElegida ?? '—'}; '
                  'la prenda se recorta de su fondo y se ajusta a tu cuerpo.',
        ),
        const SizedBox(height: 14),
        // Tipo + talla.
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Superior'), icon: Icon(Icons.checkroom)),
            ButtonSegment(value: true, label: Text('Pantalón'), icon: Icon(Icons.straighten)),
          ],
          selected: {_esPantalon},
          onSelectionChanged: (s) => setState(() {
            _esPantalon = s.first;
            _tallaElegida = null;
            _ajuste = null;
            _medidaPrendaCm = null;
          }),
        ),
        const SizedBox(height: 12),
        Text('Talla a probar', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 6),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final talla in tallas)
              ChoiceChip(
                label: Text(talla),
                selected: _tallaElegida == talla,
                onSelected: (_) => setState(() {
                  _tallaElegida = talla;
                  _recalcularAjuste(avatar);
                }),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (avatar == null)
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant
                    .withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Para comparar la talla necesito tus medidas',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Escribe tu pecho y cintura en Mi avatar (o sube tu foto). '
                  'Sin medidas solo puedo mostrarte la prenda, no si te '
                  'quedará bien.',
                  style: TextStyle(fontSize: 12.5),
                ),
                const SizedBox(height: 6),
                TextButton.icon(
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AvatarScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.accessibility_new, size: 18),
                  label: const Text('Ir a Mi avatar'),
                ),
              ],
            ),
          ),
        TextField(
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _esPantalon
                ? 'Cintura de la prenda (cm), si la tienda lo indica'
                : 'Pecho de la prenda (cm), si la tienda lo indica',
            hintText: 'Opcional: mejora la precisión',
            helperText:
                'Si lo dejas vacío uso una tabla estándar de la talla '
                '(marcada como estimada).',
          ),
          onChanged: (v) {
            final n = double.tryParse(v.trim().replaceAll(',', '.'));
            _medidaPrendaCm = (n != null && n > 20 && n < 300) ? n : null;
            _recalcularAjuste(avatar);
          },
        ),
        const SizedBox(height: 14),
        if (_ajuste != null) _tarjetaAjuste(context, _ajuste!),
        const SizedBox(height: 24),
      ],
    );
  }

  void _recalcularAjuste(AvatarConConfianza? avatar) {
    final talla = _tallaElegida;
    final medidas =
        avatar == null ? null : ref.read(avatarRepoProvider).aMedidas(avatar.avatar);
    if (talla == null || medidas == null) {
      _ajuste = null;
      return;
    }
    final comparador = const ComparadorTallas();
    _ajuste = _esPantalon
        ? comparador.compararPantalon(medidas, talla,
            cinturaPrendaCm: _medidaPrendaCm)
        : comparador.compararSuperior(medidas, talla,
            pechoPrendaCm: _medidaPrendaCm);
  }

  Future<void> _elegirFotoPropia() async {
    final fuente = await _elegirFuenteImagen(context);
    if (fuente == null || !mounted) return;
    try {
      final elegida = await ImagePicker().pickImage(
        source: fuente,
        maxWidth: 1600,
        imageQuality: 88,
      );
      if (elegida == null || !mounted) return;
      final bytes = await elegida.readAsBytes();
      final ruta = await ref
          .read(prendaOnlineServiceProvider)
          .guardarBytesEnCache(bytes, prefijo: 'prenda_propia');
      if (!mounted) return;
      setState(() {
        _prendaOnline = const PrendaOnline(
          url: '',
          titulo: 'Prenda subida desde tu dispositivo',
          imagenUrl: null,
        );
        _rutaImagenOnline = ruta;
        _errorUrl = null;
        _recalcularAjuste(ref.read(avatarProvider).value);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorUrl = 'No pude abrir esa imagen: $e');
    }
  }

  Future<ImageSource?> _elegirFuenteImagen(BuildContext context) {
    if (Theme.of(context).platform == TargetPlatform.windows) {
      return Future.value(ImageSource.gallery);
    }
    return showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (hoja) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              subtitle: const Text('Una foto o captura que ya tengas'),
              onTap: () => Navigator.of(hoja).pop(ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar una foto ahora'),
              subtitle: const Text('Con la cámara del móvil'),
              onTap: () => Navigator.of(hoja).pop(ImageSource.camera),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _cargarUrl() async {
    setState(() {
      _cargandoUrl = true;
      _errorUrl = null;
      _prendaOnline = null;
      _rutaImagenOnline = null;
      _ajuste = null;
    });
    try {
      final servicio = ref.read(prendaOnlineServiceProvider);
      final prenda = await servicio.cargar(_controladorUrl.text);
      String? ruta;
      if (prenda.imagenBytes != null) {
        try {
          ruta = await servicio.guardarEnCache(prenda);
        } catch (_) {
          ruta = null;
        }
      }
      if (!mounted) return;
      setState(() {
        _prendaOnline = prenda;
        _rutaImagenOnline = ruta;
        if (ruta == null) {
          _errorUrl = 'No pude descargar la imagen del producto. Puedes '
              'subir una foto o captura de la prenda.';
        }
        _recalcularAjuste(ref.read(avatarProvider).value);
      });
    } on FormatException catch (e) {
      if (!mounted) return;
      setState(() => _errorUrl = e.message);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorUrl = 'No pude leer esa página (¿sin conexión?). Puedes '
            'subir una foto o captura de la prenda.';
      });
    } finally {
      if (mounted) setState(() => _cargandoUrl = false);
    }
  }

  // ------------------------------ Vista del cuerpo ---------------------------

  Widget _vistaCuerpo(
    BuildContext context, {
    required AvatarConConfianza? avatar,
    required List<Prenda> prendas,
    String? prendaOnlineRuta,
    Categoria? categoriaOnline,
    double? escalaOnline,
    required String pie,
  }) {
    final foto = avatar?.fotoPrincipal;
    final pose = avatar?.poseDe(foto);

    final Widget cuerpo = foto != null
        ? AvatarFotoView(ruta: foto.fotoPath, pose: pose)
        : SiluetaAvatar(
            medidas: avatar == null
                ? const MedidasCorporales(altura: 175)
                : ref.read(avatarRepoProvider).aMedidas(avatar.avatar),
          );

    final etiqueta = foto == null
        ? 'Avatar genérico de proporciones (sin foto). Sube una foto tuya '
            'para verte de verdad.'
        : 'Tu cuerpo, foto real guardada solo en este dispositivo.'
            '${pose == null ? ' Colocación aproximada (sin pose).' : ''}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Capas de visualización de la ventana del probador: la prenda real
        // recortada, teñida con su color, con textura de tejido o coloreada
        // según el nivel de capa que ocupa sobre el cuerpo.
        Row(
          children: [
            Icon(
              Icons.layers_outlined,
              size: 16,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              'Vista',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final modo in ModoVistaPrenda.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 6),
                        child: ChoiceChip(
                          key: Key('vista-${modo.name}'),
                          avatar: Icon(modo.icono, size: 15),
                          label: Text(modo.etiqueta),
                          selected: _modoVista == modo,
                          visualDensity: VisualDensity.compact,
                          onSelected: (_) => setState(() => _modoVista = modo),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 3 / 4,
            child: LayoutBuilder(
              builder: (context, restricciones) {
                final ancho = restricciones.maxWidth;
                final alto = restricciones.maxHeight;
                final capas = <Widget>[
                  Positioned.fill(child: cuerpo),
                ];

                if (foto != null) {
                  final composicion = const ComposicionProbador();
                  for (final p in prendas) {
                    final nivel = nivelVisualDePrenda(p);
                    // Las capas interiores van ligeramente más recogidas y
                    // las exteriores más amplias: el abrigo tapa al jersey y
                    // el jersey a la camisa.
                    final escalaCapa = switch (nivel) {
                      1 => 0.94,
                      2 => 0.99,
                      3 => 1.03,
                      _ => 1.05,
                    };
                    final region = composicion.regionPara(
                      p.categoria,
                      pose,
                      escala: escalaCapa,
                    );
                    capas.add(
                      Positioned(
                        left: region.izquierda * ancho,
                        top: region.arriba * alto,
                        width: region.ancho * ancho,
                        height: region.alto * alto,
                        child: PrendaVestida(
                          key: ValueKey('prenda-${p.id}-${_modoVista.name}'),
                          ruta: p.fotoPath ?? p.thumbPath,
                          categoria: p.categoria,
                          colorHex: p.colorPrincipal,
                          material: p.material,
                          nivelCapa: nivel,
                          modo: _modoVista,
                        ),
                      ),
                    );
                  }
                  if (prendaOnlineRuta != null && categoriaOnline != null) {
                    final region = composicion.regionPara(
                      categoriaOnline,
                      pose,
                      escala: escalaOnline ?? 1,
                    );
                    capas.add(
                      Positioned(
                        left: region.izquierda * ancho,
                        top: region.arriba * alto,
                        width: region.ancho * ancho,
                        height: region.alto * alto,
                        child: PrendaVestida(
                          key: const ValueKey('prenda-online'),
                          ruta: prendaOnlineRuta,
                          categoria: categoriaOnline,
                          colorHex: '#8E95A2',
                          nivelCapa: categoriaOnline == Categoria.pantalones
                              ? 1
                              : 3,
                          modo: _modoVista,
                        ),
                      ),
                    );
                  }
                }

                return Stack(
                  fit: StackFit.expand,
                  children: capas,
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: 14,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                '$etiqueta $pie',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _bannerEstimacion(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppTheme.champagne.withValues(alpha: oscuro ? 0.12 : 0.18),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.champagne.withValues(alpha: 0.4)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppTheme.champagneOscuro),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Las medidas y el ajuste son ESTIMACIONES, nunca 100% '
              'precisas. Para un resultado fiable, introduce tus medidas '
              'reales en Mi avatar.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tarjetaSinFoto(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Sube una foto de tu cuerpo',
                style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 4),
            const Text(
              'Para probarte de verdad necesito tu foto (frontal, de cuerpo '
              'entero). Se queda solo en tu dispositivo.',
              style: TextStyle(fontSize: 12.5),
            ),
            const SizedBox(height: 10),
            FilledButton.tonalIcon(
              onPressed: () async {
                await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AvatarScreen()),
                );
                if (mounted) ref.invalidate(avatarProvider);
              },
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('Ir a Mi avatar'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaAjuste(BuildContext context, ResultadoAjuste ajuste) {
    final color = _colorAjuste(ajuste.nivel);
    final icono = switch (ajuste.nivel) {
      NivelAjuste.muyAjustada => Icons.compress,
      NivelAjuste.ajustada => Icons.checkroom,
      NivelAjuste.bien => Icons.check_circle_outline,
      NivelAjuste.holgada => Icons.open_in_full,
      NivelAjuste.muyGrande => Icons.expand,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icono, color: color),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    ajuste.titulo,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: color,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(ajuste.descripcion, style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                Chip(
                  label: Text(
                    ajuste.origenPrenda.etiqueta,
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    'Talla recomendada: ${ajuste.tallaRecomendada ?? '—'}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
                Chip(
                  label: Text(
                    'Confianza ${(ajuste.confianza * 100).round()}%',
                    style: const TextStyle(fontSize: 11),
                  ),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 4),
            const Text(
              'Estimación orientativa, no una garantía: consulta la tabla '
              'de la marca cuando puedas.',
              style: TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorAjuste(NivelAjuste nivel) => switch (nivel) {
        NivelAjuste.muyAjustada => const Color(0xFFE05B4D),
        NivelAjuste.ajustada => const Color(0xFFD9A13B),
        NivelAjuste.bien => const Color(0xFF00D2B4),
        NivelAjuste.holgada => const Color(0xFFD9A13B),
        NivelAjuste.muyGrande => const Color(0xFFE05B4D),
      };
}


