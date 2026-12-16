/// Comparador de tallas del PROBADOR.
///
/// Responde a la pregunta «si compro esta talla, ¿cómo me quedará?» con
/// una estimación honesta:
/// - usa las medidas REALES del usuario (pecho, cintura),
/// - usa el pecho/cintura de la prenda cuando el usuario o la tienda los
///   indican; si no, una tabla estándar estimada,
/// - clasifica el resultado en MUY AJUSTADA / AJUSTADA / BIEN / HOLGADA /
///   MUY GRANDE para que se vea claro sin prometer exactitud.
library;

import 'medidas.dart';

/// Origen del dato de medidas de la prenda con la que se compara.
enum OrigenTallaPrenda {
  /// El usuario la leyó de la ficha del producto o la midió.
  fabricante('medidas de la prenda'),

  /// Estimada con una tabla estándar de la talla elegida.
  estandar('tabla estándar estimada');

  const OrigenTallaPrenda(this.etiqueta);

  final String etiqueta;
}

/// Resultado del ajuste de una talla concreta sobre el cuerpo del usuario.
class ResultadoAjuste {
  const ResultadoAjuste({
    required this.talla,
    required this.tallaRecomendada,
    required this.nivel,
    required this.titulo,
    required this.descripcion,
    required this.holguraCm,
    required this.confianza,
    required this.origenPrenda,
    required this.escalaVisual,
  });

  final String talla;
  final String? tallaRecomendada;

  /// Holgura estimada en cm (positivo = la prenda es más ancha que el
  /// cuerpo). Null si faltan medidas para comparar.
  final double? holguraCm;

  /// 0-1: alta si se usaron medidas reales del usuario y de la prenda.
  final double confianza;
  final OrigenTallaPrenda origenPrenda;

  /// Factor visual para el probador 2D: <1 prenda más estrecha que el
  /// cuerpo (aprieta), >1 prenda más ancha (holgura visible).
  final double escalaVisual;

  final NivelAjuste nivel;
  final String titulo;
  final String descripcion;
}

/// Qué tal queda la talla probada.
enum NivelAjuste {
  muyAjustada,
  ajustada,
  bien,
  holgada,
  muyGrande;

  String get etiqueta => switch (this) {
        NivelAjuste.muyAjustada => 'Muy ajustada',
        NivelAjuste.ajustada => 'Ajustada',
        NivelAjuste.bien => 'Tu talla',
        NivelAjuste.holgada => 'Holgada',
        NivelAjuste.muyGrande => 'Muy grande',
      };
}

/// Tallas estándar de pecho de la PRENDA (cm de perímetro) para prendas
/// superiores de corte regular. Aproximación media del mercado; si el
/// usuario introduce la medida real de la prenda, manda la suya.
const Map<String, double> pechoPrendaEstandar = {
  'XS': 84,
  'S': 92,
  'M': 100,
  'L': 108,
  'XL': 118,
  'XXL': 128,
};

/// Tallas estándar de cintura de la PRENDA (cm) para pantalones EU.
const Map<String, double> cinturaPrendaEstandar = {
  '28': 72,
  '30': 77,
  '32': 82,
  '34': 87,
  '36': 92,
  '38': 97,
  '40': 102,
  '42': 107,
  '44': 112,
  '46': 117,
  '48': 122,
};

class ComparadorTallas {
  const ComparadorTallas();

  /// Compara una talla de prenda SUPERIOR con el cuerpo del usuario.
  ///
  /// [pechoPrendaCm] es el pecho de la prenda si se conoce (ficha de la
  /// tienda o introducido a mano). [corteAjuste] permite ajustar el margen
  /// esperado (slim/oversize).
  ResultadoAjuste compararSuperior(
    MedidasCorporales usuario,
    String talla, {
    double? pechoPrendaCm,
    String corteAjuste = 'regular',
  }) {
    final recomendada = const MotorTallas()
        .recomendarSuperior(usuario, corte: corteAjuste)
        ?.talla;
    final pecho = usuario.pecho;
    final medidaPrenda =
        pechoPrendaCm ?? pechoPrendaEstandar[talla.toUpperCase()];

    if (pecho == null || medidaPrenda == null) {
      final diferencia = _diferenciaTallas(recomendada, talla);
      final nivel = switch (diferencia) {
        <= -2 => NivelAjuste.muyAjustada,
        -1 => NivelAjuste.ajustada,
        0 => NivelAjuste.bien,
        1 => NivelAjuste.holgada,
        _ => NivelAjuste.muyGrande,
      };
      return ResultadoAjuste(
        talla: talla,
        tallaRecomendada: recomendada,
        nivel: nivel,
        holguraCm: null,
        confianza: 0.35,
        origenPrenda: pechoPrendaCm == null
            ? OrigenTallaPrenda.estandar
            : OrigenTallaPrenda.fabricante,
        escalaVisual: 1 + diferencia * 0.11,
        titulo: _tituloPorNivel(nivel, talla),
        descripcion:
            'Sin tu perímetro de pecho solo puedo comparar por talla '
            'recomendada ($recomendada). Introduce tu pecho para un '
            'resultado fiable.',
      );
    }

    final holgura = medidaPrenda - pecho;
    // Margen esperado según el corte de la prenda.
    final esperado = switch (corteAjuste.toLowerCase()) {
      'ajustado' || 'slim' => 2.0,
      'oversize' || 'holgado' => 12.0,
      _ => 8.0,
    };
    final relativa = holgura - esperado;
    final nivel = switch (relativa) {
      < -10 => NivelAjuste.muyAjustada,
      < 0 => NivelAjuste.ajustada,
      <= 6 => NivelAjuste.bien,
      <= 16 => NivelAjuste.holgada,
      _ => NivelAjuste.muyGrande,
    };
    final confianzaBase = pechoPrendaCm == null ? 0.55 : 0.85;
    return ResultadoAjuste(
      talla: talla,
      tallaRecomendada: recomendada,
      nivel: nivel,
      holguraCm: holgura,
      confianza: confianzaBase,
      origenPrenda: pechoPrendaCm == null
          ? OrigenTallaPrenda.estandar
          : OrigenTallaPrenda.fabricante,
      escalaVisual: (1 + holgura / 90).clamp(0.68, 1.40).toDouble(),
      titulo: _tituloPorNivel(nivel, talla),
      descripcion:
          'Tu pecho es $pecho cm y esta talla suele medir unos '
          '${medidaPrenda.toStringAsFixed(0)} cm: '
          '${_fraseHolgura(holgura, nivel)}.',
    );
  }

