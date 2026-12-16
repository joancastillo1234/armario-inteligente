import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Color;

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../models/enums.dart';
import 'capas.dart';
import 'metadatos_prenda.dart';
import 'perfil_estilo.dart';

/// Umbrales térmicos configurables del motor (°C y km/h).
///
/// Bandas:
/// - frío: temperatura efectiva < [frioExtremo] → Nivel1 + Nivel2 + Nivel4.
/// - fresco: [frioExtremo] ≤ t < [fresco] → Nivel1 + (Nivel2 o Nivel3);
///   el abrigo Nivel4 solo se admite justificado por lluvia o viento.
/// - templado: [fresco] ≤ t < [calor] → Nivel1 o Nivel1 + Nivel3 ligero
///   abierto.
/// - calor: t ≥ [calor] → solo Nivel1 transpirable y ligero.
class UmbralesTermicos {
  const UmbralesTermicos({
    this.frioExtremo = 10,
    this.fresco = 18,
    this.calor = 25,
    this.lluviaProbable = 50,
    this.vientoFuerte = 30,
    this.frioCabezaSensacion = 13,
    this.frioCabezaMinima = 8,
  });

  final double frioExtremo;
  final double fresco;
  final double calor;
  final int lluviaProbable;
  final double vientoFuerte;
  final double frioCabezaSensacion;
  final double frioCabezaMinima;
}

/// Condiciones del día para generar el outfit.
class ContextoDia {
  const ContextoDia({
    required this.fecha,
    required this.tempActual,
    required this.tempMin,
    required this.tempMax,
    required this.sensacion,
    required this.probLluvia,
    required this.viento,
    required this.ocasion,
    this.sinDatosMeteo = false,
    this.humedad = 50,
  });

  final DateTime fecha;
  final double tempActual;
  final double tempMin;
  final double tempMax;
  final double sensacion;
  final int probLluvia;
  final double viento;
  final Ocasion ocasion;
  final double humedad;

  /// Verdadero cuando se usa una estimación estacional por no haber
  /// conexión ni datos guardados.
  final bool sinDatosMeteo;

  double get tempMedia => (tempMin + tempMax) / 2;

  bool get llueve => probLluvia >= 50;
  bool get haceFrio => math.min(tempActual, sensacion) < 10;
  bool get frioCabeza => sensacion <= 13 || tempMin <= 8;
  bool get soleadoCaluroso => tempMax >= 24 && !llueve;
  bool get calor => math.min(tempActual, sensacion) >= 25;

  /// Estación del año de la fecha (hemisferio norte).
  Estacion get estacion {
    final mes = fecha.month;
    if (mes == 3 || mes == 4 || mes == 5) return Estacion.primavera;
    if (mes == 6 || mes == 7 || mes == 8) return Estacion.verano;
    if (mes == 9 || mes == 10 || mes == 11) return Estacion.otono;
    return Estacion.invierno;
  }

  /// Previsión estacional aproximada cuando no hay datos meteorológicos.
  static ContextoDia estacional(DateTime fecha, Ocasion ocasion) {
    final mes = fecha.month;
    final (min, max) = switch (mes) {
      12 || 1 || 2 => (2.0, 12.0),
      3 || 4 || 5 => (11.0, 22.0),
      6 || 7 || 8 => (20.0, 34.0),
      _ => (11.0, 23.0),
    };
    final media = (min + max) / 2;
    return ContextoDia(
      fecha: fecha,
      tempActual: media,
      tempMin: min,
      tempMax: max,
      sensacion: media,
      probLluvia: 20,
      viento: 8,
      ocasion: ocasion,
      sinDatosMeteo: true,
    );
  }
}

/// Estado de un conjunto sugerido.
enum EstadoOutfit {
  completo,
  incompleto;

  String get etiqueta => switch (this) {
        EstadoOutfit.completo => 'Conjunto completo',
        EstadoOutfit.incompleto => 'Conjunto incompleto',
      };
}

/// Requisito que el armario no puede cumplir.
///
/// No se rellena con una prenda cualquiera: se devuelve al usuario con una
/// explicación útil para que decida (agregar la prenda, cambiar de modo o
/// completar la ficha de una prenda existente).
class RequisitoPendiente {
  const RequisitoPendiente({
    required this.clave,
    required this.mensaje,
    this.detalle,
  });

  final String clave;
  final String mensaje;
  final String? detalle;

  @override
  String toString() => detalle == null ? mensaje : '$mensaje ($detalle)';
}

/// Outfit sugerido por el motor.
class ConjuntoSugerido {
  ConjuntoSugerido({
    required this.porRol,
    required this.puntuacion,
    required this.explicaciones,
    this.pendientes = const [],
    this.repeticionParcial = false,
  });

  final Map<Rol, List<Prenda>> porRol;
  final double puntuacion;
  final List<String> explicaciones;

  /// Requisitos de sastrería que el armario no cubre. Si hay alguno, el
  /// conjunto se presenta como incompleto, nunca como recomendación cerrada.
  final List<RequisitoPendiente> pendientes;

  /// Verdadero cuando, por falta de alternativas, se ha permitido repetir
  /// una combinación reciente.
  final bool repeticionParcial;

  EstadoOutfit get estado =>
      pendientes.isEmpty ? EstadoOutfit.completo : EstadoOutfit.incompleto;

  bool get completo => pendientes.isEmpty;

  /// Prendas en orden de vestir (interior → exterior).
  List<Prenda> get todas => ordenDeVestir(porRol);

  /// Prendas en orden visual (exterior → interior), el mismo que pinta la
  /// tarjeta.
  List<Prenda> get enOrdenVisual => ordenVisualOutfit(porRol);

  Set<int> get idsPrendas => porRol.values
      .expand((lista) => lista)
      .map((p) => p.id)
      .toSet();
}

enum _BandaTermica { frio, fresco, templado, calor }

/// Motor local multicriterio de outfits.
///
/// Funciona en dos niveles:
///
/// 1. **Restricciones duras** (no negociables): disponibilidad real, lluvia,
///    temperaturas y composición de capas, un solo cuello estructurado
///    visible, sin prendas exteriores redundantes, formalidad coherente
///    (diferencia máxima de 1 punto entre prendas principales), compatibilidad
///    de cuero/color entre accesorios y calzado, y ausencia de prendas
///    descartadas o en lavado.
/// 2. **Criterios blandos ponderados**: armonía cromática, estilos, ocasión,
///    materiales, silueta, rotación, favoritos, perfil y aprendizaje por
///    valoraciones. La puntuación nunca puede compensar una violación dura.
///
/// La selección es determinista: no usa aleatoriedad y desempata por
/// puntuación, número de repeticiones y clave ordenada de ids.
class MotorOutfits {
  MotorOutfits({
    math.Random? aleatorio,
    UmbralesTermicos? umbrales,
  })  : _umbrales = umbrales ?? const UmbralesTermicos(),
        _aleatorioIgnorado = aleatorio;

  final UmbralesTermicos _umbrales;

  // Se conserva el parámetro por compatibilidad de API, pero el motor ya no
  // usa aleatoriedad: la selección es determinista.
  // ignore: unused_field
  final math.Random? _aleatorioIgnorado;

  static const _pesoPendiente = 40.0;
  static const _pesoRepeticionExacta = 120.0;
  static const _pesoRepeticionNucleo = 45.0;
  static const _pesoItemReciente = 5.0;

  // ------------------------------------------------------------------
  // API pública
  // ------------------------------------------------------------------

