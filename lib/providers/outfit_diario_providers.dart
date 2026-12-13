import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/repositories/outfit_repository.dart';
import '../data/services/meteo_service.dart';
import '../domain/models/enums.dart';
import '../domain/outfit/motor_outfits.dart';
import 'app_providers.dart';
import 'meteo_providers.dart';

/// Estado de la sección "Outfit de hoy".
class EstadoOutfitDiario {
  const EstadoOutfitDiario({
    this.sugerido,
    this.aceptadoHoy,
    this.sinDatosMeteo = false,
    this.sinPrendasSuficientes = false,
    this.diagnostico = const [],
  });

  final ConjuntoSugerido? sugerido;
  final ConjuntoConPrendas? aceptadoHoy;

  /// Sin conexión ni datos guardados: se usa la estación como referencia.
  final bool sinDatosMeteo;
  final bool sinPrendasSuficientes;

  /// Qué falta en el armario cuando no se puede componer un conjunto.
  final List<RequisitoPendiente> diagnostico;
}

final outfitDiarioProvider =
    AsyncNotifierProvider<OutfitDiarioNotificador, EstadoOutfitDiario>(
        OutfitDiarioNotificador.new);

class OutfitDiarioNotificador extends AsyncNotifier<EstadoOutfitDiario> {
  Ocasion _ocasion = Ocasion.normal;
  final List<Set<int>> _evitadosEnSesion = [];

  @override
  Future<EstadoOutfitDiario> build() async {
    return _generar();
  }

  /// Genera otra combinación distinta a las ya mostradas hoy.
  Future<void> otraCombinacion() async {
    final actual = state.value?.sugerido;
    if (actual != null) {
      _evitadosEnSesion.add(actual.idsPrendas);
    }
    state = const AsyncLoading();
    state = AsyncData(await _generar());
  }

  /// Cambia la ocasión y vuelve a generar.
  Future<void> cambiarOcasion(Ocasion ocasion) async {
    _ocasion = ocasion;
    state = const AsyncLoading();
    state = AsyncData(await _generar());
  }

  Ocasion get ocasion => _ocasion;

  /// Registra una valoración del outfit sugerido. Alimenta el aprendizaje
  /// local del motor (afecta a las recomendaciones futuras) y, si es un
  /// rechazo, evita repetir la combinación en esta sesión.
  Future<void> valorar(ValoracionOutfit valoracion) async {
    final sugerido = state.value?.sugerido;
    if (sugerido == null) return;
    await ref
        .read(outfitRepoProvider)
        .guardarValoracion(sugerido.idsPrendas, valoracion);
    if (valoracion == ValoracionOutfit.disgusto) {
      _evitadosEnSesion.add(sugerido.idsPrendas);
    }
    state = AsyncData(await _generar());
  }

  /// Registra el outfit como usado hoy.
  Future<void> aceptar() async {
    final sugerido = state.value?.sugerido;
    if (sugerido == null) return;

    final outfitRepo = ref.read(outfitRepoProvider);
    final prevision = ref.read(previsionProvider).value?.datos;

    final ahora = DateTime.now();
    final conjuntoId = await outfitRepo.crear(
      fecha: ahora,
      planificado: false,
      ocasion: _ocasion,
      tempReal: prevision?.actual.temperatura,
      sensacion: prevision?.actual.sensacion,
      condicion: prevision == null
          ? ''
          : MeteoService.descripcionCodigo(prevision.actual.codigo),
      prendasPorRol: sugerido.porRol
          .map((rol, lista) => MapEntry(rol, lista.map((p) => p.id).toList())),
    );
    await outfitRepo.aceptar(conjuntoId, cuando: ahora);

    // Refrescar datos dependientes.
    ref.invalidate(totalPrendasProvider);
    ref.invalidate(historialProvider);
    state = AsyncData(await _generar());
  }

  Future<EstadoOutfitDiario> _generar() async {
    final itemRepo = ref.read(itemRepoProvider);
    final outfitRepo = ref.read(outfitRepoProvider);
    final ajustes = ref.read(ajustesRepoProvider);

    final disponibles = await itemRepo.disponibles();
    final dias = await ajustes.diasSinRepetir();
    final ahora = DateTime.now();
    final desde = ahora.subtract(Duration(days: dias));
    final recientes =
        (await outfitRepo.usadosEntre(desde, ahora)).map((c) => c.idsPrendas);

    // Outfit ya aceptado hoy.
    final inicioDia = DateTime(ahora.year, ahora.month, ahora.day);
    final finDia = inicioDia.add(const Duration(days: 1));
    final deHoy = await outfitRepo.usadosEntre(inicioDia, finDia);
    final aceptadoHoy = deHoy.isEmpty ? null : deHoy.first;

    // Contexto del día: previsión real si existe; si no, estación.
    final prevision = ref.read(previsionProvider).value;
    final meteo = prevision?.datos;
    final contexto = meteo == null
        ? ContextoDia.estacional(ahora, _ocasion)
        : ContextoDia(
            fecha: ahora,
            tempActual: meteo.actual.temperatura,
            tempMin: meteo.dias.firstOrNull?.tempMin ?? meteo.actual.temperatura,
            tempMax: meteo.dias.firstOrNull?.tempMax ?? meteo.actual.temperatura,
            sensacion: meteo.actual.sensacion,
            probLluvia: meteo.dias.firstOrNull?.probLluvia ?? 0,
            viento: meteo.actual.viento,
            ocasion: _ocasion,
            sinDatosMeteo: false,
          );

    // Aprendizaje local: perfil de estilo y valoraciones recientes.
    final perfil = await ajustes.leerPerfil();
    final ventanaValoraciones = ahora.subtract(Duration(days: dias * 2));
    final gustadas = await outfitRepo
        .valoracionesDe(ValoracionOutfit.gusto, ventanaValoraciones);
    final rechazadas = await outfitRepo
        .valoracionesDe(ValoracionOutfit.disgusto, ventanaValoraciones);

    final motor = MotorOutfits();
    final sugerido = motor.generar(
      disponibles: disponibles,
      contexto: contexto,
      diasSinRepetir: dias,
      combinacionesRecientes: recientes.toList(),
      evitar: _evitadosEnSesion.toSet(),
      perfil: perfil,
      combinacionesGustadas: gustadas,
      combinacionesRechazadas: rechazadas,
    );

    return EstadoOutfitDiario(
      sugerido: sugerido,
      aceptadoHoy: aceptadoHoy,
      sinDatosMeteo: contexto.sinDatosMeteo,
      sinPrendasSuficientes: sugerido == null,
      diagnostico: sugerido == null
          ? motor.diagnosticarArmario(
              disponibles: disponibles,
              contexto: contexto,
            )
          : const [],
    );
  }
}

/// Historial de outfits aceptados.
final historialProvider = StreamProvider<List<ConjuntoConPrendas>>(
    (ref) => ref.watch(outfitRepoProvider).verHistorial());

/// Conjuntos planificados para el futuro.
final planificadosProvider = StreamProvider<List<ConjuntoConPrendas>>(
    (ref) => ref.watch(outfitRepoProvider).verPlanificados());
