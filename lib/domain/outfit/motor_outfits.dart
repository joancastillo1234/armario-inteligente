import 'dart:math' as math;

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../models/enums.dart';
import 'capas.dart';
import 'perfil_estilo.dart';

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
  });

  final DateTime fecha;
  final double tempActual;
  final double tempMin;
  final double tempMax;
  final double sensacion;
  final int probLluvia;
  final double viento;
  final Ocasion ocasion;

  /// Verdadero cuando se usa una estimación estacional por no haber
  /// conexión ni datos guardados.
  final bool sinDatosMeteo;

  double get tempMedia => (tempMin + tempMax) / 2;

  bool get llueve => probLluvia >= 50;
  bool get haceFrio => tempActual <= 14 || tempMin <= 8;
  bool get frioCabeza => sensacion <= 13 || tempMin <= 8;
  bool get soleadoCaluroso => tempMax >= 24 && !llueve;
  bool get calor => tempMedia >= 26;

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
/// explicación útil para que decida (añadir la prenda, cambiar de modo o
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

/// Motor local de reglas y puntuación para crear outfits.
///
/// Dos niveles, en este orden:
///
/// **Nivel A — restricciones obligatorias** (nunca se incumplen en
/// silencio): reloj en todos los modos, cinturón a juego con el zapato,
/// abrigo con frío, sombrero/gorra según clima y modo, camisa bajo jersey de
/// cuello pico o cárdigan. Si no se pueden cumplir, el conjunto se devuelve
/// marcado como incompleto con los requisitos pendientes.
///
/// **Nivel B — preferencias**: rotación de todo el armario, armonía
/// cromática, formalidad, estilo, favoritos, valoraciones, meteorología y
/// evitación de combinaciones recientes.
class MotorOutfits {
  MotorOutfits({math.Random? aleatorio})
      : _aleatorio = aleatorio ?? math.Random();

  final math.Random _aleatorio;

  static const int _maxTops = 6;
  static const int _maxBottoms = 6;
  static const int _maxShoes = 5;
  static const int _maxAbrigos = 4;

  // ------------------------------------------------------------------
  // API pública
  // ------------------------------------------------------------------