  /// Compara una talla de PANTALÓN (EU: 30, 32, 34…) con la cintura.
  ResultadoAjuste compararPantalon(
    MedidasCorporales usuario,
    String talla, {
    double? cinturaPrendaCm,
  }) {
    final recomendada =
        const MotorTallas().recomendarPantalon(usuario)?.talla;
    final cintura = usuario.cintura;
    final medidaPrenda =
        cinturaPrendaCm ?? cinturaPrendaEstandar[talla.trim()];

    if (cintura == null || medidaPrenda == null) {
      final diferencia = _diferenciaTallas(recomendada, talla);
      final nivel = switch (diferencia) {
        <= -4 => NivelAjuste.muyAjustada,
        < 0 => NivelAjuste.ajustada,
        0 => NivelAjuste.bien,
        <= 4 => NivelAjuste.holgada,
        _ => NivelAjuste.muyGrande,
      };
      return ResultadoAjuste(
        talla: talla,
        tallaRecomendada: recomendada,
        nivel: nivel,
        holguraCm: null,
        confianza: 0.35,
        origenPrenda: cinturaPrendaCm == null
            ? OrigenTallaPrenda.estandar
            : OrigenTallaPrenda.fabricante,
        escalaVisual: 1 + diferencia * 0.045,
        titulo: _tituloPorNivel(nivel, talla),
        descripcion:
            'Sin tu perímetro de cintura solo puedo comparar por talla '
            'recomendada ($recomendada). Introduce tu cintura para un '
            'resultado fiable.',
      );
    }

    final holgura = medidaPrenda - cintura;
    final nivel = switch (holgura) {
      < -6 => NivelAjuste.muyAjustada,
      < 2 => NivelAjuste.ajustada,
      <= 8 => NivelAjuste.bien,
      <= 16 => NivelAjuste.holgada,
      _ => NivelAjuste.muyGrande,
    };
    final confianzaBase = cinturaPrendaCm == null ? 0.55 : 0.85;
    return ResultadoAjuste(
      talla: talla,
      tallaRecomendada: recomendada,
      nivel: nivel,
      holguraCm: holgura,
      confianza: confianzaBase,
      origenPrenda: cinturaPrendaCm == null
          ? OrigenTallaPrenda.estandar
          : OrigenTallaPrenda.fabricante,
      escalaVisual: (1 + holgura / 110).clamp(0.72, 1.36).toDouble(),
      titulo: _tituloPorNivel(nivel, talla),
      descripcion:
          'Tu cintura es $cintura cm y esta talla suele medir unos '
          '${medidaPrenda.toStringAsFixed(0)} cm: '
          '${_fraseHolgura(holgura, nivel)}.',
    );
  }

  String _tituloPorNivel(NivelAjuste nivel, String talla) =>
      '$talla · ${nivel.etiqueta}';

  String _fraseHolgura(double holgura, NivelAjuste nivel) => switch (nivel) {
        NivelAjuste.muyAjustada =>
          'te faltarían ${(-holgura).toStringAsFixed(0)} cm: probablemente '
              'no cierre o marque demasiado',
        NivelAjuste.ajustada =>
          'quedará ceñida, justo de holgura',
        NivelAjuste.bien => 'quedaría bien: holgura de la talla habitual',
        NivelAjuste.holgada =>
          'quedaría más suelta de lo habitual',
        NivelAjuste.muyGrande =>
          'quedaría muy ancha, con '
              '${holgura.toStringAsFixed(0)} cm de sobra',
      };

  /// Diferencia de posiciones entre dos tallas comparables (XS-XXL o
  /// numéricas pares). Null si alguna talla no se conoce.
  int _diferenciaTallas(String? recomendada, String probada) {
    if (recomendada == null) return 0;
    final escalaRecomendada = _indice(recomendada);
    final escalaProbada = _indice(probada);
    if (escalaRecomendada == null || escalaProbada == null) return 0;
    return escalaProbada - escalaRecomendada;
  }

  int? _indice(String talla) {
    final letras = const ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
    final t = talla.trim().toUpperCase();
    final i = letras.indexOf(t);
    if (i >= 0) return i;
    final n = int.tryParse(talla.trim());
    if (n == null) return null;
    return n;
  }
}