  /// Explica qué falta en el armario para poder componer un conjunto.
  ///
  /// Se usa cuando [generar] devuelve `null` (no hay base suficiente o
  /// ninguna combinación cumple las restricciones).
  List<RequisitoPendiente> diagnosticarArmario({
    required List<Prenda> disponibles,
    required ContextoDia contexto,
  }) {
    final utiles = disponibles
        .where((p) => !p.enDescarte)
        .where((p) => p.disponibilidad == Disponibilidad.disponible ||
            p.disponibilidad == Disponibilidad.enUso)
        .toList();
    final faltan = <RequisitoPendiente>[];
    bool hay(Iterable<Prenda> lista) => lista.isNotEmpty;

    final superiores = utiles.where((p) =>
        p.categoria.rolPara(contexto.ocasion, subcategoria: p.subcategoria) ==
        Rol.parteSuperior);
    final inferiores = utiles.where((p) =>
        p.categoria.rolPara(contexto.ocasion, subcategoria: p.subcategoria) ==
        Rol.parteInferior);
    final calzado = utiles.where((p) => p.categoria == Categoria.calzado);

    if (!hay(superiores)) {
      faltan.add(const RequisitoPendiente(
        clave: 'parteSuperior',
        mensaje: 'Falta una prenda de parte superior',
        detalle: 'Añade al menos una camisa, camiseta o jersey.',
      ));
    }
    if (!hay(inferiores)) {
      faltan.add(const RequisitoPendiente(
        clave: 'parteInferior',
        mensaje: 'Falta un pantalón o bermuda',
        detalle: 'Sin parte inferior no se puede cerrar un conjunto.',
      ));
    }
    if (!hay(calzado)) {
      faltan.add(const RequisitoPendiente(
        clave: 'calzado',
        mensaje: 'Falta calzado',
        detalle: 'Añade al menos un par de zapatos o zapatillas.',
      ));
    }
    final t = _tempEfectiva(contexto);
    if (t < _umbrales.frioExtremo &&
        !utiles.any((p) =>
            p.categoria == Categoria.abrigos ||
            p.categoria == Categoria.chaquetas)) {
      faltan.add(const RequisitoPendiente(
        clave: 'abrigo',
        mensaje: 'Con este frío hace falta abrigo o chaqueta',
        detalle: 'El armario no tiene ninguna prenda exterior.',
      ));
    }
    return faltan;
  }

