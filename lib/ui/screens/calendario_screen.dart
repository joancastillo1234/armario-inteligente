import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../data/repositories/outfit_repository.dart';
import '../../data/services/meteo_service.dart';
import '../../domain/models/enums.dart';
import '../../domain/outfit/motor_outfits.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';
import '../../providers/outfit_diario_providers.dart';
import '../widgets/tarjeta_outfit.dart';

/// Calendario mensual y semanal con los outfits utilizados y planificados.
class CalendarioScreen extends ConsumerStatefulWidget {
  const CalendarioScreen({super.key});

  @override
  ConsumerState<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends ConsumerState<CalendarioScreen> {
  DateTime _diaSeleccionado = DateTime.now();
  CalendarFormat _formato = CalendarFormat.month;
  bool _planificando = false;

  @override
  Widget build(BuildContext context) {
    final historial = ref.watch(historialProvider);
    final planificados = ref.watch(planificadosProvider);

    return historial.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text('No se pudo cargar: $e')),
      data: (usados) {
        final esquema = Theme.of(context).colorScheme;
        final planificadosLista = planificados.value ?? const [];
        final porDia = <DateTime, List<ConjuntoDeDia>>{};
        void anadir(ConjuntoDeDia c) {
          final clave = DateTime(
            c.conjunto.conjunto.fecha.year,
            c.conjunto.conjunto.fecha.month,
            c.conjunto.conjunto.fecha.day,
          );
          porDia.putIfAbsent(clave, () => []).add(c);
        }

        for (final u in usados) {
          anadir(ConjuntoDeDia(conjunto: u, planificado: false));
        }
        for (final p in planificadosLista) {
          anadir(ConjuntoDeDia(conjunto: p, planificado: true));
        }

        final claveSeleccionada = DateTime(
          _diaSeleccionado.year,
          _diaSeleccionado.month,
          _diaSeleccionado.day,
        );
        final delDia = porDia[claveSeleccionada] ?? const <ConjuntoDeDia>[];

        return Column(
          children: [
            const SizedBox(height: 4),
            Card(
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              child: TableCalendar<ConjuntoDeDia>(
                locale: 'es_ES',
                firstDay: DateTime.now().subtract(const Duration(days: 730)),
                lastDay: DateTime.now().add(const Duration(days: 365)),
                focusedDay: _diaSeleccionado,
                selectedDayPredicate: (d) =>
                    DateTime(d.year, d.month, d.day) == claveSeleccionada,
                onDaySelected: (seleccionado, enfocado) =>
                    setState(() => _diaSeleccionado = seleccionado),
                eventLoader: (d) =>
                    porDia[DateTime(d.year, d.month, d.day)] ??
                    const <ConjuntoDeDia>[],
                calendarFormat: _formato,
                availableCalendarFormats: const {
                  CalendarFormat.month: 'Mes',
                  CalendarFormat.week: 'Semana',
                },
                onFormatChanged: (formato) =>
                    setState(() => _formato = formato),
                availableGestures: AvailableGestures.all,
                calendarBuilders: CalendarBuilders<ConjuntoDeDia>(
                  headerTitleBuilder: (context, dia) => Text(
                    DateFormat('MMMM yyyy', 'es').format(dia).toUpperCase(),
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w700,
                      fontSize: 17,
                      letterSpacing: 0.6,
                      color: esquema.onSurface,
                    ),
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: true,
                  titleCentered: true,
                  formatButtonShowsNext: false,
                  formatButtonDecoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                ),
                calendarStyle: CalendarStyle(
                  todayDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  selectedDecoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                  ),
                  markerSize: 6,
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          DateFormat(
                            'EEEE, d \'de\' MMMM',
                            'es',
                          ).format(claveSeleccionada),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontFamily: 'Outfit',
                                fontWeight: FontWeight.w700,
                              ),
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _diaSeleccionado = DateTime.now()),
                        icon: const Icon(Icons.today, size: 16),
                        label: const Text('Hoy'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (_planificando)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Center(child: CircularProgressIndicator()),
                      ),
                    )
                  else if (delDia.isEmpty) ...[
                    if (claveSeleccionada.isAfter(DateTime.now())) ...[
                      Center(
                        child: OutlinedButton.icon(
                          onPressed: () => _planificar(claveSeleccionada),
                          icon: const Icon(Icons.event_available),
                          label: const Text('Planificar outfit para este día'),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Center(
                        child: TextButton.icon(
                          onPressed: _planificando
                              ? null
                              : () => _planificarSemana(),
                          icon: const Icon(Icons.date_range, size: 18),
                          label: const Text('Planificar los próximos 7 días'),
                        ),
                      ),
                    ] else
                      const Center(
                        child: Text('Sin outfit registrado este día.'),
                      ),
                  ] else
                    for (final c in delDia) _detalle(context, ref, c),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _detalle(BuildContext context, WidgetRef ref, ConjuntoDeDia c) {
    final conjunto = c.conjunto;
    final formato = DateFormat('HH:mm');
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  c.planificado ? Icons.event_outlined : Icons.check_circle,
                  size: 18,
                  color: c.planificado
                      ? Theme.of(context).colorScheme.secondary
                      : Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 6),
                Text(
                  c.planificado ? 'Planificado' : 'Utilizado',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const Spacer(),
                Text(
                  formato.format(conjunto.conjunto.fecha),
                  style: TextStyle(
                    fontSize: 12,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, size: 18),
                  onPressed: () async {
                    await ref
                        .read(outfitRepoProvider)
                        .eliminar(conjunto.conjunto.id);
                    ref.invalidate(historialProvider);
                    ref.invalidate(planificadosProvider);
                  },
                ),
              ],
            ),
            if (conjunto.conjunto.condicion.isNotEmpty)
              Text(
                conjunto.conjunto.condicion,
                style: const TextStyle(fontSize: 12),
              ),
            const SizedBox(height: 8),
            TarjetaOutfit(porRol: conjunto.porRol),
          ],
        ),
      ),
    );
  }

  /// Planifica un outfit nuevo para una fecha futura.
  /// Planifica los próximos 7 días de una vez. Cada día usa la previsión
  /// meteorológica si está disponible (o la estación) y evita repetir
  /// combinaciones con los días ya planificados.
  Future<void> _planificarSemana() async {
    setState(() => _planificando = true);
    try {
      final itemRepo = ref.read(itemRepoProvider);
      final outfitRepo = ref.read(outfitRepoProvider);
      final ajustes = ref.read(ajustesRepoProvider);

      final disponibles = await itemRepo.disponibles();
      final dias = await ajustes.diasSinRepetir();
      final ahora = DateTime.now();
      final recientes = (await outfitRepo.usadosEntre(
        ahora.subtract(Duration(days: dias)),
        ahora,
      )).map((c) => c.idsPrendas).toList();

      final meteo = ref.read(previsionProvider).value?.datos;
      var planificados = 0;
      var sinPrendas = false;

      for (int offset = 0; offset < 7; offset++) {
        final fecha = DateTime(
          ahora.year,
          ahora.month,
          ahora.day,
        ).add(Duration(days: offset));
        // Saltar días que ya tienen outfit.
        final usados = await outfitRepo.usadosEntre(
          fecha,
          fecha.add(const Duration(days: 1)),
        );
        if (usados.isNotEmpty) continue;

        final previsionDia = (meteo != null && offset < meteo.dias.length)
            ? meteo.dias[offset]
            : null;
        final contexto = previsionDia != null
            ? ContextoDia(
                fecha: fecha,
                tempActual: previsionDia.tempMax,
                tempMin: previsionDia.tempMin,
                tempMax: previsionDia.tempMax,
                sensacion: previsionDia.tempMax,
                probLluvia: previsionDia.probLluvia,
                viento: meteo!.actual.viento,
                ocasion: Ocasion.normal,
              )
            : ContextoDia.estacional(fecha, Ocasion.normal);

        final sugerido = MotorOutfits().generar(
          disponibles: disponibles,
          contexto: contexto,
          diasSinRepetir: dias,
          combinacionesRecientes: recientes,
        );
        if (sugerido == null) {
          sinPrendas = true;
          break;
        }
        final conjuntoId = await outfitRepo.crear(
          fecha: fecha,
          planificado: true,
          ocasion: Ocasion.normal,
          prendasPorRol: sugerido.porRol.map(
            (rol, lista) => MapEntry(rol, lista.map((p) => p.id).toList()),
          ),
        );
        // Evitar repetir esta combinación en los días siguientes.
        recientes.add(sugerido.idsPrendas);
        // Registrar uso planificado no toca contadores: solo se marca el
        // conjunto como planificado.
        assert(conjuntoId > 0);
        planificados++;
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              sinPrendas
                  ? 'Solo pude planificar $planificados días: faltan prendas '
                        'disponibles (superior, inferior y calzado).'
                  : 'Semana planificada: $planificados outfits. Puedes editar '
                        'cualquier día.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _planificando = false);
    }
  }

  Future<void> _planificar(DateTime fecha) async {
    setState(() => _planificando = true);
    try {
      final itemRepo = ref.read(itemRepoProvider);
      final outfitRepo = ref.read(outfitRepoProvider);
      final ajustes = ref.read(ajustesRepoProvider);

      final disponibles = await itemRepo.disponibles();
      final dias = await ajustes.diasSinRepetir();
      final ahora = DateTime.now();
      final recientes = (await outfitRepo.usadosEntre(
        ahora.subtract(Duration(days: dias)),
        ahora,
      )).map((c) => c.idsPrendas).toList();

      // Si la fecha está dentro de la previsión de 7 días, usar esos datos.
      final meteo = ref.read(previsionProvider).value?.datos;
      final diasDeDiferencia = fecha.difference(ahora).inDays;
      final previsionDia =
          (meteo != null && diasDeDiferencia < meteo.dias.length)
          ? meteo.dias[diasDeDiferencia]
          : null;

      final contexto = previsionDia != null
          ? ContextoDia(
              fecha: fecha,
              tempActual: previsionDia.tempMax,
              tempMin: previsionDia.tempMin,
              tempMax: previsionDia.tempMax,
              sensacion: previsionDia.tempMax,
              probLluvia: previsionDia.probLluvia,
              viento: meteo!.actual.viento,
              ocasion: Ocasion.normal,
            )
          : ContextoDia.estacional(fecha, Ocasion.normal);

      final sugerido = MotorOutfits().generar(
        disponibles: disponibles,
        contexto: contexto,
        diasSinRepetir: dias,
        combinacionesRecientes: recientes,
      );
      if (sugerido == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No hay prendas suficientes para planificar un outfit.',
              ),
            ),
          );
        }
        return;
      }

      await outfitRepo.crear(
        fecha: DateTime(fecha.year, fecha.month, fecha.day, 9),
        planificado: true,
        ocasion: Ocasion.normal,
        condicion: MeteoService.descripcionCodigo(previsionDia?.codigo ?? 0),
        prendasPorRol: sugerido.porRol.map(
          (rol, lista) => MapEntry(rol, lista.map((p) => p.id).toList()),
        ),
      );
      ref.invalidate(planificadosProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Outfit planificado para el ${DateFormat('d MMM', 'es').format(fecha)}.',
            ),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _planificando = false);
    }
  }
}

/// Envoltorio para distinguir usados de planificados en el calendario.
class ConjuntoDeDia {
  const ConjuntoDeDia({required this.conjunto, required this.planificado});

  final ConjuntoConPrendas conjunto;
  final bool planificado;
}
