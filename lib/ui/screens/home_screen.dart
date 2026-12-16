import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/colores.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../widgets/seccion_outfit_diario.dart';
import 'importar_screen.dart';
import 'item_form_screen.dart';
import 'rotacion_screen.dart';

/// Pantalla principal: saludo personal, meteorología del día y outfit
/// recomendado como pieza hero, con un resumen visual del armario.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, this.alCambiarPestana});

  /// Permite a los accesos rápidos cambiar la pestaña activa del shell.
  final void Function(int indice)? alCambiarPestana;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prevision = ref.watch(previsionProvider);
    final esquema = Theme.of(context).colorScheme;

    // En pantallas anchas el contenido se centra en una columna editorial
    // en lugar de estirarse de lado a lado.
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: context.tokens.anchoContenido),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _cabecera(context, ref),
            const SizedBox(height: 14),
            // Sin conexión o sin ubicación: aviso compacto; si hay datos, la
            // meteorología vive integrada en el chip del hero del outfit.
            if (prevision.hasError ||
                (prevision.hasValue && prevision.value?.datos == null))
              _tarjetaErrorMeteo(
                ref,
                mensaje: prevision.hasError ? null : prevision.value?.error,
              ),
            const SizedBox(height: 12),
            const SeccionOutfitDiario(compacta: true),
            const SizedBox(height: 20),
            _fichaEstadisticas(context, ref, esquema),
            const SizedBox(height: 16),
            Text(
              'Accesos rápidos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              childAspectRatio: 0.86,
              children: [
                _acceso(
                  context,
                  Icons.add_a_photo_outlined,
                  'Añadir prenda',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const ImportarScreen()),
                  ),
                ),
                _acceso(
                  context,
                  Icons.checkroom_outlined,
                  'Mis conjuntos',
                  () => alCambiarPestana?.call(2),
                ),
                _acceso(
                  context,
                  Icons.calendar_month_outlined,
                  'Calendario',
                  () => alCambiarPestana?.call(3),
                ),
                _acceso(
                  context,
                  Icons.donut_small_outlined,
                  'Estadísticas',
                  () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const RotacionScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _anadidasRecientemente(context, ref),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  // ------------------------------ Cabecera ----------------------------------

  /// Marca, saludo personal y fecha de hoy sobre una tarjeta pizarra con
  /// acento melocotón, como la cabecera editorial de la referencia.
  Widget _cabecera(BuildContext context, WidgetRef ref) {
    final ahora = DateTime.now();
    final fecha = DateFormat('EEEE d \'de\' MMMM', 'es').format(ahora);
    final esquema = Theme.of(context).colorScheme;
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final sesion = ref.watch(sesionProvider);
    final estiloSaludo = Theme.of(context).textTheme.headlineLarge?.copyWith(
          fontFamily: 'Outfit',
          fontWeight: FontWeight.w800,
          color: esquema.onSurface,
        );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
      decoration: BoxDecoration(
        color: oscuro ? AppTheme.superficie : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: oscuro ? AppTheme.borde : const Color(0xFFE6E0D6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: AppTheme.melocoton,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.checkroom,
                  size: 18,
                  color: Color(0xFF1A1512),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'TEVISTO',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontFamily: 'Outfit',
                      letterSpacing: 3.4,
                      fontWeight: FontWeight.w800,
                      color: esquema.onSurface,
                    ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(Icons.settings_outlined, size: 20),
                onPressed: () => alCambiarPestana?.call(4),
                tooltip: 'Ajustes',
              ),
            ],
          ),
          const SizedBox(height: 18),
          // Saludo personalizado: SIEMPRE sale del perfil de la sesión
          // vigente. Mientras carga se muestra solo un indicador discreto
          // (nunca el nombre de una sesión anterior); sin sesión o sin
          // nombre, el saludo es «Hola».
          sesion.when(
            loading: () => SizedBox(
              key: const Key('saludo-cargando'),
              height: 36,
              child: Align(
                alignment: Alignment.centerLeft,
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: esquema.primary,
                  ),
                ),
              ),
            ),
            error: (_, _) => Text(
              'Hola',
              key: const Key('saludo-home'),
              style: estiloSaludo,
            ),
            data: (estado) => Text(
              estado.saludo,
              key: const Key('saludo-home'),
              style: estiloSaludo,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Tu armario, más inteligente que nunca.',
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: esquema.onSurfaceVariant),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: esquema.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  fecha[0].toUpperCase() + fecha.substring(1),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: esquema.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------- Estadísticas --------------------------------

  /// Resumen visual del armario: tres fichas separadas como en la
  /// referencia (prendas, colores distintos y uso real).
  Widget _fichaEstadisticas(
    BuildContext context,
    WidgetRef ref,
    ColorScheme esquema,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Resumen de tu armario',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        ref
            .watch(estadisticasInicioProvider)
            .when(
              loading: () => const SizedBox(
                height: 90,
                child: Center(
                  child: SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              error: (_, _) => Text(
                'Abre el armario para ver el detalle.',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              data: (e) {
                if (e.total == 0) {
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        'Aún no tienes prendas: añade la primera con una foto.',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                  );
                }
                return Row(
                  children: [
                    _ficha(
                      context,
                      '${e.total}',
                      'Prendas',
                      Icons.checkroom,
                      esquema,
                    ),
                    const SizedBox(width: 10),
                    _ficha(
                      context,
                      '${e.colores}',
                      'Colores',
                      Icons.palette_outlined,
                      esquema,
                    ),
                    const SizedBox(width: 10),
                    _ficha(
                      context,
                      '${(e.porcentajeUso * 100).round()}%',
                      'Uso',
                      Icons.star,
                      esquema,
                    ),
                  ],
                );
              },
            ),
      ],
    );
  }

  Widget _ficha(
    BuildContext context,
    String cifra,
    String texto,
    IconData icono,
    ColorScheme esquema,
  ) {
    return Expanded(
      child: Card(
        child: InkWell(
          onTap: () => alCambiarPestana?.call(1),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Icon(icono, size: 24, color: esquema.primary),
                const SizedBox(height: 8),
                Text(
                  cifra,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  texto,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: esquema.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Últimas prendas añadidas, en una fila horizontal.
  Widget _anadidasRecientemente(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Añadidas recientemente',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => alCambiarPestana?.call(1),
              child: const Text('Ver todas', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ref
            .watch(prendasRecientesProvider)
            .when(
              loading: () => const SizedBox(height: 130),
              error: (_, _) => const SizedBox.shrink(),
              data: (todas) {
                final recientes = todas.take(10).toList();
                if (recientes.isEmpty) return const SizedBox.shrink();
                return SizedBox(
                  height: 140,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: recientes.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 10),
                    itemBuilder: (context, i) {
                      final p = recientes[i];
                      final ruta = p.thumbPath ?? p.fotoPath;
                      return GestureDetector(
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ItemFormScreen(prendaId: p.id),
                          ),
                        ),
                        child: Container(
                          width: 108,
                          decoration: BoxDecoration(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLow,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: Theme.of(context).colorScheme.outline
                                  .withValues(alpha: 0.25),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(16),
                                  ),
                                  child: ruta != null
                                      ? Image.file(
                                          File(ruta),
                                          fit: BoxFit.cover,
                                          cacheWidth: 260,
                                          errorBuilder: (_, _, _) => Icon(
                                            Icons.checkroom,
                                            color: colorDeHex(p.colorPrincipal),
                                          ),
                                        )
                                      : Icon(
                                          Icons.checkroom,
                                          color: colorDeHex(p.colorPrincipal),
                                        ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.all(6),
                                child: Text(
                                  p.nombre,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
      ],
    );
  }

  // ----------------------------- METEOROLOGÍA ------------------------------

  Widget _tarjetaErrorMeteo(WidgetRef ref, {String? mensaje}) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.cloud_off_outlined),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Meteorología no disponible',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              mensaje ??
                  'No se pudo obtener la previsión. Comprueba tu conexión.',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: () => ref.read(previsionProvider.notifier).refrescar(),
              icon: const Icon(Icons.refresh),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------- ACCESOS -----------------------------------

  Widget _acceso(
    BuildContext context,
    IconData icono,
    String titulo,
    VoidCallback onTap,
  ) {
    final esquema = Theme.of(context).colorScheme;
    final radio = BorderRadius.circular(18);
    return Material(
      color: esquema.surfaceContainerHighest.withValues(alpha: 0.36),
      borderRadius: radio,
      child: InkWell(
        onTap: onTap,
        borderRadius: radio,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.champagne.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.champagne.withValues(alpha: 0.28),
                  ),
                ),
                child: Icon(icono, size: 19, color: AppTheme.champagne),
              ),
              const SizedBox(height: 7),
              Text(
                titulo,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  height: 1.18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