  /// Genera el mejor conjunto posible.
  ///
  /// Devuelve `null` cuando no existe ninguna combinación válida (falta una
  /// base o todas las combinaciones incumplen restricciones duras como la
  /// formalidad). [diagnosticarArmario] ayuda a explicar qué falta.
  ///
  /// Si falta una capa que el armario no tiene (por ejemplo, abrigo en un día
  /// frío o capa intermedia), devuelve el mejor conjunto degradado marcado
  /// como incompleto con [ConjuntoSugerido.pendientes].
  ConjuntoSugerido? generar({
    required List<Prenda> disponibles,
    required ContextoDia contexto,
    required int diasSinRepetir,
    required List<Set<int>> combinacionesRecientes,
    Set<Set<int>> evitar = const {},
    PerfilEstilo? perfil,
    Set<Set<int>> combinacionesRechazadas = const {},
    Set<Set<int>> combinacionesGustadas = const {},
  }) {
    // 0. Prendas descartadas o no disponibles quedan fuera siempre.
    final utiles = disponibles
        .where((p) => !p.enDescarte)
        .where((p) => p.disponibilidad == Disponibilidad.disponible ||
            p.disponibilidad == Disponibilidad.enUso)
        .toList(growable: false);

    final piezas = [
      for (final p in utiles)
        _Pieza(
          p,
          metadatosDe(p),
          p.categoria.rolPara(contexto.ocasion, subcategoria: p.subcategoria),
        ),
    ];

    final topPool = piezas
        .where((e) => e.rol == Rol.parteSuperior)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);
    var bottomPool = piezas
        .where((e) => e.rol == Rol.parteInferior)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);
    final shoesPool = piezas
        .where((e) => e.rol == Rol.calzado)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);
    final outerPool = piezas
        .where((e) => e.rol == Rol.abrigo)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);
    final relojesPool = piezas
        .where((e) => e.rol == Rol.reloj)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);
    final cinturonesPool = piezas
        .where((e) => e.rol == Rol.cinturon)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);
    final complementosPool = piezas
        .where((e) => e.rol == Rol.complemento)
        .where((e) => _aptaTemperatura(e.p, contexto))
        .where((e) => _aptaLluvia(e.p))
        .toList(growable: false);

    if (topPool.isEmpty && outerPool.isEmpty) return null;
    if (bottomPool.isEmpty || shoesPool.isEmpty) return null;

    final band = _banda(_tempEfectiva(contexto));
    // En días de frío o frescos, si hay pantalones disponibles no se usan
    // bermudas; con calor se priorizan las bermudas si existen.
    if (band == _BandaTermica.calor) {
      final bermudas = bottomPool
          .where((e) => e.p.categoria == Categoria.bermudas)
          .toList();
      if (bermudas.isNotEmpty) bottomPool = bermudas;
    } else if (band == _BandaTermica.frio || band == _BandaTermica.fresco) {
      final largos = bottomPool
          .where((e) =>
              e.p.categoria != Categoria.bermudas &&
              !_esShortDeportivo(e.p))
          .toList();
      if (largos.isNotEmpty) bottomPool = largos;
    }

    if (bottomPool.isEmpty || shoesPool.isEmpty) return null;

    final combos = _combinacionesSuperiores(topPool, outerPool, contexto);
    if (combos.isEmpty) return null;

    final tc = _CtxTermico(
      band: band,
      tempEfectiva: _tempEfectiva(contexto),
      coatJustificado: _abrigoJustificado(contexto, band),
      hayNivel1: topPool.any((e) => e.meta.nivelCapa == 1),
      hayNivel2: [...topPool, ...outerPool]
          .any((e) => e.meta.nivelCapa == 2),
      hayNivel2o3: [
        ...topPool,
        ...outerPool,
      ].any((e) => e.meta.nivelCapa == 2 || e.meta.nivelCapa == 3),
      hayNivel4: outerPool.any((e) => e.meta.nivelCapa >= 4),
      hayExterior: outerPool.any((e) => e.meta.nivelCapa >= 3),
      vientoFuerte: contexto.viento >= _umbrales.vientoFuerte,
    );

    var objetivo = contexto.ocasion.formalidadObjetivo;
    if (perfil?.formalidadHabitual != null) {
      objetivo = ((objetivo + perfil!.formalidadHabitual!) / 2).round();
    }

    final relojesAptos = _relojesAptos(relojesPool, contexto);
    final pendientesGlobales = <RequisitoPendiente>[];
    if (relojesAptos.isEmpty) {
      final que = switch (contexto.ocasion) {
        Ocasion.normal || Ocasion.formal =>
          'un reloj clásico, de piel o de acero',
        Ocasion.paseo => 'un reloj deportivo o de correa de caucho',
        Ocasion.deporte => 'un reloj deportivo, de caucho o silicona',
      };
      pendientesGlobales.add(RequisitoPendiente(
        clave: 'reloj',
        mensaje: 'Falta $que para este modo',
        detalle: relojesPool.isEmpty
            ? 'El armario no tiene relojes: es obligatorio en todos los conjuntos.'
            : 'Los relojes del armario no encajan con el modo '
                '${contexto.ocasion.etiqueta.toLowerCase()}.',
      ));
    }

    // Evaluación: primero estricta (sin pendientes térmicos). Si no hay
    // ninguna combinación válida, se permite un degradado honesto por falta
    // de capas del armario.
    _Evaluacion? mejor;
    var quedanPendientes = false;
    for (final estricto in [true, false]) {
      if (!estricto && mejor != null) break;
      for (final combo in combos) {
        final termico = _evaluarTermico(combo, tc, contexto);
        if (!termico.hardOk) continue;
        if (estricto && termico.pendientes.isNotEmpty) continue;
        if (!_formalidadValida(combo)) continue;

        for (final bottom in bottomPool) {
          for (final shoes in shoesPool) {
            final base = _Base(combo, bottom, shoes);
            if (!_formalidadValidaConAccesorios(base)) continue;

            final accesorios = _elegirAccesorios(
              base: base,
              contexto: contexto,
              relojesAptos: relojesAptos,
              cinturones: cinturonesPool,
              complementos: complementosPool,
              objetivo: objetivo,
            );
            final puntuacion = _puntuar(
                  base: base,
                  accesorios: accesorios.porRol,
                  contexto: contexto,
                  objetivo: objetivo,
                  combinacionesRecientes: combinacionesRecientes,
                  evitar: evitar,
                  perfil: perfil,
                  combinacionesRechazadas: combinacionesRechazadas,
                  combinacionesGustadas: combinacionesGustadas,
                ).$1 -
                accesorios.pendientes.length * _pesoPendiente -
                termico.pendientes.length * _pesoPendiente;
            final clave = _claveOrdenada(base, accesorios.porRol);
            final candidato = _Evaluacion(
              base: base,
              accesorios: accesorios,
              puntuacion: puntuacion,
              pendientesTermicos: termico.pendientes,
              clave: clave,
            );
            if (mejor == null || candidato.mejorQue(mejor)) {
              mejor = candidato;
            }
          }
        }
      }
      if (mejor != null) {
        quedanPendientes = !estricto;
        break;
      }
    }
    if (mejor == null) return null;
    // ignore: unused_local_variable
    final _ = quedanPendientes;

    final base = mejor.base;
    final accesorios = mejor.accesorios;
    final resultado = _puntuar(
      base: base,
      accesorios: accesorios.porRol,
      contexto: contexto,
      objetivo: objetivo,
      combinacionesRecientes: combinacionesRecientes,
      evitar: evitar,
      perfil: perfil,
      combinacionesRechazadas: combinacionesRechazadas,
      combinacionesGustadas: combinacionesGustadas,
    );
    final puntos = resultado.$1;
    final razones = <String>[...resultado.$2];

    // Montaje por rol: superiores interiores primero, exteriores aparte.
    final superioresInteriores = base.superiores
        .where((e) => e.rol == Rol.parteSuperior)
        .map((e) => e.p)
        .toList();
    final exteriores = base.superiores
        .where((e) => e.rol == Rol.abrigo)
        .toList()
      ..sort((a, b) => b.meta.nivelCapa.compareTo(a.meta.nivelCapa));
    final porRolFinal = <Rol, List<Prenda>>{
      if (superioresInteriores.isNotEmpty)
        Rol.parteSuperior: superioresInteriores,
      Rol.parteInferior: [base.bottom.p],
      Rol.calzado: [base.shoes.p],
      if (exteriores.isNotEmpty)
        Rol.abrigo: exteriores.map((e) => e.p).toList(),
      for (final entrada in accesorios.porRol.entries)
        entrada.key: entrada.value.map((e) => e.p).toList(),
    };

    final pendientes = <RequisitoPendiente>[
      ...mejor.pendientesTermicos,
      ...pendientesGlobales,
      ...accesorios.pendientes,
    ];

    final explicaciones = <String>[];
    if (contexto.sinDatosMeteo) {
      explicaciones.add('Sin conexión: uso la estación del año como '
          'referencia hasta poder actualizar el tiempo.');
    }
    switch (tc.band) {
      case _BandaTermica.frio:
        explicaciones.add('Hace frío: incluyo capas de abrigo y prenda '
            'exterior (regla por debajo de '
            '${_umbrales.frioExtremo.toStringAsFixed(0)} °C).');
      case _BandaTermica.fresco:
        explicaciones.add('Día fresco: capa base con capa ligera, sin abrigo '
            'innecesario.');
      case _BandaTermica.templado:
        explicaciones.add('Temperatura templada: ropa ligera sin capas '
            'exteriores innecesarias.');
      case _BandaTermica.calor:
        explicaciones.add('Día caluroso: solo capa base ligera y '
            'transpirable.');
    }
    if (contexto.llueve) {
      explicaciones.add('Lluvia probable (${contexto.probLluvia} %): '
          'evito ante, serraje y sandalias.');
    }
    if (tc.vientoFuerte && tc.tempEfectiva < 18) {
      explicaciones.add('Viento fuerte: priorizo capas cerradas y de abrigo.');
    }
    explicaciones.addAll(razones.take(5));
    if (pendientes.isEmpty) {
      explicaciones.add('Conjunto completo: capas, calzado y accesorios '
          'coherentes en formalidad y color.');
    } else {
      explicaciones.add('Conjunto incompleto: faltan ${pendientes.length} '
          'requisito(s) de sastrería.');
    }

    final idsFinal = porRolFinal.values
        .expand((l) => l)
        .map((p) => p.id)
        .toSet();
    final repetida = _esRepeticion(idsFinal, combinacionesRecientes, evitar);
    if (repetida) {
      explicaciones.add('Repetición: con este armario y estas condiciones no '
          'queda una combinación nueva válida.');
    }

    return ConjuntoSugerido(
      porRol: porRolFinal,
      puntuacion: puntos,
      explicaciones: explicaciones,
      pendientes: pendientes,
      repeticionParcial: repetida,
    );
  }

  // ------------------------------------------------------------------
  // Temperatura, bandas y reglas térmicas
  // ------------------------------------------------------------------

  double _tempEfectiva(ContextoDia c) {
    var t = math.min(c.tempActual, c.sensacion);
    if (c.tempMax < _umbrales.frioExtremo) t = math.min(t, c.tempMax);
    if (c.tempMin >= _umbrales.calor) t = math.max(t, c.tempMin);
    if (c.viento > 20 && t < 20) {
      t -= math.min(3.0, (c.viento - 20) / 10);
    }
    if (c.humedad > 65 && t >= 22) {
      t += math.min(2.0, (c.humedad - 65) / 20);
    }
    if (c.llueve && t < 20) t -= 0.5;
    return t;
  }

  _BandaTermica _banda(double t) {
    if (t < _umbrales.frioExtremo) return _BandaTermica.frio;
    if (t < _umbrales.fresco) return _BandaTermica.fresco;
    if (t < _umbrales.calor) return _BandaTermica.templado;
    return _BandaTermica.calor;
  }

  bool _abrigoJustificado(ContextoDia c, _BandaTermica band) {
    if (band != _BandaTermica.fresco) return false;
    final t = _tempEfectiva(c);
    final clima = c.llueve || c.viento >= _umbrales.vientoFuerte;
    return clima && t < 14;
  }

  _TermicoResultado _evaluarTermico(
    List<_Pieza> combo,
    _CtxTermico tc,
    ContextoDia contexto,
  ) {
    final niveles = combo.map((e) => e.meta.nivelCapa).toSet();
    final n1 = niveles.contains(1);
    final n2 = niveles.contains(2);
    final n3 = niveles.contains(3);
    final n4 = niveles.contains(4);
    final pend = <RequisitoPendiente>[];
    var hardOk = true;

    void falta(String clave, String mensaje, String detalle) {
      pend.add(RequisitoPendiente(
        clave: clave,
        mensaje: mensaje,
        detalle: detalle,
      ));
    }

    switch (tc.band) {
      case _BandaTermica.frio:
        if (n4) {
          // Correcto: capa de abrigo Nivel4.
        } else if (tc.hayNivel4) {
          // Existe abrigo en el armario: es obligatorio, no se relaja.
          hardOk = false;
        } else {
          falta(
            'abrigo',
            'Hace frío y no hay abrigo ni prenda de Nivel4 disponible',
            'El conjunto se muestra sin capa exterior hasta que añadas una.',
          );
        }
        if (n1) {
          // Correcto: capa base.
        } else if (tc.hayNivel1) {
          hardOk = false;
        } else {
          falta(
            'capaBase',
            'Falta una prenda base bajo la capa intermedia',
            'Añade una camiseta o camisa para respetar el orden de capas.',
          );
        }
        if (tc.hayNivel2 && n1 && !n2) {
          falta(
            'capaIntermedia',
            'Hace frío y falta una capa intermedia (jersey o sudadera)',
            'El conjunto se muestra sin capa intermedia hasta que añadas una '
                'compatible.',
          );
        }
      case _BandaTermica.fresco:
        if (n4 && !tc.coatJustificado) hardOk = false;
        if (n1) {
          // Correcto.
        } else if (tc.hayNivel1) {
          hardOk = false;
        } else {
          falta(
            'capaBase',
            'Falta una prenda base para este tiempo',
            'Añade una camiseta o camisa.',
          );
        }
        final baseCalida = combo.any((e) =>
            e.meta.nivelCapa == 1 &&
            e.rol == Rol.parteSuperior &&
            e.meta.aislamiento >= 2);
        if (!n2 && !n3 && !baseCalida && tc.hayNivel2o3) {
          falta(
            'capaIntermedia',
            'Con este fresco falta una capa ligera (jersey o chaqueta fina)',
            'El conjunto se muestra solo con la capa base.',
          );
        }
        if (tc.vientoFuerte &&
            tc.tempEfectiva < 18 &&
            tc.hayExterior &&
            !n3 &&
            !n4) {
          falta(
            'capaViento',
            'Con viento fuerte falta una capa exterior cortavientos',
            'Añade una chaqueta o abrigo para proteger del viento.',
          );
        }
      case _BandaTermica.templado:
        if (n4) hardOk = false;
        if (n1) {
          if (n2) hardOk = false;
          if (n3) {
            final exteriores =
                combo.where((e) => e.meta.nivelCapa == 3).toList();
            if (exteriores.any((e) => !e.meta.esExteriorLigeroAbierto)) {
              hardOk = false;
            }
          }
        } else {
          if (tc.hayNivel1) {
            hardOk = false;
          } else if (combo.length == 1 && n2) {
            falta(
              'capaLigera',
              'No hay camiseta, camisa ni polo ligeros para este tiempo',
              'Se usa una prenda de punto como capa única.',
            );
          } else {
            hardOk = false;
          }
        }
      case _BandaTermica.calor:
        if (niveles.any((n) => n > 1)) hardOk = false;
        if (!n1) hardOk = false;
        for (final e in combo.where((e) => e.meta.nivelCapa == 1)) {
          if (!e.meta.calorApto) hardOk = false;
        }
    }

    // Viento fuerte en templado no cambia la banda, pero una prenda
    // exterior ligera solo se admite si es abierta.
    if (tc.band == _BandaTermica.templado && tc.vientoFuerte && n3) {
      final abierta = combo
          .where((e) => e.meta.nivelCapa == 3)
          .every((e) => e.meta.puedeAbierta);
      if (!abierta) hardOk = false;
    }
    // La lluvia no admite prendas de ante/serraje ni sandalias: ya se
    // filtraron en los pools, y el calzado se comprueba también aquí.
    if (contexto.llueve &&
        combo.any((e) => !_aptaLluviaPrendaConcreta(e.p))) {
      hardOk = false;
    }
    return _TermicoResultado(hardOk, pend);
  }

  bool _aptaLluviaPrendaConcreta(Prenda p) {
    if (p.categoria != Categoria.calzado) return true;
    final sub = _normalizar(p.subcategoria);
    return !sub.contains('sandal') && !sub.contains('chancla');
  }

  // ------------------------------------------------------------------
  // Formalidad
  // ------------------------------------------------------------------

  bool _formalidadValida(List<_Pieza> combo) {
    // Prendas principales = todas las superiores (incluida capa exterior),
    // inferior y calzado se evalúan por separado con el núcleo.
    final top = combo
        .where((e) =>
            e.rol == Rol.parteSuperior && e.meta.nivelCapa <= 2)
        .map((e) => e.meta.formalidad)
        .toList();
    return top.isEmpty || top.reduce(math.max) - top.reduce(math.min) <= 1;
  }

  bool _formalidadValidaConAccesorios(_Base base) {
    final core = <int>[
      ...base.superiores
          .where((e) => e.rol == Rol.parteSuperior)
          .map((e) => e.meta.formalidad),
      base.bottom.meta.formalidad,
      base.shoes.meta.formalidad,
    ];
    if (core.isEmpty) return false;
    final minCore = core.reduce(math.min);
    final maxCore = core.reduce(math.max);
    // Diferencia máxima de 1 punto entre prendas principales.
    if (maxCore - minCore > 1) return false;
    // Las capas exteriores pueden estar 1 punto por encima o por debajo del
    // núcleo (rango total máximo 2), nunca más.
    for (final e in base.superiores.where((e) => e.rol == Rol.abrigo)) {
      if (e.meta.formalidad < minCore - 1 ||
          e.meta.formalidad > maxCore + 1) {
        return false;
      }
    }
    return true;
  }

  bool _accesorioFormalidadOk(_Pieza acc, _Base base) {
    final core = <int>[
      ...base.superiores
          .where((e) => e.rol == Rol.parteSuperior)
          .map((e) => e.meta.formalidad),
      base.bottom.meta.formalidad,
      base.shoes.meta.formalidad,
    ];
    final minCore = core.reduce(math.min);
    final maxCore = core.reduce(math.max);
    return acc.meta.formalidad >= minCore - 2 &&
        acc.meta.formalidad <= maxCore + 2;
  }

  // ------------------------------------------------------------------
  // Combinaciones de capas superiores (estructura y cuellos)
  // ------------------------------------------------------------------

  List<List<_Pieza>> _combinacionesSuperiores(
    List<_Pieza> topPool,
    List<_Pieza> outerPool,
    ContextoDia contexto,
  ) {
    final pool = <_Pieza>[...topPool, ...outerPool];
    final porNivel = <int, List<_Pieza>>{};
    for (final e in pool) {
      final n = e.meta.nivelCapa;
      if (n < 1 || n > 4) continue;
      porNivel.putIfAbsent(n, () => []).add(e);
    }
    final niveles = porNivel.keys.toList()..sort();
    final resultado = <List<_Pieza>>[];

    void agregar(List<_Pieza> combo) {
      if (combo.isEmpty || combo.length > 3) return;
      if (!_estructuraValida(combo)) return;
      final ordenado = List<_Pieza>.from(combo)
        ..sort((a, b) {
          final c = a.meta.nivelCapa.compareTo(b.meta.nivelCapa);
          return c != 0 ? c : a.p.id.compareTo(b.p.id);
        });
      resultado.add(ordenado);
    }

    // Tamaño 1.
    for (final n in niveles) {
      for (final e in porNivel[n]!) {
        agregar([e]);
      }
    }
    // Tamaño 2 (niveles distintos).
    for (var i = 0; i < niveles.length; i++) {
      for (var j = i + 1; j < niveles.length; j++) {
        for (final a in porNivel[niveles[i]]!) {
          for (final b in porNivel[niveles[j]]!) {
            agregar([a, b]);
          }
        }
      }
    }
    // Tamaño 3 (niveles distintos).
    for (var i = 0; i < niveles.length; i++) {
      for (var j = i + 1; j < niveles.length; j++) {
        for (var k = j + 1; k < niveles.length; k++) {
          for (final a in porNivel[niveles[i]]!) {
            for (final b in porNivel[niveles[j]]!) {
              for (final c in porNivel[niveles[k]]!) {
                agregar([a, b, c]);
              }
            }
          }
        }
      }
    }
    return resultado;
  }

  bool _estructuraValida(List<_Pieza> combo) {
    // Un solo cuello estructurado visible (camisa/vuelto). Un cuello
    // protagonista como máximo.
    final cuellosEstructurados =
        combo.where((e) => e.meta.cuello.estructurado).length;
    if (cuellosEstructurados > 1) return false;

    // Un jersey de cuello de pico exige camisa debajo (no se inventa).
    final exigeCamisa = combo.any((e) =>
        e.meta.rolEstructural == 'jersey' &&
        e.meta.cuello == TipoCuello.pico);
    if (exigeCamisa) {
      final hayCamisa = combo.any((e) =>
          e.meta.rolEstructural == 'camisa' && e.meta.nivelCapa == 1);
      if (!hayCamisa) return false;
    }

    // Sin función/rol duplicado.
    final roles = <String>{};
    for (final e in combo) {
      if (!roles.add(e.meta.rolEstructural)) return false;
    }

    // Dos prendas exteriores (Nivel3/4) solo si tienen función distinta;
    // nunca dos con la misma función (redundancia).
    final exteriores =
        combo.where((e) => e.meta.nivelCapa >= 3).toList();
    if (exteriores.length >= 2) {
      final funciones = exteriores.map((e) => e.meta.funcionExterior).toSet();
      if (funciones.length != exteriores.length) return false;
      final masExterno = exteriores.reduce((a, b) =>
          a.meta.nivelCapa >= b.meta.nivelCapa ? a : b);
      if (!masExterno.meta.puedeAbierta) return false;
    }

    // Volumen: no acumular capas desproporcionadas.
    final volumen = combo.fold<int>(0, (acc, e) => acc + e.meta.volumen);
    if (volumen > 8) return false;

    // Compatibilidad declarada entre capas: si una ficha prohíbe
    // explícitamente otra pieza, se respeta.
    for (final e in combo) {
      final nota = _normalizar(e.p.compatibilidadCapas ?? '');
      if (nota.isEmpty) continue;
      for (final otra in combo) {
        if (identical(e, otra)) continue;
        final rol = otra.meta.rolEstructural;
        if (rol.isNotEmpty && nota.contains('no con $rol')) return false;
      }
    }
    return true;
  }

  // ------------------------------------------------------------------
  // Accesorios obligatorios y coherentes
  // ------------------------------------------------------------------

  _Accesorios _elegirAccesorios({
    required _Base base,
    required ContextoDia contexto,
    required List<_Pieza> relojesAptos,
    required List<_Pieza> cinturones,
    required List<_Pieza> complementos,
    required int objetivo,
  }) {
    final seleccionados = <Rol, List<_Pieza>>{};
    final pendientes = <RequisitoPendiente>[];
    final modoClasico = _modoClasico(contexto.ocasion);

    // --- Reloj: obligatorio en el 100 % de los conjuntos.
    if (relojesAptos.isNotEmpty) {
      final candidatos = relojesAptos
          .where((e) => _accesorioFormalidadOk(e, base))
          .toList();
      if (candidatos.isNotEmpty) {
        candidatos.sort((a, b) {
          final ca = _puntosReloj(a, base.shoes, contexto, objetivo);
          final cb = _puntosReloj(b, base.shoes, contexto, objetivo);
          final d = cb.compareTo(ca);
          return d != 0 ? d : a.p.id.compareTo(b.p.id);
        });
        seleccionados[Rol.reloj] = [candidatos.first];
      }
    }

    // --- Cinturón: nunca negro con marrón ni piel con ante.
    final exigeCinturon = modoClasico &&
        base.bottom.p.categoria != Categoria.bermudas &&
        base.bottom.p.categoria != Categoria.ropaDeportiva;
    _Pieza? cinturon;
    double mejorPuntos = double.negativeInfinity;
    for (final candidato in cinturones) {
      if (!_accesorioFormalidadOk(candidato, base)) continue;
      final compatibilidad = compatibilidadCuero(
        accesorio: colorDeHex(candidato.p.colorPrincipal),
        materialAccesorio: candidato.p.material,
        zapato: colorDeHex(base.shoes.p.colorPrincipal),
        materialZapato: base.shoes.p.material,
      );
      if (!compatibilidad.valido) continue;
      final puntos = compatibilidad.puntos +
          _puntosRotacion(candidato.p, contexto.fecha) * 0.4 +
          _armoniaPrendas(candidato.p, base.shoes.p) * 0.3 -
          (candidato.meta.formalidad - objetivo).abs() * 2.0;
      if (puntos > mejorPuntos ||
          (puntos == mejorPuntos &&
              cinturon != null &&
              candidato.p.id < cinturon.p.id)) {
        mejorPuntos = puntos;
        cinturon = candidato;
      }
    }
    if (cinturon != null) {
      seleccionados[Rol.cinturon] = [cinturon];
    } else if (exigeCinturon) {
      pendientes.add(const RequisitoPendiente(
        clave: 'cinturon',
        mensaje: 'Falta un cinturón a juego con el calzado',
        detalle:
            'Debe coincidir en color y acabado; negro con marrón no es válido.',
      ));
    }

    // --- Sombrero o gorra según clima y modo.
    Prenda? mejorToca(Iterable<_Pieza> candidatas) {
      final lista = candidatas.toList();
      if (lista.isEmpty) return null;
      final referencia = base.superiores.isNotEmpty
          ? base.superiores.last.p
          : base.bottom.p;
      lista.sort((a, b) {
        final pa = _armoniaPrendas(a.p, referencia) +
            _puntosRotacion(a.p, contexto.fecha) * 0.4;
        final pb = _armoniaPrendas(b.p, referencia) +
            _puntosRotacion(b.p, contexto.fecha) * 0.4;
        final d = pb.compareTo(pa);
        return d != 0 ? d : a.p.id.compareTo(b.p.id);
      });
      final mejor = lista.first;
      if (_armoniaPrendas(mejor.p, referencia) < 0) return null;
      return mejor.p;
    }

    Prenda? toca;
    RequisitoPendiente? faltaToca;
    final paseoODeporte =
        contexto.ocasion == Ocasion.paseo || contexto.ocasion == Ocasion.deporte;
    final frioCabeza = contexto.sensacion <= _umbrales.frioCabezaSensacion ||
        contexto.tempMin <= _umbrales.frioCabezaMinima;

    if (frioCabeza && modoClasico) {
      final sombreros = complementos
          .where((e) => e.p.categoria == Categoria.sombreros)
          .where((e) => _accesorioFormalidadOk(e, base))
          .toList();
      final elegido = mejorToca(sombreros);
      if (elegido != null) {
        toca = elegido;
        seleccionados[Rol.complemento] = [
          sombreros.firstWhere((e) => e.p.id == elegido.id),
        ];
      } else {
        faltaToca = const RequisitoPendiente(
          clave: 'sombrero',
          mensaje: 'Hace frío para la cabeza y falta un sombrero de invierno',
          detalle: 'Con sensación ≤ 13 °C o mínima ≤ 8 °C el sombrero entra '
              'en el conjunto.',
        );
      }
    } else if (paseoODeporte || contexto.soleadoCaluroso) {
      final gorras = complementos
          .where((e) => e.p.categoria == Categoria.gorras)
          .where((e) => _accesorioFormalidadOk(e, base))
          .toList();
      final elegido = mejorToca(gorras);
      if (elegido != null) {
        toca = elegido;
        seleccionados[Rol.complemento] = [
          gorras.firstWhere((e) => e.p.id == elegido.id),
        ];
      } else if (paseoODeporte) {
        faltaToca = const RequisitoPendiente(
          clave: 'gorra',
          mensaje: 'Falta una gorra adecuada para pasear o hacer deporte',
          detalle: 'El modo paseo y deporte pide un complemento de cabeza.',
        );
      }
    }
    // ignore: unused_local_variable
    final _ = toca;
    if (faltaToca != null) pendientes.add(faltaToca);

    return _Accesorios(seleccionados, pendientes);
  }

  double _puntosReloj(
    _Pieza reloj,
    _Pieza zapato,
    ContextoDia contexto,
    int objetivo,
  ) {
    final compat = _compatibilidadReloj(reloj.p, zapato.p);
    return compat.puntos * 0.8 +
        _puntosRotacion(reloj.p, contexto.fecha) * 0.4 +
        _armoniaPrendas(reloj.p, zapato.p) * 0.4 -
        (reloj.meta.formalidad - objetivo).abs() * 2.0;
  }

  /// Relojes válidos para el modo: clásico/piel/acero en normal y formal;
  /// deportivo/caucho/silicona en paseo y deporte.
  List<_Pieza> _relojesAptos(List<_Pieza> relojes, ContextoDia contexto) {
    return relojes.where((e) {
      final p = e.p;
      if (!_aptaTemperatura(p, contexto) || !_aptaLluvia(p)) return false;
      final material = _normalizar(p.material ?? '');
      final esPiel = material.contains('piel') || material.contains('cuero');
      final esMetal = material.contains('acero') ||
          material.contains('metal') ||
          material.contains('titanio') ||
          material.contains('oro') ||
          material.contains('plata');
      final esCaucho = material.contains('caucho') ||
          material.contains('silicona') ||
          material.contains('resina') ||
          material.contains('goma');
      return switch (contexto.ocasion) {
        Ocasion.normal || Ocasion.formal => p.estilo == Estilo.clasico ||
            p.estilo == Estilo.formal ||
            esPiel ||
            esMetal,
        Ocasion.paseo =>
          p.estilo == Estilo.deportivo || p.estilo == Estilo.casual || esCaucho,
        Ocasion.deporte => p.estilo == Estilo.deportivo || esCaucho,
      };
    }).toList();
  }

  CompatibilidadCuero _compatibilidadReloj(Prenda reloj, Prenda zapato) {
    final material = _normalizar(reloj.material ?? '');
    final esMetal = material.contains('acero') ||
        material.contains('metal') ||
        material.contains('titanio') ||
        material.contains('oro') ||
        material.contains('plata');
    final familiaReloj = familiaDeColor(colorDeHex(reloj.colorPrincipal));
    // Acero, metal o gamuza gris admiten tanto zapato negro como marrón.
    if (esMetal ||
        familiaReloj == FamiliaColor.gris ||
        familiaReloj == FamiliaColor.plata) {
      return const CompatibilidadCuero(
        valido: true,
        puntos: 10,
        motivo: 'reloj neutro: admite negro y marrón',
      );
    }
    final compat = compatibilidadCuero(
      accesorio: colorDeHex(reloj.colorPrincipal),
      materialAccesorio: reloj.material,
      zapato: colorDeHex(zapato.colorPrincipal),
      materialZapato: zapato.material,
      exigirAcabado: false,
    );
    // En el reloj el acabado no bloquea: solo pondera. Un reloj de piel
    // negra prioriza zapato negro; piel marrón prioriza marrón.
    final ajuste = compat.valido ? 6.0 : -12.0;
    return CompatibilidadCuero(
      valido: true,
      puntos: compat.puntos * 0.9 + ajuste,
      motivo: compat.motivo,
    );
  }

  // ------------------------------------------------------------------
  // Puntuación multicriterio (criterios blandos)
  // ------------------------------------------------------------------

  (double, List<String>) _puntuar({
    required _Base base,
    required Map<Rol, List<_Pieza>> accesorios,
    required ContextoDia contexto,
    required int objetivo,
    required List<Set<int>> combinacionesRecientes,
    required Set<Set<int>> evitar,
    PerfilEstilo? perfil,
    required Set<Set<int>> combinacionesRechazadas,
    required Set<Set<int>> combinacionesGustadas,
  }) {
    final principales = <_Pieza>[
      ...base.superiores,
      base.bottom,
      base.shoes,
    ];
    final accesoriosLista =
        accesorios.values.expand((l) => l).toList(growable: false);
    final todas = <_Pieza>[...principales, ...accesoriosLista];
    final razones = <String>[];

    double puntos = 0;

    // 1. Rotación, formalidad, estación, favoritos y perfil por prenda.
    for (final e in todas) {
      final p = e.p;
      final esAccesorio = e.rol != Rol.parteSuperior &&
          e.rol != Rol.parteInferior &&
          e.rol != Rol.calzado &&
          e.rol != Rol.abrigo;
      puntos += _puntosRotacion(p, contexto.fecha) * (esAccesorio ? 0.5 : 1.0);
      final diff = (e.meta.formalidad - objetivo).abs();
      if (diff > 2) {
        puntos -= 55;
      } else {
        puntos -= diff * (esAccesorio ? 3.0 : 6.0);
      }
      if (p.estaciones.isNotEmpty && !p.estaciones.contains(contexto.estacion)) {
        puntos -= 8;
      }
      if (p.favorita) puntos += 10;
      if (perfil != null) {
        final colorP = colorDeHex(p.colorPrincipal);
        if (perfil.coloresEvitar.any((c) => coloresParecidos(c, colorP))) {
          puntos -= 15;
        }
        if (perfil.coloresFavoritos.any((c) => coloresParecidos(c, colorP))) {
          puntos += 5;
        }
        if (perfil.estilosPreferidos.contains(p.estilo)) puntos += 6;
      }
      puntos += _puntosEstiloOcasion(p.estilo, contexto.ocasion);
    }
    if (todas.where((e) => e.p.favorita).length >= 3) puntos -= 8;
    if (todas.any((e) => e.p.favorita)) {
      razones.add('Incluye prendas que has marcado como favoritas.');
    }
    if (perfil != null && perfil.estilosPreferidos.isNotEmpty) {
      final preferidos = todas
          .where((e) => perfil.estilosPreferidos.contains(e.p.estilo))
          .length;
      if (preferidos >= 2) {
        razones.add('Encaja con tus estilos preferidos ($preferidos prendas).');
      }
    }

    // 2. Afinidad de estilos entre piezas.
    final topExternoPieza = base.superiores.isNotEmpty
        ? base.superiores.last
        : base.bottom;
    for (final par in [
      (topExternoPieza.p.estilo, base.shoes.p.estilo),
      if (base.superiores.any((e) => e.rol == Rol.abrigo))
        (
          topExternoPieza.p.estilo,
          base.superiores
              .lastWhere((e) => e.rol == Rol.abrigo,
                  orElse: () => topExternoPieza)
              .p
              .estilo
        ),
      if (base.superiores.any((e) => e.rol == Rol.abrigo))
        (
          base.shoes.p.estilo,
          base.superiores
              .lastWhere((e) => e.rol == Rol.abrigo,
                  orElse: () => topExternoPieza)
              .p
              .estilo
        ),
    ]) {
      puntos += _estiloPuntos[par] ?? 0;
    }

    // 3. Armonía cromática (teoría del color: pares, contraste vertical,
    //    proporción de acentos y secundarios).
    double armonia = 0;
    final sups = base.superiores;
    for (final s in sups) {
      armonia += _armoniaPrendas(s.p, base.bottom.p) * 1.1;
      armonia += _armoniaPrendas(s.p, base.shoes.p) * 0.7;
    }
    armonia += _armoniaPrendas(base.bottom.p, base.shoes.p) * 1.1;
    for (var i = 1; i < sups.length; i++) {
      armonia += _armoniaPrendas(sups[i - 1].p, sups[i].p) * 1.4;
    }
    puntos += armonia * 3.2;
    puntos += bonificacionContrasteVertical(
      colorDeHex(topExternoPieza.p.colorPrincipal),
      colorDeHex(base.bottom.p.colorPrincipal),
    );

    final coloresPrincipales = <Color>[
      for (final e in principales) colorDeHex(e.p.colorPrincipal),
    ];
    final acentos = numeroAcentos(coloresPrincipales);
    if (acentos > 2) puntos -= (acentos - 2) * 7.0;

    // Accesorios: armonía con su referencia y compatibilidad específica.
    for (final entrada in accesorios.entries) {
      final ref = entrada.key == Rol.complemento
          ? topExternoPieza.p
          : base.shoes.p;
      for (final acc in entrada.value) {
        puntos += _armoniaPrendas(acc.p, ref) * 0.5;
        if (entrada.key == Rol.reloj) {
          puntos += _compatibilidadReloj(acc.p, base.shoes.p).puntos * 0.7;
        } else if (entrada.key == Rol.cinturon) {
          final comp = compatibilidadCuero(
            accesorio: colorDeHex(acc.p.colorPrincipal),
            materialAccesorio: acc.p.material,
            zapato: colorDeHex(base.shoes.p.colorPrincipal),
            materialZapato: base.shoes.p.material,
          );
          puntos += comp.puntos * 0.7;
        }
      }
    }

    // 4. Materiales, tejidos y temporada.
    puntos += _puntosMateriales(principales, contexto);

    // 5. Silueta y volumen (sin imponer una única silueta).
    puntos += _puntosSilueta(principales);

    // 6. Meteorología: lluvia y viento.
    if (contexto.llueve) {
      final zapato = '${base.shoes.p.nombre} ${base.shoes.p.subcategoria} '
              '${base.shoes.p.material ?? ''}'
          .toLowerCase();
      if (zapato.contains('bota') ||
          zapato.contains('trekking') ||
          zapato.contains('impermeable') ||
          zapato.contains('gore')) {
        puntos += 8;
      }
      final tieneImpermeable = base.superiores
          .any((e) => e.meta.esImpermeable || e.p.material != null &&
              _normalizar(e.p.material!).contains('impermeable'));
      if (tieneImpermeable) puntos += 6;
    }
    if (contexto.viento >= _umbrales.vientoFuerte) {
      for (final e in base.superiores.where((e) => e.meta.nivelCapa >= 3)) {
        if (e.meta.puedeCerrada) puntos += 4;
        if (!e.meta.puedeAbierta) puntos -= 3;
      }
    }
    // Hora del día: por la noche se valora algo más la capa exterior si
    // existe; al mediodía no se premia abrigo.
    final hora = contexto.fecha.hour;
    if (hora >= 20 || hora < 7) {
      if (base.superiores.any((e) => e.meta.nivelCapa >= 3) &&
          contexto.tempActual < 18) {
        puntos += 1.5;
      }
    }

    // 7. Ocasión: afinidad de formalidad global (ya filtrada como dura) y
    //    de estilo del conjunto.
    final formalidadMedia =
        todas.map((e) => e.meta.formalidad).reduce((a, b) => a + b) /
            todas.length;
    puntos -= (formalidadMedia - objetivo).abs() * 3.0;

    // 8. Aprendizaje por valoraciones del usuario.
    final ids = todas.map((e) => e.p.id).toSet();
    if (combinacionesRechazadas
        .any((r) => r.length == ids.length && r.containsAll(ids))) {
      puntos -= 70;
      razones.add('Evito una combinación parecida a otra que rechazaste.');
    }
    if (combinacionesGustadas
        .any((g) => g.length == ids.length && g.containsAll(ids))) {
      puntos += 25;
      razones.add('Parecida a una combinación que te gustó.');
    }

    // 9. Repetición reciente y rotación por piezas concretas.
    final exacta = evitar.any((e) => e.containsAll(ids)) ||
        combinacionesRecientes
            .any((r) => r.length == ids.length && r.containsAll(ids));
    if (exacta) puntos -= _pesoRepeticionExacta;
    final nucleo = {topExternoPieza.p.id, base.bottom.p.id, base.shoes.p.id};
    final nucleoRepetido = combinacionesRecientes.any(
      (r) => r.containsAll(nucleo) && r.length >= nucleo.length,
    );
    if (nucleoRepetido) puntos -= _pesoRepeticionNucleo;
    for (final e in todas) {
      final usosRecientes =
          combinacionesRecientes.where((r) => r.contains(e.p.id)).length;
      if (usosRecientes > 0) {
        puntos -= usosRecientes * _pesoItemReciente;
      }
    }
    if (!exacta && !nucleoRepetido && combinacionesRecientes.isNotEmpty) {
      puntos += 4;
    }

    return (puntos, razones);
  }

  double _puntosMateriales(List<_Pieza> principales, ContextoDia contexto) {
    double puntos = 0;
    final mats = principales.map((e) => e.meta.materialFamilia).toList();
    final band = _banda(_tempEfectiva(contexto));
    for (final e in principales) {
      final m = e.meta.materialFamilia;
      final esInferior = e.rol == Rol.parteInferior;
      final esSuperior = e.rol == Rol.parteSuperior;
      // Temporada/temperatura: lino y tejidos muy ligeros en frío; lana,
      // piel o ante en calor.
      if (band == _BandaTermica.frio || band == _BandaTermica.fresco) {
        if (m == FamiliaMaterial.lino && (esSuperior || esInferior)) {
          puntos -= 8;
        }
      }
      if (band == _BandaTermica.calor) {
        if (m == FamiliaMaterial.lana ||
            m == FamiliaMaterial.piel ||
            m == FamiliaMaterial.ante ||
            m == FamiliaMaterial.punto) {
          puntos -= 8;
        }
      }
      if (contexto.ocasion == Ocasion.formal &&
          (m == FamiliaMaterial.tecnico ||
              m == FamiliaMaterial.sintetico) &&
          (esSuperior || esInferior)) {
        puntos -= 6;
      }
      if (contexto.ocasion == Ocasion.deporte &&
          (m == FamiliaMaterial.lana ||
              m == FamiliaMaterial.piel ||
              m == FamiliaMaterial.ante) &&
          (esSuperior || esInferior)) {
        puntos -= 5;
      }
    }
    // Mezclas de textura/grosor poco compatibles.
    final hayLino = mats.contains(FamiliaMaterial.lino);
    final hayLanaGruesa = principales.any((e) =>
        e.meta.materialFamilia == FamiliaMaterial.lana &&
        e.meta.aislamiento >= 3);
    if (hayLino && hayLanaGruesa) puntos -= 7;
    final hayPiel = mats.contains(FamiliaMaterial.piel);
    final hayTecnico = mats.contains(FamiliaMaterial.tecnico);
    if (hayPiel && hayTecnico) puntos -= 4;
    // Cuero liso con ante en prendas principales: acabados distintos.
    final hayAnte = mats.contains(FamiliaMaterial.ante);
    if (hayPiel && hayAnte) puntos -= 6;
    // Coherencia de grosor: todas las capas muy ligeras o todas de abrigo.
    final aislamientos = principales
        .where((e) =>
            e.rol == Rol.parteSuperior || e.rol == Rol.parteInferior)
        .map((e) => e.meta.aislamiento)
        .toList();
    if (aislamientos.length >= 2) {
      final maxA = aislamientos.reduce(math.max);
      final minA = aislamientos.reduce(math.min);
      if (maxA - minA >= 3) puntos -= 4;
    }
    return puntos;
  }

  double _puntosSilueta(List<_Pieza> principales) {
    double puntos = 0;
    final superiores = principales
        .where((e) => e.rol == Rol.parteSuperior)
        .toList();
    final inferior = principales.firstWhere(
      (e) => e.rol == Rol.parteInferior,
      orElse: () => principales.first,
    );
    final volumenSup = superiores.isEmpty
        ? 0
        : superiores.map((e) => e.meta.volumen).reduce(math.max);
    final volumenInf = inferior.meta.volumen;
    // No se impone una silueta: se premia una proporción equilibrada y se
    // penalizan los extremos desproporcionados.
    if ((volumenSup - volumenInf).abs() <= 1) {
      puntos += 3;
    } else if (volumenSup == 3 && volumenInf == 0) {
      puntos -= 2;
    } else if (volumenSup == 0 && volumenInf == 3) {
      puntos -= 2;
    }
    final totalVolumen = principales.fold<int>(
      0,
      (acc, e) =>
          acc +
          (e.rol == Rol.parteSuperior || e.rol == Rol.parteInferior ||
                  e.rol == Rol.abrigo
              ? e.meta.volumen
              : 0),
    );
    if (totalVolumen >= 8) puntos -= 4;
    // Estructuras muy rígidas en todas las piezas a la vez resultan
    // acartonadas; mezclar una estructurada con fluidas es coherente.
    final estructuradas = principales
        .where((e) => e.meta.estructura == EstructuraPrenda.estructurada)
        .length;
    if (estructuradas >= 3) puntos -= 2;
    return puntos;
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  static bool _modoClasico(Ocasion o) =>
      o == Ocasion.normal || o == Ocasion.formal;

  double _puntosEstiloOcasion(Estilo estilo, Ocasion ocasion) {
    return switch (ocasion) {
      Ocasion.formal => switch (estilo) {
          Estilo.formal => 8,
          Estilo.clasico => 6,
          Estilo.casual => -5,
          Estilo.callejero => -9,
          Estilo.deportivo => -16,
        },
      Ocasion.normal => switch (estilo) {
          Estilo.casual => 4,
          Estilo.clasico => 4,
          Estilo.callejero => 1,
          Estilo.formal => 0,
          Estilo.deportivo => -2,
        },
      Ocasion.paseo => switch (estilo) {
          Estilo.casual => 4,
          Estilo.callejero => 3,
          Estilo.deportivo => 3,
          Estilo.clasico => 1,
          Estilo.formal => -4,
        },
      Ocasion.deporte => switch (estilo) {
          Estilo.deportivo => 8,
          Estilo.casual => 2,
          Estilo.callejero => 1,
          Estilo.clasico => -6,
          Estilo.formal => -10,
        },
    };
  }

  /// Armonía entre dos prendas, considerando color principal y secundarios.
  double _armoniaPrendas(Prenda a, Prenda b) {
    final base = puntuacionArmoniaColor(
        colorDeHex(a.colorPrincipal), colorDeHex(b.colorPrincipal));
    final secundariosA = coloresSecundariosDe(a.coloresSecundarios);
    final secundariosB = coloresSecundariosDe(b.coloresSecundarios);
    if (secundariosA.isEmpty && secundariosB.isEmpty) return base;
    var mejor = base;
    for (final sa in secundariosA) {
      mejor = math.max(
          mejor, puntuacionArmoniaColor(sa, colorDeHex(b.colorPrincipal)));
      for (final sb in secundariosB) {
        mejor = math.max(mejor, puntuacionArmoniaColor(sa, sb));
      }
    }
    for (final sb in secundariosB) {
      mejor = math.max(
          mejor, puntuacionArmoniaColor(colorDeHex(a.colorPrincipal), sb));
    }
    return base * 0.5 + mejor * 0.5;
  }

  bool _aptaTemperatura(Prenda p, ContextoDia c) {
    final max = p.tempMax ?? 45;
    final min = p.tempMin ?? -20;
    return max >= (c.tempMin - 3) && min <= (c.tempMax + 3);
  }

  bool _aptaLluvia(Prenda p) {
    final sub = _normalizar(p.subcategoria);
    if (p.categoria == Categoria.calzado &&
        (sub.contains('sandal') || sub.contains('chancla'))) {
      return false;
    }
    final material = _normalizar(p.material ?? '');
    final textura = _normalizar(p.textura ?? '');
    for (final m in [material, textura]) {
      if (m.contains('ante') ||
          m.contains('serraje') ||
          m.contains('gamuza') ||
          m.contains('suede') ||
          m.contains('nubuck')) {
        return false;
      }
    }
    return true;
  }

  bool _esShortDeportivo(Prenda p) {
    if (p.categoria != Categoria.ropaDeportiva) return false;
    final sub = _normalizar(p.subcategoria);
    return sub.contains('short') || sub.contains('culotte');
  }

  /// Rotación: prioriza lo que lleva más tiempo sin usarse. El margen está
  /// acotado para que nunca compense una combinación cromáticamente
  /// incoherente.
  double _puntosRotacion(Prenda p, DateTime referencia) {
    if (p.vecesUsado == 0) return 20;
    final dias = p.ultimoUso == null
        ? 60
        : referencia.difference(p.ultimoUso!).inDays;
    var puntos = (dias / 60 * 12).clamp(0, 12).toDouble();
    puntos += math.max(0, 8 - 2 * p.vecesUsado);
    if (p.ultimoUso != null &&
        referencia.difference(p.ultimoUso!).inDays < 2) {
      puntos -= 8;
    }
    return puntos;
  }

  bool _esRepeticion(
    Set<int> ids,
    List<Set<int>> recientes,
    Set<Set<int>> evitar,
  ) {
    if (evitar.any((e) => e.containsAll(ids))) return true;
    return recientes.any((r) => r.containsAll(ids));
  }

  static String _normalizar(String s) {
    const mapa = {
      'á': 'a',
      'é': 'e',
      'í': 'i',
      'ó': 'o',
      'ú': 'u',
      'ü': 'u',
      'ñ': 'n',
    };
    var salida = s.toLowerCase();
    for (final e in mapa.entries) {
      salida = salida.replaceAll(e.key, e.value);
    }
    return salida;
  }

  String _claveOrdenada(
    _Base base,
    Map<Rol, List<_Pieza>> accesorios,
  ) {
    final ids = <int>[
      ...base.superiores.map((e) => e.p.id),
      base.bottom.p.id,
      base.shoes.p.id,
      for (final l in accesorios.values) ...l.map((e) => e.p.id),
    ]..sort();
    return ids.join(',');
  }

  static const _estiloPuntos = <(Estilo, Estilo), double>{
    (Estilo.deportivo, Estilo.formal): -30,
    (Estilo.formal, Estilo.deportivo): -30,
    (Estilo.callejero, Estilo.formal): -20,
    (Estilo.formal, Estilo.callejero): -20,
    (Estilo.deportivo, Estilo.casual): 4,
    (Estilo.casual, Estilo.deportivo): 4,
    (Estilo.clasico, Estilo.formal): 6,
    (Estilo.formal, Estilo.clasico): 6,
    (Estilo.casual, Estilo.casual): 6,
    (Estilo.clasico, Estilo.clasico): 4,
  };
}

