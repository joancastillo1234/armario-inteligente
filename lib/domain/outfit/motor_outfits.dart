import 'dart:math' as math;

import 'package:material_ui/material_ui.dart' show Color;

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../models/enums.dart';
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

/// Outfit sugerido por el motor.
class ConjuntoSugerido {
  ConjuntoSugerido({
    required this.porRol,
    required this.puntuacion,
    required this.explicaciones,
    this.repeticionParcial = false,
  });

  final Map<Rol, List<Prenda>> porRol;
  final double puntuacion;
  final List<String> explicaciones;

  /// Verdadero cuando, por falta de alternativas, se ha permitido repetir
  /// una combinación reciente.
  final bool repeticionParcial;

  List<Prenda> get todas =>
      porRol.values.expand((l) => l).toList(growable: false);

  Set<int> get idsPrendas => todas.map((p) => p.id).toSet();
}

/// Motor local de reglas y puntuación para crear outfits completos con las
/// prendas disponibles, priorizando siempre la compatibilidad meteorológica
/// y la coherencia del conjunto.
///
/// Aprendizaje local y explicable: el perfil de estilo y las valoraciones
/// de outfits anteriores ajustan la puntuación con bonificaciones y
/// penalizaciones moderadas, y las decisiones se explican.
class MotorOutfits {
  MotorOutfits({math.Random? aleatorio}) : _aleatorio = aleatorio ?? math.Random();

  final math.Random _aleatorio;

  // Ajustes del algoritmo.
  static const int _maxCandidatosPorHueco = 8;
  static const int _maxCombinaciones = 600;

  /// Genera el mejor outfit posible.
  ///
  /// - [combinacionesRecientes]: conjuntos exactos usados en el periodo de
  ///   no-repetición configurado.
  /// - [evitar]: conjuntos ya mostrados al usuario en esta sesión.
  /// - [perfil]: preferencias de estilo del usuario (opcional).
  /// - [combinacionesRechazadas]: conjuntos valorados con «No me gusta».
  /// - [combinacionesGustadas]: conjuntos valorados con «Me gusta».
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
    // 0. Las prendas marcadas como «no encaja con mi estilo» no entran.
    disponibles = disponibles.where((p) => !p.enDescarte).toList();

    // 1. Repartir prendas por rol (la ropa deportiva se decide por
    //    subcategoría).
    final porRol = <Rol, List<Prenda>>{};
    for (final p in disponibles) {
      var rol = p.categoria.rol;
      if (p.categoria == Categoria.ropaDeportiva) {
        final sub = p.subcategoria.toLowerCase();
        rol = (sub.contains('pantalon') ||
                sub.contains('malla') ||
                sub.contains('legging') ||
                sub.contains('culotte') ||
                sub.contains('short'))
            ? Rol.parteInferior
            : Rol.parteSuperior;
      }
      porRol.putIfAbsent(rol, () => []).add(p);
    }

    final explicaciones = <String>[];
    if (contexto.sinDatosMeteo) {
      explicaciones.add('Sin conexión: uso la estación del año como '
          'referencia hasta poder actualizar el tiempo.');
    }

    // 2. Relleno de explicaciones meteorológicas.
    if (contexto.probLluvia >= 50) {
      explicaciones.add(
          'Probabilidad de lluvia alta (${contexto.probLluvia}%): evito '
          'calzado y materiales delicados.');
    }
    if (contexto.tempMedia < 10) {
      explicaciones.add('Día frío: incluyo abrigo y capas.');
    } else if (contexto.tempMax >= 28) {
      explicaciones.add('Día caluroso: priorizo prendas ligeras.');
    }

    final llueve = contexto.probLluvia >= 50;
    final frio = contexto.tempMedia < 14;
    final calor = contexto.tempMedia >= 26;

    // 3. Pantalones: en calor, preferir bermudas si existen.
    var partesInferiores = porRol[Rol.parteInferior] ?? const <Prenda>[];
    if (calor &&
        partesInferiores.any((p) => p.categoria == Categoria.bermudas)) {
      partesInferiores = partesInferiores
          .where((p) => p.categoria == Categoria.bermudas)
          .toList();
      explicaciones.add('Con este calor, priorizo bermudas.');
    }

