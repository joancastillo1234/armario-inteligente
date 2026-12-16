import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../domain/avatar/medidas.dart';
import '../../domain/avatar/pose_foto.dart';

/// Muestra una FOTOGRAFÍA REAL del cuerpo del usuario como avatar 2D.
///
/// Opcionalmente dibuja guías de medidas (líneas horizontales en hombros,
/// pecho, cintura y cadera, y una vertical de altura) ancladas a la pose
/// detectada en ESA foto. Si no hay pose, no dibuja nada: nada de
/// siluetas inventadas sobre el cuerpo real.
class AvatarFotoView extends StatelessWidget {
  const AvatarFotoView({
    super.key,
    required this.ruta,
    this.pose,
    this.medidas,
    this.mostrarGuias = false,
    this.hijo,
  });

  final String ruta;
  final PoseFoto? pose;
  final MedidasCorporales? medidas;
  final bool mostrarGuias;
  final Widget? hijo;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.file(
            File(ruta),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const _SinFoto(),
          ),
          if (mostrarGuias && pose != null)
            CustomPaint(
              painter: _GuiasMedidasPainter(
                pose: pose!,
                medidas: medidas,
                color: AppTheme.champagne,
                colorTexto: Colors.white,
              ),
              child: const SizedBox.expand(),
            ),
          ?hijo,
        ],
      ),
    );
  }
}

class _SinFoto extends StatelessWidget {
  const _SinFoto();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.surfaceContainerHigh,
      alignment: Alignment.center,
      child: Icon(
        Icons.person_outline,
        size: 44,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}

/// Guías horizontales ancladas a puntos reales de la pose.
class _GuiasMedidasPainter extends CustomPainter {
  _GuiasMedidasPainter({
    required this.pose,
    required this.medidas,
    required this.color,
    required this.colorTexto,
  });

  final PoseFoto pose;
  final MedidasCorporales? medidas;
  final Color color;
  final Color colorTexto;

  @override
  void paint(Canvas canvas, Size size) {
    final linea = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..strokeWidth = 1.6;

    void guiaHorizontal(double? y, String etiqueta) {
      if (y == null || y < 0 || y > 1) return;
      final py = y * size.height;
      canvas.drawLine(Offset(8, py), Offset(size.width - 8, py), linea);
      final texto = TextPainter(
        text: TextSpan(
          text: etiqueta,
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            color: colorTexto,
            shadows: const [
              Shadow(blurRadius: 4, color: Colors.black54),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      texto.paint(canvas, Offset(10, py - texto.height - 2));
    }

    PuntoPose? medio(PuntoPose? a, PuntoPose? b) {
      if (a == null || b == null) return null;
      return PuntoPose((a.x + b.x) / 2, (a.y + b.y) / 2, 1);
    }

    final m = medidas;
    guiaHorizontal(pose.nariz?.y, 'Altura ${m?.altura.toStringAsFixed(0) ?? '—'} cm');
    guiaHorizontal(medio(pose.hombroIzq, pose.hombroDer)?.y,
        m?.hombros == null ? 'Hombros' : 'Hombros ${m?.hombros?.toStringAsFixed(0)}');
    // El pecho no se ve en la pose: se sitúa entre hombros y cadera.
    final yHombros = medio(pose.hombroIzq, pose.hombroDer)?.y;
    final yCadera = medio(pose.caderaIzq, pose.caderaDer)?.y;
    if (yHombros != null && yCadera != null) {
      guiaHorizontal(yHombros + (yCadera - yHombros) * 0.38,
          m?.pecho == null ? 'Pecho' : 'Pecho ${m?.pecho?.toStringAsFixed(0)}');
      guiaHorizontal(yCadera, m?.cintura == null ? 'Cintura' : 'Cintura ${m?.cintura?.toStringAsFixed(0)}');
    }
  }

  @override
  bool shouldRepaint(covariant _GuiasMedidasPainter old) =>
      old.pose != pose || old.medidas != medidas || old.color != color;
}