class _Pieza {
  _Pieza(this.p, this.meta, this.rol);

  final Prenda p;
  final MetadatosPrenda meta;
  final Rol rol;
}

class _Base {
  _Base(this.superiores, this.bottom, this.shoes);

  /// Capas superiores (incluye exteriores) ordenadas de interior a exterior.
  final List<_Pieza> superiores;
  final _Pieza bottom;
  final _Pieza shoes;
}

class _Accesorios {
  _Accesorios(this.porRol, this.pendientes);

  final Map<Rol, List<_Pieza>> porRol;
  final List<RequisitoPendiente> pendientes;
}

class _TermicoResultado {
  _TermicoResultado(this.hardOk, this.pendientes);

  final bool hardOk;
  final List<RequisitoPendiente> pendientes;
}

class _CtxTermico {
  _CtxTermico({
    required this.band,
    required this.tempEfectiva,
    required this.coatJustificado,
    required this.hayNivel1,
    required this.hayNivel2,
    required this.hayNivel2o3,
    required this.hayNivel4,
    required this.hayExterior,
    required this.vientoFuerte,
  });

  final _BandaTermica band;
  final double tempEfectiva;
  final bool coatJustificado;
  final bool hayNivel1;
  final bool hayNivel2;
  final bool hayNivel2o3;
  final bool hayNivel4;
  final bool hayExterior;
  final bool vientoFuerte;
}

class _Evaluacion {
  _Evaluacion({
    required this.base,
    required this.accesorios,
    required this.puntuacion,
    required this.pendientesTermicos,
    required this.clave,
  });

  final _Base base;
  final _Accesorios accesorios;
  final double puntuacion;
  final List<RequisitoPendiente> pendientesTermicos;
  final String clave;

  /// Mayor puntuación gana; a igualdad, menor clave ordenada de ids
  /// (desempate determinista, sin aleatoriedad).
  bool mejorQue(_Evaluacion otra) {
    final c = puntuacion.compareTo(otra.puntuacion);
    if (c != 0) return c > 0;
    return clave.compareTo(otra.clave) < 0;
  }
}
