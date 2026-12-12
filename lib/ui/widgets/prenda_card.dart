import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';

/// Tarjeta visual de una prenda para la cuadrícula del armario y las
/// listas.
///
/// Diseño tipo revista: fotografía a sangre completa, degradado inferior
/// con el nombre sobre la imagen, pastilla de disponibilidad y punto de
/// color principal.
class PrendaCard extends StatelessWidget {
  const PrendaCard({
    super.key,
    required this.prenda,
    this.onTap,
    this.onLongPress,
  });

  final Prenda prenda;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.radioTarjetaGrande)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _imagen(context),
            // Degradado para que el texto respire sobre la foto.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: const [0.55, 0.78, 1.0],
                    colors: [
                      Colors.transparent,
                      Colors.black.withValues(alpha: 0.25),
                      Colors.black.withValues(alpha: 0.65),
                    ],
                  ),
                ),
              ),
            ),
            // Pastilla de disponibilidad.
            if (prenda.disponibilidad != Disponibilidad.disponible)
              Positioned(
                top: 8,
                left: 8,
                child: _pastilla(context),
              ),
            // Punto del color principal y marcador de favorita.
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                children: [
                  if (prenda.favorita)
                    Container(
                      margin: const EdgeInsets.only(right: 4),
                      padding: const EdgeInsets.all(3),
                      decoration: const BoxDecoration(
                        color: AppTheme.champagne,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite,
                          size: 10, color: Color(0xFF2A1B08)),
                    ),
                  Container(
                    width: 14,
                    height: 14,
                    decoration: BoxDecoration(
                      color: colorDeHex(prenda.colorPrincipal),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 1.5),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.3),
                          blurRadius: 3,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Nombre y categoría sobre el degradado.
            Positioned(
              left: 10,
              right: 10,
              bottom: 9,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    prenda.nombre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                      height: 1.15,
                      shadows: [
                        Shadow(color: Colors.black54, blurRadius: 4),
                      ],
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    prenda.subcategoria.isEmpty
                        ? prenda.categoria.etiqueta
                        : '${prenda.categoria.etiqueta} · ${prenda.subcategoria}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 11,
                      height: 1.15,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _pastilla(BuildContext context) {
    final (color, texto, icono) = switch (prenda.disponibilidad) {
      Disponibilidad.enUso => (
          const Color(0xFF7B5800),
          'En uso',
          Icons.accessibility_new
        ),
      Disponibilidad.lavandose => (
          const Color(0xFF005B8F),
          'Lavándose',
          Icons.local_laundry_service
        ),
      Disponibilidad.noDisponible => (
          const Color(0xFF8C1D18),
          'No disponible',
          Icons.block
        ),
      Disponibilidad.disponible => (Colors.transparent, '', Icons.check),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icono, size: 11, color: Colors.white),
          const SizedBox(width: 3),
          Text(
            texto,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagen(BuildContext context) {
    final ruta = prenda.thumbPath ?? prenda.fotoPath;
    final colorFondo =
        colorDeHex(prenda.colorPrincipal).withValues(alpha: 0.18);

    if (ruta != null) {
      return Image.file(
        File(ruta),
        fit: BoxFit.cover,
        cacheWidth: 400,
        errorBuilder: (_, _, _) => _marcador(colorFondo),
      );
    }
    return _marcador(colorFondo);
  }

  Widget _marcador(Color fondo) {
    final color = colorDeHex(prenda.colorPrincipal);
    return Container(
      color: fondo,
      alignment: Alignment.center,
      child: Icon(
        _iconoCategoria(prenda.categoria),
        size: 42,
        color: color,
      ),
    );
  }

  IconData _iconoCategoria(Categoria c) => switch (c) {
        Categoria.camisetas => Icons.checkroom,
        Categoria.camisas => Icons.checkroom,
        Categoria.polos => Icons.checkroom,
        Categoria.jerseys => Icons.dry_cleaning,
        Categoria.sudaderas => Icons.dry_cleaning,
        Categoria.chaquetas => Icons.dry_cleaning,
        Categoria.abrigos => Icons.dry_cleaning,
        Categoria.pantalones => Icons.checkroom,
        Categoria.bermudas => Icons.checkroom,
        Categoria.ropaDeportiva => Icons.sports_handball,
        Categoria.calzado => Icons.hiking,
        Categoria.relojes => Icons.watch,
        Categoria.cinturones => Icons.workspaces,
        Categoria.sombreros => Icons.sailing,
        Categoria.gorras => Icons.sports_baseball,
        Categoria.bufandas => Icons.sailing,
        Categoria.guantes => Icons.back_hand,
        Categoria.gafas => Icons.visibility,
        Categoria.otrosComplementos => Icons.auto_awesome,
      };
}
