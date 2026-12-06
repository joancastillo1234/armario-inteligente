import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/services/meteo_service.dart';

/// Tarjeta visual de la meteorología actual con la previsión de los
/// próximos días.
class TarjetaMeteo extends StatelessWidget {
  const TarjetaMeteo({
    super.key,
    required this.resultado,
    this.obsoleta = false,
    this.onActualizar,
  });

  final ResultadoMeteo resultado;
  final bool obsoleta;
  final VoidCallback? onActualizar;

  @override
  Widget build(BuildContext context) {
    final esquema = Theme.of(context).colorScheme;
    final formatoHora = DateFormat('HH:mm');
    final actualizado = DateFormat('dd/MM HH:mm').format(resultado.actualizado);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _icono(resultado.actual.codigo),
                  size: 28,
                  color: esquema.primary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resultado.lugar,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (onActualizar != null)
                  IconButton(
                    tooltip: 'Actualizar previsión',
                    onPressed: onActualizar,
                    icon: const Icon(Icons.refresh),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  '${resultado.actual.temperatura.toStringAsFixed(0)}°',
                  style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 52,
                      fontWeight: FontWeight.w400,
                      letterSpacing: -1.5,
                      height: 1),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        MeteoService.descripcionCodigo(resultado.actual.codigo),
                        style: const TextStyle(fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Sensación: ${resultado.actual.sensacion.toStringAsFixed(0)}°C',
                        style: TextStyle(
                            fontSize: 13, color: esquema.onSurfaceVariant),
                      ),
                      Text(
                        'Máx ${resultado.dias.firstOrNull?.tempMax.toStringAsFixed(0) ?? '—'}° · '
                        'Mín ${resultado.dias.firstOrNull?.tempMin.toStringAsFixed(0) ?? '—'}°',
                        style: TextStyle(
                            fontSize: 13, color: esquema.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _dato(Icons.water_drop_outlined,
                    '${resultado.dias.firstOrNull?.probLluvia ?? 0}% lluvia'),
                const SizedBox(width: 16),
                _dato(Icons.air, '${resultado.actual.viento.toStringAsFixed(0)} km/h'),
                const SizedBox(width: 16),
                _dato(Icons.opacity_outlined, '${resultado.actual.humedad}%'),
              ],
            ),
            if (obsoleta) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: esquema.errorContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.wifi_off,
                        size: 18, color: esquema.onErrorContainer),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Sin conexión: previsión guardada del $actualizado. '
                        'Pulsa actualizar al reconectar.',
                        style: TextStyle(
                            fontSize: 12, color: esquema.onErrorContainer),
                      ),
                    ),
                  ],
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Actualizada a las ${formatoHora.format(resultado.actualizado)}',
                  style:
                      TextStyle(fontSize: 11, color: esquema.onSurfaceVariant),
                ),
              ),
            const SizedBox(height: 12),
            if (resultado.dias.length > 1)
              Row(
                children: [
                  for (final dia in resultado.dias.skip(1).take(5))
                    Expanded(
                      child: Column(
                        children: [
                          Text(
                            DateFormat.E('es').format(dia.fecha),
                            style: TextStyle(
                                fontSize: 11,
                                color: esquema.onSurfaceVariant),
                          ),
                          Icon(_icono(dia.codigo), size: 20),
                          Text(
                            '${dia.tempMax.toStringAsFixed(0)}°',
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          Text(
                            '${dia.tempMin.toStringAsFixed(0)}°',
                            style: TextStyle(
                                fontSize: 11,
                                color: esquema.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _dato(IconData icono, String texto) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icono, size: 16),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(fontSize: 12)),
      ],
    );
  }

  IconData _icono(int codigo) => switch (codigo) {
        0 || 1 => Icons.wb_sunny_outlined,
        2 => Icons.wb_cloudy_outlined,
        3 => Icons.cloud,
        45 || 48 => Icons.foggy,
        51 || 53 || 55 || 56 || 57 => Icons.water_drop_outlined,
        61 || 63 || 65 || 66 || 67 => Icons.umbrella_outlined,
        71 || 73 || 75 || 77 || 85 || 86 => Icons.ac_unit,
        80 || 81 || 82 => Icons.umbrella_outlined,
        95 || 96 || 99 => Icons.flash_on_outlined,
        _ => Icons.cloud_outlined,
      };
}
