import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/outfit/prendas_similares.dart';

/// Sección «Prendas similares» para la ficha de una prenda.
///
/// Calcula y muestra prendas del armario que son parecidas a la prenda de
/// referencia (misma categoría, color parecido, estilo compatible) usando
/// exclusivamente el clasificador local y los atributos ya guardados.
/// Todo se ejecuta en el dispositivo: sin red, sin clave, sin coste.
class SeccionPrendasParecidas extends StatelessWidget {
  const SeccionPrendasParecidas({
    super.key,
    required this.referencia,
    required this.todasLasPrendas,
  });

  /// Prenda de referencia (la que está abierta en la ficha).
  final Prenda referencia;

  /// Todas las prendas del armario (incluida la referencia).
  final List<Prenda> todasLasPrendas;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final oscura = Theme.of(context).brightness == Brightness.dark;
    final similares = PrendasSimilares.calcular(
      referencia: referencia,
      candidatas: todasLasPrendas,
      limite: 6,
      umbral: 35,
    );

    if (similares.isEmpty) {
      return const SizedBox.shrink();
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.tokens.radioTarjetaGrande),
        side: BorderSide(
          color: (oscura ? Colors.white : Colors.black)
              .withValues(alpha: 0.08),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.stacked_line_chart,
                    size: 18, color: esquema.primary),
                const SizedBox(width: 8),
                Text(
                  'Prendas similares',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                Text(
                  '${similares.length}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: esquema.onSurfaceVariant,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              height: 150,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: similares.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, i) {
                  final p = similares[i].prenda;
                  final puntuacion = similares[i].puntos;
                  final ruta = p.thumbPath ?? p.fotoPath;
                  final colorFondo =
                      colorDeHex(p.colorPrincipal).withValues(alpha: 0.25);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ruta != null
                                ? Image.file(
                                    File(ruta),
                                    fit: BoxFit.cover,
                                    width: 110,
                                    height: 110,
                                    errorBuilder: (_, _, _) =>
                                        _marcador(colorFondo),
                                  )
                                : _marcador(colorFondo),
                            // Viñeta leve en los bordes.
                            Positioned.fill(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  gradient: RadialGradient(
                                    center: Alignment.center,
                                    radius: 1.15,
                                    colors: [
                                      Colors.transparent,
                                      Colors.transparent,
                                      Colors.black.withValues(alpha: 0.30),
                                    ],
                                    stops: const [0.55, 0.80, 1.0],
                                  ),
                                ),
                              ),
                            ),
                            // Badge de similitud.
                            Positioned(
                              top: 6,
                              right: 6,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 3),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$puntuacion%',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      SizedBox(
                        width: 110,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              p.nombre,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.w700,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              p.categoria.etiqueta,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 9,
                                color: esquema.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _marcador(Color fondo) {
    return Container(
      color: fondo,
      width: 110,
      height: 110,
      alignment: Alignment.center,
      child: Icon(Icons.checkroom,
          color: colorDeHex(referencia.colorPrincipal), size: 34),
    );
  }
}
