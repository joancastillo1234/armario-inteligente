import 'dart:math' as math;

import 'package:flutter/services.dart' show FilteringTextInputFormatter;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/colores.dart';
import '../../providers/app_providers.dart';

/// Círculo redondo de color reutilizable.
class CirculoColor extends StatelessWidget {
  const CirculoColor({
    super.key,
    required this.color,
    this.tamano = 32,
    this.seleccionado = false,
  });

  final Color color;
  final double tamano;
  final bool seleccionado;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: tamano,
      height: tamano,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: seleccionado
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outline.withValues(alpha: 0.5),
          width: seleccionado ? 2.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 2,
            offset: const Offset(0, 1),
          ),
        ],
      ),
    );
  }
}

/// Selector cromático completo: rueda de tono de 360°, cuadrado de
/// saturación y luminosidad, entrada HEX y RGB, lectura HSL, vista previa
/// inmediata, colores recientes y recuperación del color anterior.
///
/// Selección continua: cualquier color reproducible en pantalla. El
/// formato que guarda la aplicación sigue siendo '#RRGGBB'.
class DialogoPaleta extends ConsumerStatefulWidget {
  const DialogoPaleta({
    super.key,
    required this.colorInicial,
    this.titulo = 'Elige un color',
  });

  /// Color con el que arranca el selector (el color actual de la prenda).
  final Color colorInicial;

  final String titulo;

  @override
  ConsumerState<DialogoPaleta> createState() => _DialogoPaletaState();
}

class _DialogoPaletaState extends ConsumerState<DialogoPaleta> {
  late Color _color;
  late final TextEditingController _hex;
  late final TextEditingController _r;
  late final TextEditingController _g;
  late final TextEditingController _b;

  final _focoHex = FocusNode();
  final _focoR = FocusNode();
  final _focoG = FocusNode();
  final _focoB = FocusNode();

  String? _errorHex;
  String? _errorRgb;

  /// Lado real en píxeles de la rueda y del cuadro (son cuadrados 1:1);
  /// lo mide el LayoutBuilder para que los gestos se mapeen con precisión.
  double _ladoRueda = 160;

  @override
  void initState() {
    super.initState();
    _color = widget.colorInicial;
    _hex = TextEditingController(text: hexDeColor(_color));
    final (r, g, b) = rgbDeColor(_color);
    _r = TextEditingController(text: '$r');
    _g = TextEditingController(text: '$g');
    _b = TextEditingController(text: '$b');
  }

  @override
  void dispose() {
    _hex.dispose();
    _r.dispose();
    _g.dispose();
    _b.dispose();
    _focoHex.dispose();
    _focoR.dispose();
    _focoG.dispose();
    _focoB.dispose();
    super.dispose();
  }

  // ---------------------------- Motor de color -----------------------------

  /// Aplica un color nuevo a todo el diálogo. Los campos de texto solo se
  /// reescriben si no están en edición (para no pisar al usuario).
  void _aplicar(Color c) {
    setState(() {
      _color = c;
      _errorHex = null;
      _errorRgb = null;
    });
    final (r, g, b) = rgbDeColor(c);
    _actualizarSiNoEnfocado(_hex, hexDeColor(c), _focoHex);
    _actualizarSiNoEnfocado(_r, '$r', _focoR);
    _actualizarSiNoEnfocado(_g, '$g', _focoG);
    _actualizarSiNoEnfocado(_b, '$b', _focoB);
  }

  void _actualizarSiNoEnfocado(
      TextEditingController controlador, String texto, FocusNode foco) {
    if (foco.hasFocus) return;
    if (controlador.text == texto) return;
    controlador.text = texto;
  }

  void _desdeHex(String texto) {
    final normalizado = hexNormalizado(texto);
    if (normalizado == null) {
      setState(() => _errorHex = 'HEX inválido. Usa 6 dígitos, ej. 1A2B3C');
      return;
    }
    _aplicar(colorDeHex(normalizado));
  }

  void _desdeRgb() {
    final r = int.tryParse(_r.text.trim());
    final g = int.tryParse(_g.text.trim());
    final b = int.tryParse(_b.text.trim());
    if (r == null || g == null || b == null ||
        r < 0 || r > 255 || g < 0 || g > 255 || b < 0 || b > 255) {
      setState(() => _errorRgb = 'Valores de 0 a 255');
      return;
    }
    _aplicar(colorDeRgb(r, g, b));
  }

  (double, double, double) get _hsl => hslDeColor(_color);
  HSVColor get _hsv => HSVColor.fromColor(_color);

  void _cambiarTono(double h) => _aplicar(colorDeHsl(h, _hsl.$2, _hsl.$3));
  void _cambiarSaturacion(double s) => _aplicar(colorDeHsl(_hsl.$1, s, _hsl.$3));
  void _cambiarLuminosidad(double l) => _aplicar(colorDeHsl(_hsl.$1, _hsl.$2, l));