  /// Explica qué falta en el armario para poder componer un conjunto.
  ///
  /// Se usa cuando [generar] devuelve `null` (no hay parte superior,
  /// inferior o calzado utilizable).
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
    if (contexto.haceFrio &&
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
  /// Devuelve `null` solo cuando no hay base suficiente (parte superior,
  /// inferior o calzado); [diagnosticarArmario] explica qué falta. Cuando la
  /// base existe pero no se pueden cumplir requisitos obligatorios, devuelve
  /// un conjunto con [ConjuntoSugerido.pendientes].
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
    // 0. Prendas descartadas por el usuario o no disponibles.
    final utiles = disponibles
        .where((p) => !p.enDescarte)
        .where((p) => p.disponibilidad == Disponibilidad.disponible ||
            p.disponibilidad == Disponibilidad.enUso)
        .toList(growable: false);

    // 1. Reparto por rol (la ropa deportiva se decide por subcategoría).
    final porRol = <Rol, List<Prenda>>{};
    for (final p in utiles) {
      final rol =
          p.categoria.rolPara(contexto.ocasion, subcategoria: p.subcategoria);
      porRol.putIfAbsent(rol, () => []).add(p);
    }

    final superiores = porRol[Rol.parteSuperior] ?? const <Prenda>[];
    final inferiores = porRol[Rol.parteInferior] ?? const <Prenda>[];
    final zapatosPool = porRol[Rol.calzado] ?? const <Prenda>[];
    final abrigosPool = porRol[Rol.abrigo] ?? const <Prenda>[];
    final relojesPool = porRol[Rol.reloj] ?? const <Prenda>[];
    final cinturonesPool = porRol[Rol.cinturon] ?? const <Prenda>[];
    final complementosPool = porRol[Rol.complemento] ?? const <Prenda>[];

    // 2. Capas superiores: la camisa bajo jersey de pico o cárdigan es una
    //    restricción, no una preferencia.
    final modoClasico = _modoClasico(contexto.ocasion);
    final camisas = superiores
        .where((p) =>
            capaDe(p) == Capa.camisa &&
            _aptaTemperatura(p, contexto) &&
            _aptaLluvia(p))
        .toList();
    final combosSuperiores = <List<Prenda>>[];
    var algunJerseyExigeCamisa = false;
    for (final p in superiores) {
      if (!_aptaTemperatura(p, contexto) || !_aptaLluvia(p)) continue;
      final capa = capaDe(p);
      if (capa == Capa.camisa || capa == Capa.base) {
        combosSuperiores.add([p]);
        continue;
      }
      final exigeCamisa = _exigeCamisaDebajo(p) && modoClasico;
      if (!exigeCamisa) {
        combosSuperiores.add([p]);
        continue;
      }
      algunJerseyExigeCamisa = true;
      for (final camisa in camisas.where((c) => c.id != p.id)) {
        combosSuperiores.add([camisa, p]);
      }
    }
    final faltanCamisas = combosSuperiores.isEmpty && algunJerseyExigeCamisa;

    // 3. Parte inferior: con calor se priorizan bermudas si existen.
    var inferioresValidos = inferiores
        .where((p) => _aptaTemperatura(p, contexto) && _aptaLluvia(p))
        .toList();
    if (contexto.calor &&
        inferioresValidos.any((p) => p.categoria == Categoria.bermudas)) {
      inferioresValidos = inferioresValidos
          .where((p) => p.categoria == Categoria.bermudas)
          .toList();
    }

    // 4. Calzado.
    final zapatos = zapatosPool
        .where((p) => _aptaTemperatura(p, contexto) && _aptaLluvia(p))
        .toList();

    if (combosSuperiores.isEmpty ||
        inferioresValidos.isEmpty ||
        zapatos.isEmpty) {
      return null;
    }

    final tops = _ordenarPorPreferencia(combosSuperiores);
    final bottoms = _ordenarPrendas(inferioresValidos, contexto, perfil);
    final zapatosOrdenados = _ordenarPrendas(zapatos, contexto, perfil);
    final abrigos = _ordenarPrendas(
      abrigosPool
          .where((p) => _aptaTemperatura(p, contexto) && _aptaLluvia(p))
          .toList(),
      contexto,
      perfil,
    );

    // 5. Explicaciones meteorológicas.
    final explicaciones = <String>[];
    if (contexto.sinDatosMeteo) {
      explicaciones.add('Sin conexión: uso la estación del año como '
          'referencia hasta poder actualizar el tiempo.');
    }
    if (contexto.llueve) {
      explicaciones.add('Lluvia probable (${contexto.probLluvia} %): '
          'evito ante y suelas delicadas.');
    }
    if (contexto.haceFrio) {
      explicaciones.add('Hace frío: el abrigo es obligatorio, no opcional.');
    } else if (contexto.calor) {
      explicaciones.add('Día caluroso: priorizo tejidos ligeros.');
    }

    // 6. Requisitos que dependen del armario, no de la combinación.
    final pendientesGlobales = <RequisitoPendiente>[];
    if (faltanCamisas) {
      pendientesGlobales.add(const RequisitoPendiente(
        clave: 'camisa',
        mensaje: 'Falta una camisa bajo el jersey de cuello pico o el cárdigan',
        detalle:
            'Añade una camisa para poder usar esa capa en modo normal o formal.',
      ));
    }
    final abrigoObligatorio = contexto.haceFrio;
    if (abrigoObligatorio && abrigos.isEmpty) {
      pendientesGlobales.add(const RequisitoPendiente(
        clave: 'abrigo',
        mensaje: 'Hace frío y no hay abrigo ni chaqueta disponible',
        detalle: 'El conjunto se muestra sin capa exterior hasta que añadas una.',
      ));
    }
    if (_relojesAptos(relojesPool, contexto).isEmpty) {
      final que = switch (contexto.ocasion) {
        Ocasion.normal || Ocasion.formal => 'un reloj clásico, de piel o de acero',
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

    // 7. Combinaciones base.
    final bases = <_Base>[];
    final topC = tops.take(_maxTops).toList();
    final botC = bottoms.take(_maxBottoms).toList();
    final zapC = zapatosOrdenados.take(_maxShoes).toList();
    final abrC = abrigos.take(_maxAbrigos).toList();
    final abrigoOpcional = !abrigoObligatorio && contexto.tempMedia < 22;

    for (final capas in topC) {
      for (final bottom in botC) {
        for (final zapato in zapC) {
          if (abrigoObligatorio && abrC.isNotEmpty) {
            for (final abrigo in abrC) {
              bases.add(_Base(capas, bottom, zapato, abrigo));
            }
          } else if (abrigoOpcional && abrC.isNotEmpty) {
            bases.add(_Base(capas, bottom, zapato, null));
            for (final abrigo in abrC.take(2)) {
              bases.add(_Base(capas, bottom, zapato, abrigo));
            }
          } else {
            bases.add(_Base(capas, bottom, zapato, null));
          }
        }
      }
    }
    if (bases.isEmpty) return null;

    // 8. Selección de accesorios y puntuación.
    var objetivo = contexto.ocasion.formalidadObjetivo;
    if (perfil?.formalidadHabitual != null) {
      objetivo = ((objetivo + perfil!.formalidadHabitual!) / 2).round();
    }

    final evaluadas = <(_Base, _SeleccionAccesorios, double, List<String>)>[];
    for (final base in bases) {
      final accesorios = _elegirAccesorios(
        base: base,
        contexto: contexto,
        relojes: relojesPool,
        cinturones: cinturonesPool,
        complementos: complementosPool,
        perfil: perfil,
      );
      final (puntos, razones) = _puntuar(
        base: base,
        accesorios: accesorios.seleccionados,
        contexto: contexto,
        objetivo: objetivo,
        combinacionesRecientes: combinacionesRecientes,
        evitar: evitar,
        perfil: perfil,
        combinacionesRechazadas: combinacionesRechazadas,
        combinacionesGustadas: combinacionesGustadas,
      );
      evaluadas.add((base, accesorios, puntos, razones));
    }
    evaluadas.sort((a, b) => b.$3.compareTo(a.$3));

    final limite = evaluadas.first.$3 - 3;
    final empatadas = evaluadas.where((e) => e.$3 >= limite).take(5).toList();
    final elegida = empatadas.length > 1
        ? empatadas[_aleatorio.nextInt(empatadas.length)]
        : evaluadas.first;
    final (base, accesorios, puntos, razones) = elegida;

    // 9. Montaje del resultado con el orden canónico de capas.
    final porRolFinal = <Rol, List<Prenda>>{
      Rol.parteSuperior: List<Prenda>.from(base.capas),
      Rol.parteInferior: [base.bottom],
      Rol.calzado: [base.shoes],
      if (base.abrigo != null) Rol.abrigo: [base.abrigo!],
      for (final entrada in accesorios.seleccionados.entries)
        entrada.key: [entrada.value],
    };

    final pendientes = <RequisitoPendiente>[
      ...pendientesGlobales,
      ...accesorios.pendientes,
    ];
    explicaciones.addAll(razones.take(5));
    if (pendientes.isEmpty) {
      explicaciones.add('Conjunto completo: reloj, calzado y capas en orden.');
    } else {
      explicaciones.add('Conjunto incompleto: faltan ${pendientes.length} '
          'requisito(s) de sastrería.');
    }

    final repetida = _esRepeticion(porRolFinal, combinacionesRecientes, evitar);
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
  // Nivel A: accesorios obligatorios
  // ------------------------------------------------------------------

  _SeleccionAccesorios _elegirAccesorios({
    required _Base base,
    required ContextoDia contexto,
    required List<Prenda> relojes,
    required List<Prenda> cinturones,
    required List<Prenda> complementos,
    PerfilEstilo? perfil,
  }) {
    final seleccionados = <Rol, Prenda>{};
    final pendientes = <RequisitoPendiente>[];
    final modoClasico = _modoClasico(contexto.ocasion);

    // --- Reloj: obligatorio en el 100 % de los conjuntos.
    final relojesAptos = _relojesAptos(relojes, contexto);
    if (relojesAptos.isNotEmpty) {
      final ordenados = _ordenarPrendas(relojesAptos, contexto, perfil);
      ordenados.sort((a, b) {
        final ca = _compatibilidadReloj(a, base.shoes).puntos +
            _armoniaPrendas(a, base.shoes) * 0.4;
        final cb = _compatibilidadReloj(b, base.shoes).puntos +
            _armoniaPrendas(b, base.shoes) * 0.4;
        final diferencia = cb.compareTo(ca);
        return diferencia != 0 ? diferencia : a.id.compareTo(b.id);
      });
      seleccionados[Rol.reloj] = ordenados.first;
    }

    // --- Cinturón: obligatorio en modos clásicos con pantalón de vestir.
    final exigeCinturon = modoClasico &&
        base.bottom.categoria != Categoria.bermudas &&
        base.bottom.categoria != Categoria.ropaDeportiva;
    Prenda? cinturon;
    for (final candidato in _ordenarPrendas(cinturones, contexto, perfil)) {
      final compatibilidad = compatibilidadCuero(
        accesorio: colorDeHex(candidato.colorPrincipal),
        materialAccesorio: candidato.material,
        zapato: colorDeHex(base.shoes.colorPrincipal),
        materialZapato: base.shoes.material,
      );
      if (compatibilidad.valido) {
        cinturon = candidato;
        break;
      }
    }
    if (cinturon != null) {
      seleccionados[Rol.cinturon] = cinturon;
    } else if (exigeCinturon) {
      pendientes.add(const RequisitoPendiente(
        clave: 'cinturon',
        mensaje: 'Falta un cinturón a juego con el calzado',
        detalle:
            'Debe coincidir en color y acabado; negro con marrón no es válido.',
      ));
    }

    // --- Sombrero o gorra según clima y modo.
    final complementosAptos =
        complementos.where((p) => _aptaTemperatura(p, contexto)).toList();
    Prenda? toca;
    RequisitoPendiente? faltaToca;
    final paseoODeporte = contexto.ocasion == Ocasion.paseo ||
        contexto.ocasion == Ocasion.deporte;

    if (contexto.frioCabeza && modoClasico) {
      final sombreros = complementosAptos
          .where((p) => p.categoria == Categoria.sombreros)
          .toList();
      toca = _mejorToca(sombreros, base);
      if (toca == null) {
        faltaToca = const RequisitoPendiente(
          clave: 'sombrero',
          mensaje: 'Hace frío para la cabeza y falta un sombrero de invierno',
          detalle: 'Con sensación ≤ 13 °C o mínima ≤ 8 °C el sombrero entra '
              'en el conjunto.',
        );
      }
    } else if (paseoODeporte || contexto.soleadoCaluroso) {
      final gorras =
          complementosAptos.where((p) => p.categoria == Categoria.gorras).toList();
      toca = _mejorToca(gorras, base);
      if (toca == null && paseoODeporte) {
        faltaToca = const RequisitoPendiente(
          clave: 'gorra',
          mensaje: 'Falta una gorra adecuada para pasear o hacer deporte',
          detalle: 'El modo paseo y deporte pide un complemento de cabeza.',
        );
      }
    }
    if (toca != null) {
      seleccionados[Rol.complemento] = toca;
    }
    if (faltaToca != null) pendientes.add(faltaToca);

    return _SeleccionAccesorios(seleccionados, pendientes);
  }

  /// Relojes válidos para el modo: clásico/piel/acero en normal y formal;
  /// deportivo/caucho/silicona en paseo y deporte.
  List<Prenda> _relojesAptos(List<Prenda> relojes, ContextoDia contexto) {
    return relojes.where((p) {
      if (!_aptaTemperatura(p, contexto) || !_aptaLluvia(p)) return false;
      final material = (p.material ?? '').toLowerCase();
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
        Ocasion.normal || Ocasion.formal =>
          p.estilo == Estilo.clasico || p.estilo == Estilo.formal ||
              esPiel || esMetal,
        Ocasion.paseo =>
          p.estilo == Estilo.deportivo || p.estilo == Estilo.casual || esCaucho,
        Ocasion.deporte => p.estilo == Estilo.deportivo || esCaucho,
      };
    }).toList();
  }

  CompatibilidadCuero _compatibilidadReloj(Prenda reloj, Prenda zapato) {
    final compat = compatibilidadCuero(
      accesorio: colorDeHex(reloj.colorPrincipal),
      materialAccesorio: reloj.material,
      zapato: colorDeHex(zapato.colorPrincipal),
      materialZapato: zapato.material,
      exigirAcabado: false,
    );
    // En el reloj el acabado no bloquea: solo pondera.
    final ajuste = compat.valido ? 6.0 : -12.0;
    return CompatibilidadCuero(
      valido: true,
      puntos: compat.puntos * 0.7 + ajuste,
      motivo: compat.motivo,
    );
  }

  Prenda? _mejorToca(List<Prenda> candidatas, _Base base) {
    if (candidatas.isEmpty) return null;
    final referencia = base.abrigo ?? base.bottom;
    final ordenadas = List<Prenda>.from(candidatas)
      ..sort((a, b) {
        final pa = _armoniaPrendas(a, referencia) + _puntosRotacion(a);
        final pb = _armoniaPrendas(b, referencia) + _puntosRotacion(b);
        final diferencia = pb.compareTo(pa);
        return diferencia != 0 ? diferencia : a.id.compareTo(b.id);
      });
    final mejor = ordenadas.first;
    // No se coloca un complemento que choque con todo el conjunto.
    return _armoniaPrendas(mejor, referencia) >= 0 ? mejor : null;
  }

  // ------------------------------------------------------------------
  // Nivel B: puntuación
  // ------------------------------------------------------------------

  (double, List<String>) _puntuar({
    required _Base base,
    required Map<Rol, Prenda> accesorios,
    required ContextoDia contexto,
    required int objetivo,
    required List<Set<int>> combinacionesRecientes,
    required Set<Set<int>> evitar,
    PerfilEstilo? perfil,
    required Set<Set<int>> combinacionesRechazadas,
    required Set<Set<int>> combinacionesGustadas,
  }) {
    final prendas = <Prenda>[
      ...base.capas,
      base.bottom,
      base.shoes,
      if (base.abrigo != null) base.abrigo!,
      ...accesorios.values,
    ];

    double puntos = 0;
    final razones = <String>[];
    for (final p in prendas) {
      puntos += _puntosRotacion(p);
      puntos += _puntosFormalidad(p, objetivo);
      final estaciones = p.estaciones;
      if (estaciones.isNotEmpty && !estaciones.contains(contexto.estacion)) {
        puntos -= 10;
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
    }
    // Los favoritos no pueden monopolizar: el bonus tiene techo.
    if (prendas.where((p) => p.favorita).length >= 3) puntos -= 8;

    if (prendas.any((p) => p.favorita)) {
      razones.add('Incluye prendas que has marcado como favoritas.');
    }
    if (perfil != null && perfil.estilosPreferidos.isNotEmpty) {
      final preferidos = prendas
          .where((p) => perfil.estilosPreferidos.contains(p.estilo))
          .length;
      if (preferidos >= 2) {
        razones.add('Encaja con tus estilos preferidos ($preferidos prendas).');
      }
    }

    // Estilos afines entre capas.
    final topExterno = base.capas.last;
    for (final par in [
      (topExterno.estilo, base.shoes.estilo),
      if (base.abrigo != null) (topExterno.estilo, base.abrigo!.estilo),
      if (base.abrigo != null) (base.shoes.estilo, base.abrigo!.estilo),
    ]) {
      puntos += _estiloPuntos[par] ?? 0;
    }

    // Armonía cromática clásica entre las piezas principales.
    puntos += _armoniaPrendas(topExterno, base.bottom);
    puntos += bonificacionContrasteVertical(
      colorDeHex(topExterno.colorPrincipal),
      colorDeHex(base.bottom.colorPrincipal),
    );
    if (base.abrigo != null) {
      puntos += _armoniaPrendas(base.abrigo!, topExterno);
      puntos += _armoniaPrendas(base.abrigo!, base.bottom) * 0.6;
    }
    for (final entrada in accesorios.entries) {
      final referencia = entrada.key == Rol.complemento
          ? (base.abrigo ?? base.bottom)
          : base.shoes;
      puntos += _armoniaPrendas(entrada.value, referencia) * 0.5;
    }

    // Meteorología.
    if (contexto.llueve) {
      final sub = base.shoes.subcategoria.toLowerCase();
      if (sub.contains('bota') ||
          sub.contains('trekking') ||
          sub.contains('impermeable')) {
        puntos += 8;
      }
    }

    // Valoraciones y repeticiones, contando accesorios y camisa interior.
    final ids = prendas.map((p) => p.id).toSet();
    if (combinacionesRechazadas
        .any((r) => r.length == ids.length && r.containsAll(ids))) {
      puntos -= 35;
      razones.add('Evito una combinación parecida a otra que rechazaste.');
    }
    if (combinacionesGustadas
        .any((g) => g.length == ids.length && g.containsAll(ids))) {
      puntos += 18;
      razones.add('Parecida a una combinación que te gustó.');
    }

    if (evitar.contains(ids) ||
        combinacionesRecientes
            .any((r) => r.length == ids.length && r.containsAll(ids))) {
      puntos -= 80;
    } else {
      final nucleo = {topExterno.id, base.bottom.id, base.shoes.id};
      final repetido = combinacionesRecientes.any(
        (r) => r.containsAll(nucleo) && r.length >= nucleo.length,
      );
      if (repetido) {
        puntos -= 35;
      } else if (combinacionesRecientes.isNotEmpty) {
        puntos += 8;
      }
    }
    return (puntos, razones);
  }

  bool _esRepeticion(
    Map<Rol, List<Prenda>> porRol,
    List<Set<int>> recientes,
    Set<Set<int>> evitar,
  ) {
    final ids = porRol.values.expand((l) => l).map((p) => p.id).toSet();
    if (evitar.any((e) => e.containsAll(ids))) return true;
    return recientes.any((r) => r.containsAll(ids));
  }

  // ------------------------------------------------------------------
  // Helpers
  // ------------------------------------------------------------------

  static bool _modoClasico(Ocasion o) =>
      o == Ocasion.normal || o == Ocasion.formal;

  bool _exigeCamisaDebajo(Prenda p) {
    if (capaDe(p) == Capa.cardigan) return true;
    if (capaDe(p) != Capa.jersey) return false;
    final cuello = (p.cuello ?? '').toLowerCase();
    final nombre = '${p.nombre} ${p.subcategoria}'.toLowerCase();
    final esVuelto = cuello.contains('vuelto') ||
        cuello.contains('tortuga') ||
        cuello.contains('turtleneck') ||
        nombre.contains('cuello vuelto');
    final esMediaCremallera =
        (p.cierre ?? '').toLowerCase().contains('cremallera') ||
            nombre.contains('media cremallera') ||
            nombre.contains('half zip');
    if (esVuelto || esMediaCremallera) return false;
    return cuello.contains('pico') ||
        cuello.contains('v-neck') ||
        cuello.contains('v neck') ||
        cuello == 'v';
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

  List<Prenda> _ordenarPrendas(
    List<Prenda> prendas,
    ContextoDia contexto,
    PerfilEstilo? perfil,
  ) {
    final puntuadas = <(Prenda, double)>[];
    for (final p in prendas) {
      if (!_aptaTemperatura(p, contexto)) continue;
      if (contexto.llueve && !_aptaLluvia(p)) continue;
      var puntos = _puntosRotacion(p);
      if (p.favorita) puntos += 6;
      if (perfil != null) {
        final colorP = colorDeHex(p.colorPrincipal);
        if (perfil.coloresFavoritos.any((c) => coloresParecidos(c, colorP))) {
          puntos += 4;
        }
        if (perfil.coloresEvitar.any((c) => coloresParecidos(c, colorP))) {
          puntos -= 8;
        }
      }
      puntuadas.add((p, puntos));
    }
    puntuadas.shuffle(_aleatorio);
    puntuadas.sort((a, b) => b.$2.compareTo(a.$2));
    return puntuadas.map((e) => e.$1).toList();
  }

  List<List<Prenda>> _ordenarPorPreferencia(List<List<Prenda>> combos) {
    final puntuados = <(List<Prenda>, double)>[];
    for (final combo in combos) {
      var puntos = 0.0;
      for (final p in combo) {
        puntos += _puntosRotacion(p) / combo.length;
      }
      puntuados.add((combo, puntos));
    }
    puntuados.shuffle(_aleatorio);
    puntuados.sort((a, b) => b.$2.compareTo(a.$2));
    return puntuados.map((e) => e.$1).toList();
  }

  bool _aptaTemperatura(Prenda p, ContextoDia c) {
    final max = p.tempMax ?? 45;
    final min = p.tempMin ?? -20;
    return max >= (c.tempMin - 3) && min <= (c.tempMax + 3);
  }

  bool _aptaLluvia(Prenda p) {
    final sub = p.subcategoria.toLowerCase();
    if (p.categoria == Categoria.calzado &&
        (sub.contains('sandal') || sub.contains('chancla'))) {
      return false;
    }
    final material = (p.material ?? '').toLowerCase();
    if (material.contains('ante') ||
        material.contains('serraje') ||
        material.contains('gamuza')) {
      return false;
    }
    return true;
  }

  /// Rotación: prioriza lo que lleva más tiempo sin usarse.
  double _puntosRotacion(Prenda p) {
    if (p.vecesUsado == 0) return 25;
    final dias = p.ultimoUso == null
        ? 60
        : DateTime.now().difference(p.ultimoUso!).inDays;
    var puntos = (dias / 60 * 15).clamp(0, 15).toDouble();
    puntos += math.max(0, 10 - 2 * p.vecesUsado);
    if (p.ultimoUso != null &&
        DateTime.now().difference(p.ultimoUso!).inDays < 2) {
      puntos -= 15;
    }
    return puntos;
  }

  double _puntosFormalidad(Prenda p, int objetivo) {
    final diff = (p.formalidad - objetivo).abs();
    if (diff > 2) return -60;
    return -diff * 6;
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
  };
}

/// Combinación base de capas principales.
class _Base {
  _Base(this.capas, this.bottom, this.shoes, this.abrigo);

  /// Capas superiores de interior a exterior.
  final List<Prenda> capas;
  final Prenda bottom;
  final Prenda shoes;
  final Prenda? abrigo;
}

class _SeleccionAccesorios {
  const _SeleccionAccesorios(this.seleccionados, this.pendientes);

  final Map<Rol, Prenda> seleccionados;
  final List<RequisitoPendiente> pendientes;
}
