import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';
import 'dialogo_paleta.dart';

/// Tarjeta editorial de un outfit (sugerido o registrado).
///
/// Presentación de revista: fotografías grandes de las prendas
/// principales con el nombre sobre el degradado, accesorios en lista y
/// explicaciones del motor como pie editorial.
class TarjetaOutfit extends StatelessWidget {
  const TarjetaOutfit({
    super.key,
    required this.porRol,
    this.explicaciones = const [],
    this.pie,
  });

  final Map<Rol, List<Prenda>> porRol;
  final List<String> explicaciones;
  final String? pie;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final principales = [
      ...?porRol[Rol.parteSuperior],
      ...?porRol[Rol.parteInferior],
      ...?porRol[Rol.calzado],
      ...?porRol[Rol.abrigo],
    ];
    final accesorios = [
      ...?porRol[Rol.reloj],
      ...?porRol[Rol.cinturon],
      ...?porRol[Rol.complemento],
    ];

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fotografías editoriales de las prendas principales.
            LayoutBuilder(
              builder: (context, constraints) {
                final visibles = principales.take(4).toList();
                final alto = constraints.maxWidth > 600 ? 190.0 : 150.0;
                return SizedBox(
                  height: alto,
                  child: Row(
                    children: [
                      for (int i = 0; i < visibles.length; i++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                                right: i < visibles.length - 1 ? 8 : 0),
                            child: _fotoEditorial(visibles[i], tokens),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            // Nombres con punto de color: la lista de lo que lleva puesto.
            for (final prenda in principales)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    CirculoColor(
                        color: colorDeHex(prenda.colorPrincipal), tamano: 10),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        prenda.nombre,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    Text(
                      _rolDe(prenda),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: esquema.onSurfaceVariant),
                    ),
                  ],
                ),
              ),
            if (accesorios.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final prenda in accesorios)
                    Chip(
                      avatar: const Icon(Icons.star_border, size: 15),
                      label: Text(
                        '${prenda.categoria.etiqueta}: ${prenda.nombre}',
                        style: const TextStyle(fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ],
            if (explicaciones.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: esquema.surfaceContainerHighest.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(tokens.radioCampo),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final e in explicaciones)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 2),
                              child: Icon(Icons.info_outline,
                                  size: 13, color: esquema.onSurfaceVariant),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                e,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.35,
                                  color: esquema.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (pie != null) ...[
              const SizedBox(height: 8),
              Text(pie!,
                  style: TextStyle(
                      fontSize: 11, color: esquema.onSurfaceVariant)),
            ],
          ],
        ),
      ),
    );
  }

  String _rolDe(Prenda prenda) {
    final rol = prenda.categoria.rol;
    return switch (rol) {
      Rol.parteSuperior => 'Superior',
      Rol.parteInferior => 'Inferior',
      Rol.calzado => 'Calzado',
      Rol.abrigo => 'Abrigo',
      Rol.reloj => 'Reloj',
      Rol.cinturon => 'Cinturón',
      Rol.complemento => 'Complemento',
    };
  }

  /// Fotografía editorial: cubre el hueco y firma con el nombre en el
  /// degradado inferior.
  Widget _fotoEditorial(Prenda prenda, AppTokens tokens) {
    final ruta = prenda.thumbPath ?? prenda.fotoPath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(tokens.radioTarjeta),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ruta != null
              ? Image.file(
                  File(ruta),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _marcador(prenda, tokens),
                )
              : _marcador(prenda, tokens),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: const [0.62, 1.0],
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.45),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 8,
            right: 8,
            bottom: 7,
            child: Text(
              prenda.categoria.etiqueta,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marcador(Prenda prenda, AppTokens tokens) {
    final color = colorDeHex(prenda.colorPrincipal);
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Text(
        prenda.nombre,
        textAlign: TextAlign.center,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            fontSize: 11, color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}