    // 4. Abrigo: obligatorio en frío, opcional en entretiempo.
    final abrigosDisponibles = porRol[Rol.abrigo] ?? const <Prenda>[];
    final abrigoObligatorio = frio || contexto.tempActual < 12;
    final abrigoOpcional = !abrigoObligatorio && contexto.tempMedia < 20;
    if (abrigoObligatorio && abrigosDisponibles.isEmpty) {
      explicaciones.add('Ojo: hace frío pero no tienes ningún abrigo '
          'disponible en el armario.');
    }

    // 5. Candidatos por hueco, ordenados por puntuación individual.
    final tops = _ordenados(porRol[Rol.parteSuperior], contexto, llueve);
    final bottoms = _ordenados(partesInferiores, contexto, llueve);
    final zapatos = _ordenados(porRol[Rol.calzado], contexto, llueve);
    final abrigos = _ordenados(abrigosDisponibles, contexto, llueve);
    final relojes = _ordenados(porRol[Rol.reloj] ?? const [], contexto, llueve);
    final cinturones =
        _ordenados(porRol[Rol.cinturon] ?? const [], contexto, llueve);
    final complementos =
        _ordenados(porRol[Rol.complemento] ?? const [], contexto, llueve);

    if (tops.isEmpty || bottoms.isEmpty || zapatos.isEmpty) {
      return null; // No hay suficiente para un outfit completo.
    }

    // 6. Combinaciones candidatas (limitadas para no explotar).
    final candidatos = <_Comb>[];
    final topC = tops.take(_maxCandidatosPorHueco).toList();
    final botC = bottoms.take(_maxCandidatosPorHueco).toList();
    final zapC = zapatos.take(6).toList();
    final abrC = abrigos.take(5).toList();

    for (final t in topC) {
      for (final b in botC) {
        for (final z in zapC) {
          // Con frío el abrigo entra siempre; en entretiempo entra como
          // opción y la puntuación decide si merece la pena.
          if ((abrigoObligatorio || abrigoOpcional) && abrC.isNotEmpty) {
            for (final a in abrC) {
              candidatos.add(_Comb(t, b, z, a));
            }
          } else {
            candidatos.add(_Comb(t, b, z, null));
          }
        }
      }
      if (candidatos.length >= _maxCombinaciones) break;
    }
    if (candidatos.isEmpty && abrC.isNotEmpty) {
      for (final a in abrC) {
        candidatos.add(_Comb(topC.first, botC.first, zapC.first, a));
      }
    }
    if (candidatos.isEmpty) {
      candidatos.add(_Comb(topC.first, botC.first, zapC.first, null));
    }

    // 7. Puntuar y elegir. La formalidad objetivo combina la ocasión con
    //    el nivel habitual del usuario, si lo definió.
    var objetivo = contexto.ocasion.formalidadObjetivo;
    if (perfil?.formalidadHabitual != null) {
      objetivo = ((objetivo + perfil!.formalidadHabitual!) / 2).round();
    }
    final conPuntuacion = <(_Comb, double, bool, List<String>)>[];
    for (final c in candidatos) {
      final (puntos, parcial, razones) = _puntuar(
        combinacion: c,
        contexto: contexto,
        objetivo: objetivo,
        diasSinRepetir: diasSinRepetir,
        combinacionesRecientes: combinacionesRecientes,
        evitar: evitar,
        perfil: perfil,
        combinacionesRechazadas: combinacionesRechazadas,
        combinacionesGustadas: combinacionesGustadas,
      );
      conPuntuacion.add((c, puntos, parcial, razones));
    }
    conPuntuacion.sort((a, b) => b.$2.compareTo(a.$2));
    if (conPuntuacion.isEmpty) return null;

    // Variedad: si hay casi empate (diferencia menor de 3 puntos), elegir
    // al azar entre las mejores; si hay un ganador claro, elegirlo siempre.
    final limite = conPuntuacion.first.$2 - 3;
    final empatadas = conPuntuacion.where((c) => c.$2 >= limite).take(5).toList();
    final elegida = empatadas.length > 1
        ? empatadas[_aleatorio.nextInt(empatadas.length)]
        : conPuntuacion.first;
    final (comb, puntos, parcial, razones) = elegida;

