import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';
import '../../domain/outfit/capas.dart';
import '../../domain/outfit/motor_outfits.dart';
import '../screens/probador_screen.dart';
import 'dialogo_paleta.dart';

/// Tarjeta de outfit al estilo de la referencia premium: banda con
/// degradado cálido de champagne, fotografías grandes de las prendas
/// protagonistas y detalles discretos debajo.
class TarjetaOutfit extends StatelessWidget {
  const TarjetaOutfit({
    super.key,
    required this.porRol,
    this.explicaciones = const [],
    this.pie,
    this.titulo,
    this.subtitulo,
    this.chip,
    this.etiquetaEstilo,
    this.porcentajeEstilo,
    this.pendientes = const [],
    this.mostrarProbador = false,
  });

  final Map<Rol, List<Prenda>> porRol;
  final List<String> explicaciones;
  final String? pie;

  /// Título hero opcional (p. ej. «Perfecto para hoy») y subtítulo.
  final String? titulo;
  final String? subtitulo;

  /// Chip a la derecha del título (p. ej. meteorología: «18° · Soleado»).
  final String? chip;

  /// Etiqueta de estilo opcional (p. ej. «Estilo urbano»).
  final String? etiquetaEstilo;

  /// Porcentaje del estilo (p. ej. «92 %»).
  final String? porcentajeEstilo;

  /// Requisitos de sastrería que el conjunto no cumple. Si hay alguno, la
  /// tarjeta se presenta como incompleta en lugar de fingir un look cerrado.
  final List<RequisitoPendiente> pendientes;

  /// Muestra el botón «Probar en mi cuerpo» que abre el PROBADOR con este
  /// conjunto superpuesto sobre la foto del usuario.
  final bool mostrarProbador;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final oscuro = Theme.of(context).brightness == Brightness.dark;

    // Orden visual compartido con el motor: sombrero/gorra → abrigo →
    // americana/chaqueta → cárdigan → jersey → camisa → pantalón → zapatos →
    // cinturón → reloj.
    final visual = ordenVisualOutfit(porRol);
    final principales = visual
        .where((p) =>
            p.categoria != Categoria.cinturones &&
            p.categoria != Categoria.relojes)
        .toList();
    final accesorios = visual
        .where((p) =>
            p.categoria == Categoria.cinturones ||
            p.categoria == Categoria.relojes)
        .toList();

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radioTarjetaGrande),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: oscuro
              ? const [Color(0xFF1E2026), Color(0xFF14161A)]
              : const [Color(0xFFFFFFFF), Color(0xFFF6F2EC)],
        ),
        border: Border.all(
          color: oscuro
              ? AppTheme.borde
              : Colors.black.withValues(alpha: 0.06),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cabecera hero opcional.
            if (titulo != null) ...[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          titulo!,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        if (subtitulo != null)
                          Text(
                            subtitulo!,
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                    color: esquema.onSurfaceVariant),
                          ),
                      ],
                    ),
                  ),
                  if (chip != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: oscuro
                            ? AppTheme.chipInactivo
                            : const Color(0xFFF1EDE6),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: oscuro
                              ? AppTheme.borde
                              : Colors.black.withValues(alpha: 0.06),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.wb_sunny,
                              size: 14,
                              color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 6),
                          Text(
                            chip!,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            // Fotografías protagonistas en fila.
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
                                right: i < visibles.length - 1 ? 10 : 0),
                            child: _foto(visibles[i], tokens),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            // Prendas con punto de color (discreto).
            if (principales.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final prenda in principales)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: oscuro
                            ? AppTheme.chipInactivo
                            : const Color(0xFFF1EDE6),
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: oscuro
                              ? AppTheme.borde
                              : Colors.black.withValues(alpha: 0.05),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CirculoColor(
                              color: colorDeHex(prenda.colorPrincipal),
                              tamano: 9),
                          const SizedBox(width: 6),
                          Text(
                            prenda.nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            if (accesorios.isNotEmpty) ...[
              const SizedBox(height: 8),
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
            // Etiqueta de estilo con porcentaje (referencia: «Estilo urbano 92 %»).
            if (etiquetaEstilo != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      etiquetaEstilo!,
                      style: TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: esquema.onSurface,
                      ),
                    ),
                  ),
                  if (porcentajeEstilo != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppTheme.champagne.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.champagneOscuro
                              .withValues(alpha: 0.5),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.star,
                              size: 14, color: AppTheme.champagneOscuro),
                          const SizedBox(width: 4),
                          Text(
                            porcentajeEstilo!,
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                              color: AppTheme.champagneOscuro,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
            if (pendientes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: oscuro
                      ? AppTheme.superficieAlt
                      : const Color(0xFFF3E6D2),
                  borderRadius: BorderRadius.circular(tokens.radioCampo),
                  border: Border.all(
                    color: AppTheme.champagneOscuro.withValues(alpha: 0.45),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.error_outline,
                            size: 16, color: AppTheme.champagneOscuro),
                        const SizedBox(width: 6),
                        Text(
                          'Conjunto incompleto',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: esquema.onSurface,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    for (final pendiente in pendientes)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '· ${pendiente.mensaje}',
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
            if (explicaciones.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: (oscuro ? Colors.white : Colors.brown)
                      .withValues(alpha: 0.07),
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
            if (mostrarProbador) ...[
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProbadorScreen(porRol: porRol),
                    ),
                  ),
                  icon: const Icon(Icons.person_search_outlined, size: 19),
                  label: const Text('Probar en mi cuerpo'),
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

  /// Fotografía cubriendo su hueco con esquinas generosas.
  Widget _foto(Prenda prenda, AppTokens tokens) {
    final ruta = prenda.thumbPath ?? prenda.fotoPath;
    final color = colorDeHex(prenda.colorPrincipal);
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Stack(
        fit: StackFit.expand,
        children: [
          ruta != null
              ? Image.file(
                  File(ruta),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => _marcador(color),
                )
              : _marcador(color),
        ],
      ),
    );
  }

  Widget _marcador(Color color) {
    return Container(
      color: color.withValues(alpha: 0.18),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      child: Icon(
        Icons.checkroom,
        color: color,
        size: 34,
      ),
    );
  }
}