  void _desdeCuadroSV(double s, double v) {
    final nuevo = _hsv.withSaturation(s).withValue(v).toColor();
    _aplicar(nuevo);
  }

  // ------------------------------ Build ------------------------------------

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    final anchuraContenido = ancho > 500 ? 420.0 : ancho * 0.92 - 24;
    final recientes = ref.watch(coloresRecientesProvider).value ?? const <Color>[];

    return AlertDialog(
      title: Text(widget.titulo),
      contentPadding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      content: SizedBox(
        width: anchuraContenido,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _vistaPrevia(),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _ruedaTono()),
                  const SizedBox(width: 12),
                  Expanded(child: _cuadroSV()),
                ],
              ),
              const SizedBox(height: 12),
              _sliderHSL(),
              const SizedBox(height: 10),
              _entradaHex(),
              const SizedBox(height: 8),
              _entradaRgb(),
              const SizedBox(height: 14),
              if (recientes.isNotEmpty) ...[
                Text('Recientes',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final c in recientes)
                      GestureDetector(
                        onTap: () => _aplicar(c),
                        child: CirculoColor(color: c, tamano: 30),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
              const SizedBox(height: 4),
            ],
          ),
        ),
      ),
      actions: [
        TextButton.icon(
          onPressed: () => _aplicar(widget.colorInicial),
          icon: const Icon(Icons.undo, size: 18),
          label: const Text('Anterior'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () {
            ref.read(coloresRecientesProvider.notifier).anadir(_color);
            Navigator.of(context).pop(_color);
          },
          child: const Text('Usar color'),
        ),
      ],
    );
  }

  /// Muestra grande del color actual, con su HEX y texto en contraste.
  Widget _vistaPrevia() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Theme.of(context).colorScheme.outline.withValues(alpha: 0.4),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        'Color seleccionado  ·  ${hexDeColor(_color)}',
        style: TextStyle(
          color: textoContraste(_color),
          fontWeight: FontWeight.w700,
          fontSize: 14,
        ),
      ),
    );
  }

  /// Rueda de tono de 360°: el ángulo alrededor del círculo ES el tono.
  Widget _ruedaTono() {
    return AspectRatio(
      aspectRatio: 1,
      child: LayoutBuilder(
        builder: (context, constraints) {
          _ladoRueda = constraints.maxWidth;
          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            onPanDown: (d) => _tonoDesdePosicion(d.localPosition),
            onPanUpdate: (d) => _tonoDesdePosicion(d.localPosition),
            child: CustomPaint(
              painter: _RuedaTonoPainter(tono: _hsl.$1),
            ),
          );
        },
      ),
    );
  }

  void _tonoDesdePosicion(Offset pos) {
    final lado = _ladoRueda;
    final c = Offset(lado / 2, lado / 2);
    final dx = pos.dx - c.dx;
    final dy = pos.dy - c.dy;
    final radio = math.sqrt(dx * dx + dy * dy);
    final radioExterno = lado / 2;
    final radioInterno = radioExterno - _RuedaTonoPainter.anchoRueda - 4;
    // Solo reacciona si el gesto está en la banda de la rueda (el centro
    // no es de la rueda).
    if (radio < radioInterno - 6) return;
    if (radio > radioExterno + 6) return;
    final angulo =
        (math.atan2(dy, dx) * 180 / math.pi + 90 + 360) % 360;
    _cambiarTono(angulo);
  }

  /// Cuadrado de saturación (horizontal) y luminosidad HSV (vertical).
  Widget _cuadroSV() {
    return AspectRatio(
      aspectRatio: 1,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanDown: (d) => _svDesdePosicion(d.localPosition),
        onPanUpdate: (d) => _svDesdePosicion(d.localPosition),
        child: CustomPaint(
          painter: _CuadroSVPainter(
            tono: _hsl.$1,
            saturacion: _hsv.saturation,
            valor: _hsv.value,
          ),
        ),
      ),
    );
  }

  void _svDesdePosicion(Offset pos) {
    final lado = _ladoRueda;
    final s = (pos.dx / lado).clamp(0.0, 1.0);
    final v = 1 - (pos.dy / lado).clamp(0.0, 1.0);
    _desdeCuadroSV(s, v);
  }

  /// Deslizadores H, S y L con lectura numérica.
  Widget _sliderHSL() {
    final (h, s, l) = _hsl;
    return Column(
      children: [
        _slider(
          etiqueta: 'Tono (H): ${h.round()}°',
          valor: h,
          max: 360,
          activo: HSVColor.fromAHSV(1, h, 1, 1).toColor(),
          onChanged: _cambiarTono,
        ),
        _slider(
          etiqueta: 'Saturación (S): ${(s * 100).round()}%',
          valor: s,
          max: 1,
          activo: colorDeHsl(h, s, 0.5),
          onChanged: _cambiarSaturacion,
        ),
        _slider(
          etiqueta: 'Luminosidad (L): ${(l * 100).round()}%',
          valor: l,
          max: 1,
          activo: colorDeHsl(h, s, l),
          onChanged: _cambiarLuminosidad,
        ),
      ],
    );
  }

  Widget _slider({
    required String etiqueta,
    required double valor,
    required double max,
    required Color activo,
    required ValueChanged<double> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 128,
          child: Text(
            etiqueta,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 8,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
            ),
            child: Slider(
              value: valor,
              max: max,
              activeColor: activo,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _entradaHex() {
    return Row(
      children: [
        SizedBox(
          width: 128,
          child: Text('HEX',
              style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          child: TextField(
            controller: _hex,
            focusNode: _focoHex,
            keyboardType: TextInputType.text,
            decoration: InputDecoration(
              isDense: true,
              prefixText: '# ',
              counterText: '',
              errorText: _errorHex,
            ),
            maxLength: 7,
            onChanged: _desdeHex,
          ),
        ),
      ],
    );
  }

  Widget _entradaRgb() {
    return Row(
      children: [
        SizedBox(
          width: 128,
          child: Text('RGB (0-255)',
              style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          child: _campoRgb(_r, 'R', _focoR),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _campoRgb(_g, 'G', _focoG),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: _campoRgb(_b, 'B', _focoB),
        ),
      ],
    );
  }

  Widget _campoRgb(
      TextEditingController controlador, String etiqueta, FocusNode foco) {
    return TextField(
      controller: controlador,
      focusNode: foco,
      textAlign: TextAlign.center,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: etiqueta,
        isDense: true,
        counterText: '',
        errorText: _errorRgb,
      ),
      maxLength: 3,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      onChanged: (_) => _desdeRgb(),
    );
  }
}

// ---------------------------------------------------------------------------
// Pintores
// ---------------------------------------------------------------------------

/// Rueda de tono: 360 sectores alrededor de un anillo, con el marcador en
/// el tono actual.
class _RuedaTonoPainter extends CustomPainter {
  const _RuedaTonoPainter({required this.tono});

  final double tono;

  static const double anchoRueda = 24;

  @override
  void paint(Canvas canvas, Size size) {
    final centro = Offset(size.width / 2, size.height / 2);
    final radio = size.shortestSide / 2 - anchoRueda / 2 - 1;

    final arco = Rect.fromCircle(center: centro, radius: radio);
    final pintura = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = anchoRueda;

    // Un sector por grado, con solape de 1.5° para no dejar huecos.
    for (int grados = 0; grados < 360; grados++) {
      pintura.color = HSVColor.fromAHSV(1, grados.toDouble(), 1, 1).toColor();
      canvas.drawArc(
        arco,
        (grados - 0.75 - 90) * math.pi / 180,
        1.5 * math.pi / 180,
        false,
        pintura,
      );
    }

    // Marcador del tono actual (0° arriba, sentido horario).
    final a = (tono - 90) * math.pi / 180;
    final pos = Offset(
      centro.dx + radio * math.cos(a),
      centro.dy + radio * math.sin(a),
    );
    final colorActual =
        HSVColor.fromAHSV(1, tono, 1, 1).toColor();
    canvas.drawCircle(
      pos,
      anchoRueda / 2 - 1,
      Paint()
        ..color = colorActual
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      pos,
      anchoRueda / 2 - 1,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(_RuedaTonoPainter oldDelegate) =>
      oldDelegate.tono != tono;
}

/// Cuadrado de saturación (eje horizontal) y luminosidad HSV (eje
/// vertical) para el tono actual, con marcador de posición.
class _CuadroSVPainter extends CustomPainter {
  const _CuadroSVPainter({
    required this.tono,
    required this.saturacion,
    required this.valor,
  });

  final double tono;
  final double saturacion;
  final double valor;

  @override
  void paint(Canvas canvas, Size size) {
    final recto = Offset.zero & size;
    final radio = Radius.circular(10);

    // Color base del tono actual a máxima saturación y valor.
    final base = HSVColor.fromAHSV(1, tono, 1, 1).toColor();
    canvas.drawRRect(
      RRect.fromRectAndRadius(recto, radio),
      Paint()..color = base,
    );
    // Blanco a la izquierda (menos saturación).
    canvas.drawRRect(
      RRect.fromRectAndRadius(recto, radio),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Color(0x00FFFFFF)],
        ).createShader(recto),
    );
    // Negro abajo (menos valor/luminosidad).
    canvas.drawRRect(
      RRect.fromRectAndRadius(recto, radio),
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Colors.black],
        ).createShader(recto),
    );

    // Marcador.
    final pos = Offset(saturacion * size.width, (1 - valor) * size.height);
    canvas.drawCircle(pos, 8, Paint()..color = Colors.white);
    canvas.drawCircle(
      pos,
      8,
      Paint()
        ..color = Colors.black54
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(_CuadroSVPainter oldDelegate) =>
      oldDelegate.tono != tono ||
      oldDelegate.saturacion != saturacion ||
      oldDelegate.valor != valor;
}