    if (parcial) {
      explicaciones.add(
          'Repetición parcial: con estas condiciones y tu armario actual no '
          'hay combinación nueva válida, así que uso la menos repetida.');
    } else {
      explicaciones.add('Combinación elegida priorizando las prendas que '
          'hace más tiempo que no usas.');
    }
    // Explicaciones derivadas de la puntuación real de la elegida.
    explicaciones.addAll(razones.take(4));

    // 8. Reloj, cinturón y complementos opcionales.
    final extra = <Rol, List<Prenda>>{};
    final formalidadConjunto = comb.formalidadMedia;

    if (relojes.isNotEmpty && formalidadConjunto >= 3) {
      extra[Rol.reloj] = [relojes.first];
    }
    if (cinturones.isNotEmpty && formalidadConjunto >= 3) {
      extra[Rol.cinturon] = [cinturones.first];
    }

    final elegidos = <Prenda>[];
    final caluroso = contexto.tempMax >= 24;
    final frioExtremo = contexto.tempMax < 8;
    final despejado = !llueve;
    for (final p in complementos) {
      final c = p.categoria;
      if (caluroso && c == Categoria.gorras && despejado) elegidos.add(p);
      if (frioExtremo &&
          (c == Categoria.bufandas || c == Categoria.guantes)) {
        elegidos.add(p);
      }
      if (c == Categoria.gafas && despejado && contexto.tempMax >= 18) {
        elegidos.add(p);
      }
      if (elegidos.length >= 2) break;
    }
    if (elegidos.isNotEmpty) extra[Rol.complemento] = elegidos;

    final resultado = <Rol, List<Prenda>>{
      Rol.parteSuperior: [comb.top],
      Rol.parteInferior: [comb.bottom],
      Rol.calzado: [comb.shoes],
      if (comb.abrigo != null) Rol.abrigo: [comb.abrigo!],
      ...extra,
    };

