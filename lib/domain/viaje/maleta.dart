import 'dart:math' as math;

import '../outfit/motor_outfits.dart';
import '../outfit/perfil_estilo.dart';
import '../../data/database/app_database.dart';
import '../../data/services/meteo_service.dart';
import '../models/enums.dart';

/// Tipo de viaje: ajusta la formalidad objetivo de las propuestas.
enum TipoViaje {
  casual,
  trabajo,
  playa,
  evento;

  String get etiqueta => switch (this) {
        TipoViaje.casual => 'Casual',
        TipoViaje.trabajo => 'Trabajo',
        TipoViaje.playa => 'Playa',
        TipoViaje.evento => 'Evento formal',
      };

  Ocasion get ocasion => switch (this) {
        TipoViaje.casual => Ocasion.paseo,
        TipoViaje.trabajo => Ocasion.normal,
        TipoViaje.playa => Ocasion.paseo,
        TipoViaje.evento => Ocasion.formal,
      };

  /// Formalidad extra según el tipo de viaje.
  int get ajusteFormalidad => switch (this) {
        TipoViaje.casual => 0,
        TipoViaje.trabajo => 1,
        TipoViaje.playa => -1,
        TipoViaje.evento => 2,
      };
}

/// Solicitud de maleta: fechas, tipo de viaje y estilo.
class SolicitudMaleta {
  const SolicitudMaleta({
    required this.inicio,
    required this.fin,
    required this.tipo,
  });

  final DateTime inicio;
  final DateTime fin;
  final TipoViaje tipo;

  int get dias {
    final d = DateTime(fin.year, fin.month, fin.day)
            .difference(DateTime(inicio.year, inicio.month, inicio.day))
            .inDays +
        1;
    return d.clamp(1, 30);
  }
}

/// Resultado de la propuesta de maleta.
class MaletaSugerida {
  const MaletaSugerida({
    required this.porDia,
    required this.explicaciones,
    required this.faltan,
  });

  /// Un outfit por día del viaje.
  final List<(DateTime, ConjuntoSugerido)> porDia;

  final List<String> explicaciones;

  /// Avisos de cobertura insuficiente (no se inventan datos).
  final List<String> faltan;

  /// Unión de prendas del viaje, agrupadas por rol.
  Map<Rol, List<Prenda>> unionPorRol() {
    final mapa = <Rol, List<Prenda>>{};
    final vistos = <int>{};
    for (final (_, outfit) in porDia) {
      for (final entrada in outfit.porRol.entries) {
        for (final prenda in entrada.value) {
          if (vistos.add(prenda.id)) {
            mapa.putIfAbsent(entrada.key, () => []).add(prenda);
          }
        }
      }
    }
    return mapa;
  }

  int get totalPrendas =>
      unionPorRol().values.fold(0, (suma, lista) => suma + lista.length);
}

/// Generador de maletas: propone outfits día a día con el motor y une el
/// resultado, priorizando combinabilidad y evitando redundancia.
///
/// Sin datos meteorológicos reales usa la referencia estacional y lo
/// explica; nunca inventa previsiones.
class GeneradorMaletas {
  GeneradorMaletas({math.Random? aleatorio})
      : _aleatorio = aleatorio ?? math.Random();

  final math.Random _aleatorio;

  MaletaSugerida generar({
    required SolicitudMaleta solicitud,
    required List<Prenda> disponibles,
    required List<Set<int>> combinacionesRecientes,
    PerfilEstilo? perfil,
    List<DiaPrevisto>? previsionDias,
  }) {
    final porDia = <(DateTime, ConjuntoSugerido)>[];
    final explicaciones = <String>[];
    final faltan = <String>[];
    final recientes = [...combinacionesRecientes];

    final dias = solicitud.dias;
    if (dias > 1) {
      explicaciones.add(
          'Viaje de $dias días: priorizo prendas combinables entre sí para '
          'llevar menos cosas.');
    }

    var sinSuficientes = false;
    for (int offset = 0; offset < dias; offset++) {
      final fecha = DateTime(solicitud.inicio.year, solicitud.inicio.month,
              solicitud.inicio.day)
          .add(Duration(days: offset));

      final previsionDia =
          (previsionDias != null && offset < previsionDias.length)
              ? previsionDias[offset]
              : null;
      final contexto = previsionDia != null
          ? ContextoDia(
              fecha: fecha,
              tempActual: previsionDia.tempMax,
              tempMin: previsionDia.tempMin,
              tempMax: previsionDia.tempMax,
              sensacion: previsionDia.tempMax,
              probLluvia: previsionDia.probLluvia,
              viento: 0,
              ocasion: solicitud.tipo.ocasion,
            )
          : ContextoDia.estacional(fecha, solicitud.tipo.ocasion);

      final motor = MotorOutfits(aleatorio: _aleatorio);
      final sugerido = motor.generar(
        disponibles: disponibles,
        contexto: contexto,
        diasSinRepetir: 3,
        combinacionesRecientes: recientes,
        perfil: perfil,
      );
      if (sugerido == null) {
        sinSuficientes = true;
        break;
      }
      recientes.add(sugerido.idsPrendas);
      porDia.add((fecha, sugerido));
    }

    if (porDia.length < dias) {
      faltan.add(
          'Faltan prendas para cubrir los $dias días (necesitas al menos '
          'una parte superior, una inferior y calzado disponibles).');
    }
    if (sinSuficientes && porDia.isNotEmpty) {
      faltan.add(
          'Se cubrieron ${porDia.length} de $dias días con la ropa '
          'disponible actual.');
    }
    if (previsionDias == null) {
      explicaciones.add(
          'Sin conexión o sin previsión para esas fechas: uso la estación '
          'del año como referencia. Revisa la maleta si el destino tiene '
          'otro clima.');
    }

    // Detectar huecos de cobertura por rol.
    final union = MaletaSugerida(
      porDia: porDia,
      explicaciones: explicaciones,
      faltan: faltan,
    ).unionPorRol();
    if (dias >= 3 && (union[Rol.parteInferior]?.length ?? 0) < 2) {
      faltan.add('Con $dias días convendría llevar 2 partes inferiores.');
    }
    if (dias >= 4 && (union[Rol.calzado]?.length ?? 0) < 2) {
      faltan.add('Con $dias días convendría llevar 2 calzados.');
    }

    return MaletaSugerida(
      porDia: porDia,
      explicaciones: explicaciones,
      faltan: faltan,
    );
  }
}