    return ConjuntoSugerido(
      porRol: resultado,
      puntuacion: puntos,
      explicaciones: explicaciones,
      repeticionParcial: parcial,
    );
  }

  /// Armonía entre dos prendas incluyendo sus colores secundarios.
  ///
  /// Si los colores principales combinan bien, se queda esa puntuación.
  /// Si chocan, comprueba los secundarios: una prenda con un acento que
  /// combine con la otra no se castiga tanto. Sin secundarios es
  /// idéntica a [puntuacionArmoniaColor].
  double _armoniaConSecundarios(
    Color principalA,
    String secundariosCsvA,
    Color principalB,
    String secundariosCsvB,
  ) {
    final base = puntuacionArmoniaColor(principalA, principalB);
    if (base >= 0) return base;

    final secundariosA = secundariosCsvA
        .split(',')
        .where((h) => h.trim().isNotEmpty)
        .map(colorDeHex);
    final secundariosB = secundariosCsvB
        .split(',')
        .where((h) => h.trim().isNotEmpty)
        .map(colorDeHex);

    var mejorSecundario = double.negativeInfinity;
    for (final sa in secundariosA) {
      mejorSecundario =
          math.max(mejorSecundario, puntuacionArmoniaColor(sa, principalB));
      for (final sb in secundariosB) {
        mejorSecundario =
            math.max(mejorSecundario, puntuacionArmoniaColor(sa, sb));
      }
    }
    for (final sb in secundariosB) {
      mejorSecundario =
          math.max(mejorSecundario, puntuacionArmoniaColor(principalA, sb));
    }

    if (mejorSecundario == double.negativeInfinity) return base;
    // Mitiga el choque proporcionalmente a lo bien que combinan los acentos.
    return base * 0.5 + mejorSecundario * 0.5;
  }

  /// Ordena prendas de un hueco por idoneidad individual y limita el número.
  List<Prenda> _ordenados(List<Prenda>? prendas, ContextoDia c, bool llueve) {
    if (prendas == null || prendas.isEmpty) return const [];
    final puntuadas = <(Prenda, double)>[];
    for (final p in prendas) {
      if (!_aptaTemperatura(p, c)) continue;
      if (llueve && !_aptaLluvia(p)) continue;
      puntuadas.add((p, _puntosRotacion(p)));
    }
    // Mezcla aleatoria para variedad entre puntuaciones iguales.
    puntuadas.shuffle(_aleatorio);
    puntuadas.sort((a, b) => b.$2.compareTo(a.$2));
    return puntuadas.map((e) => e.$1).toList();
  }

  /// ¿Entra la prenda en el rango térmico del día (con margen)?
  bool _aptaTemperatura(Prenda p, ContextoDia c) {
    final max = p.tempMax ?? 45;
    final min = p.tempMin ?? -20;
    return max >= (c.tempMin - 3) && min <= (c.tempMax + 3);
  }

  /// Reglas duras de lluvia: nada de sandalias ni ante.
  bool _aptaLluvia(Prenda p) {
    final sub = p.subcategoria.toLowerCase();
    if (p.categoria == Categoria.calzado &&
        (sub.contains('sandal') || sub.contains('chancla'))) {
      return false;
    }
    final material = (p.material ?? '').toLowerCase();
    if (material.contains('ante') || material.contains('serraje')) {
      return false;
    }
    return true;
  }

  /// Puntuación de rotación: favorece prendas sin estrenar y con muchos
  /// días sin usar.
  double _puntosRotacion(Prenda p) {
    double puntos = 0;
    if (p.vecesUsado == 0) {
      puntos += 25;
    } else {
      final dias = p.ultimoUso == null
          ? 60
          : DateTime.now().difference(p.ultimoUso!).inDays;
      puntos += (dias / 60 * 15).clamp(0, 15);
      puntos += math.max(0, 10 - 2 * p.vecesUsado);
      if (p.ultimoUso != null &&
          DateTime.now().difference(p.ultimoUso!).inDays < 2) {
        puntos -= 15;
      }
    }
    return puntos;
  }

  /// Penalización/bonificación por formalidad frente a la ocasión.
  double _puntosFormalidad(Prenda p, int objetivo) {
    final diff = (p.formalidad - objetivo).abs();
    if (diff > 2) return -60; // incoherente: casi descartada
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

  (double, bool, List<String>) _puntuar({
    required _Comb combinacion,
    required ContextoDia contexto,
    required int objetivo,
    required int diasSinRepetir,
    required List<Set<int>> combinacionesRecientes,
    required Set<Set<int>> evitar,
    PerfilEstilo? perfil,
    Set<Set<int>> combinacionesRechazadas = const {},
    Set<Set<int>> combinacionesGustadas = const {},
  }) {
    final prendas = [
      combinacion.top,
      combinacion.bottom,
      combinacion.shoes,
      if (combinacion.abrigo != null) combinacion.abrigo!,
    ];

    double puntos = 0;
    final razones = <String>[];
    for (final p in prendas) {
      puntos += _puntosRotacion(p);
      puntos += _puntosFormalidad(p, objetivo);

      // Temporada: nunca excluye, solo penaliza.
      final estaciones = p.estaciones;
      if (estaciones.isNotEmpty && !estaciones.contains(contexto.estacion)) {
        puntos -= 10;
      }

      // Prenda favorita del usuario: bonificación directa, con o sin
      // perfil configurado.
      if (p.favorita) {
        puntos += 12;
      }

      // Preferencias del perfil (explicables y moderadas).
      if (perfil != null) {
        final colorP = colorDeHex(p.colorPrincipal);
        if (perfil.coloresEvitar
            .any((c) => coloresParecidos(c, colorP))) {
          puntos -= 15;
        }
        if (perfil.coloresFavoritos
            .any((c) => coloresParecidos(c, colorP))) {
          puntos += 5;
        }
        if (perfil.estilosPreferidos.contains(p.estilo)) {
          puntos += 6;
        }
      }
    }
    if (prendas.any((p) => p.favorita)) {
      razones.add('Incluye prendas que has marcado como favoritas.');
    }
    if (perfil != null && perfil.estilosPreferidos.isNotEmpty) {
      final preferidos = prendas
          .where((p) => perfil.estilosPreferidos.contains(p.estilo))
          .length;
      if (preferidos >= 2) {
        razones.add(
            'Encaja con tus estilos preferidos ($preferidos prendas).');
      }
    }
    if (perfil != null && perfil.coloresFavoritos.isNotEmpty) {
      final conColorFavorito = prendas.where((p) => perfil.coloresFavoritos
          .any((c) =>
              coloresParecidos(c, colorDeHex(p.colorPrincipal)))).length;
      if (conColorFavorito > 0) {
        razones.add(
            'Lleva $conColorFavorito prenda(s) de tus colores favoritos.');
      }
    }
    if (perfil?.formalidadHabitual != null) {
      final objetivoPerfil =
          ((objetivo + perfil!.formalidadHabitual!) / 2).round();
      if (objetivoPerfil != objetivo) {
        razones.add(
            'Formalidad ajustada a tu nivel habitual ($objetivoPerfil de 5).');
      }
    }

    // Valoraciones anteriores del usuario: aprendizaje local explicable.
    if (combinacionesRechazadas.any((r) =>
        r.length == combinacion.ids.length &&
        r.containsAll(combinacion.ids))) {
      puntos -= 35;
      razones.add('Evito una combinación parecida a otra que rechazaste.');
    }
    if (combinacionesGustadas.any((g) =>
        g.length == combinacion.ids.length &&
        g.containsAll(combinacion.ids))) {
      puntos += 18;
      razones.add('Parecida a una combinación que te gustó.');
    }

    // Compatibilidad de estilos entre la parte superior y el calzado y el
    // abrigo.
    for (final par in [
      (combinacion.top.estilo, combinacion.shoes.estilo),
      if (combinacion.abrigo != null)
        (combinacion.top.estilo, combinacion.abrigo!.estilo),
      if (combinacion.abrigo != null)
        (combinacion.shoes.estilo, combinacion.abrigo!.estilo),
    ]) {
      puntos += _estiloPuntos[par] ?? 0;
    }

    // Armonía de colores.
    puntos += _armoniaConSecundarios(
        colorDeHex(combinacion.top.colorPrincipal),
        combinacion.top.coloresSecundarios,
        colorDeHex(combinacion.bottom.colorPrincipal),
        combinacion.bottom.coloresSecundarios);
    puntos += bonificacionContrasteVertical(
        colorDeHex(combinacion.top.colorPrincipal),
        colorDeHex(combinacion.bottom.colorPrincipal));
    if (combinacion.abrigo != null) {
      puntos += _armoniaConSecundarios(
          colorDeHex(combinacion.abrigo!.colorPrincipal),
          combinacion.abrigo!.coloresSecundarios,
          colorDeHex(combinacion.top.colorPrincipal),
          combinacion.top.coloresSecundarios);
    }

    // Complemento por lluvia: calzado impermeable o botas ayudan.
    if (contexto.probLluvia >= 50) {
      final sub = combinacion.shoes.subcategoria.toLowerCase();
      if (sub.contains('impermeable') ||
          sub.contains('bota') ||
          sub.contains('trekking')) {
        puntos += 8;
      }
    }

    // Abrigo impermeable con lluvia.
    if (contexto.probLluvia >= 50 && combinacion.abrigo != null) {
      final sub = combinacion.abrigo!.subcategoria.toLowerCase();
      if (sub.contains('impermeable') || sub.contains('chubasquero')) {
        puntos += 10;
      }
    }

    // ¿Es una combinación ya usada o prohibida?
    final ids = combinacion.ids;
    final repetida = evitar.contains(ids) ||
        combinacionesRecientes.any((r) =>
            r.length == ids.length && r.containsAll(ids));
    var parcial = false;
    if (repetida) {
      // Penalización fuerte pero no excluyente: si no hay alternativa
      // mejor, se aceptará como repetición parcial.
      puntos -= 80;
      parcial = true;
    }

    // Bonus si el conjunto exacto nunca se ha usado.
    if (!repetida && combinacionesRecientes.isNotEmpty) {
      final nueva =
          !combinacionesRecientes.any((r) => r.containsAll(ids));
      if (nueva) puntos += 8;
    }

    return (puntos, parcial, razones);
  }
}

/// Combinación interna de prendas principales.
class _Comb {
  _Comb(this.top, this.bottom, this.shoes, this.abrigo);

  final Prenda top;
  final Prenda bottom;
  final Prenda shoes;
  final Prenda? abrigo;

  Set<int> get ids => {
        top.id,
        bottom.id,
        shoes.id,
        if (abrigo != null) abrigo!.id,
      };

  double get formalidadMedia {
    final lista = [top.formalidad, bottom.formalidad, shoes.formalidad];
    return lista.reduce((a, b) => a + b) / lista.length;
  }
}
