/// Modelo del avatar corporal del usuario y recomendación de tallas.
///
/// El avatar guarda MEDIDAS orientativas en centímetros, con un indicador
/// de confianza por medida según su origen (introducida por el usuario =
/// alta; estimada desde fotografías = media; inferida = baja). Ninguna
/// medida se presenta como exacta: el probador orienta, no garantiza.
library;

/// Origen de una medida y confianza asociada.
enum OrigenMedida {
  /// Introducida por el usuario (de una medición con cinta): confianza alta.
  usuario(1.0, 'Medida tuya'),

  /// Estimada desde fotos guiadas: confianza media.
  estimada(0.6, 'Estimada desde fotos'),

  /// Inferida a partir del resto de medidas: confianza baja.
  inferida(0.3, 'Aproximada');

  const OrigenMedida(this.confianza, this.etiqueta);

  final double confianza;
  final String etiqueta;
}

/// Medidas corporales en centímetros. Todas opcionales salvo la altura,
/// que es la que permite escalar estimaciones.
class MedidasCorporales {
  const MedidasCorporales({
    required this.altura,
    this.pecho,
    this.cintura,
    this.cadera,
    this.hombros,
    this.manga,
    this.pierna,
  });

  /// Altura total en cm (dato que el usuario conoce con precisión).
  final double altura;

  /// Perímetro de pecho en cm.
  final double? pecho;

  /// Perímetro de cintura en cm.
  final double? cintura;

  /// Perímetro de cadera en cm.
  final double? cadera;

  /// Ancho de hombros (de acromion a acromion) en cm.
  final double? hombros;

  /// Largo de manga (hombro a muñeca) en cm.
  final double? manga;

  /// Largo de pierna (cintura a tobillo) en cm.
  final double? pierna;

  /// Copia con la medida de [campo] actualizada.
  MedidasCorporales conMedida(String campo, double valor) {
    switch (campo) {
      case 'altura':
        return MedidasCorporales(
            altura: valor,
            pecho: pecho,
            cintura: cintura,
            cadera: cadera,
            hombros: hombros,
            manga: manga,
            pierna: pierna);
      case 'pecho':
        return _con(pecho: valor);
      case 'cintura':
        return _con(cintura: valor);
      case 'cadera':
        return _con(cadera: valor);
      case 'hombros':
        return _con(hombros: valor);
      case 'manga':
        return _con(manga: valor);
      case 'pierna':
        return _con(pierna: valor);
      default:
        return this;
    }
  }

  MedidasCorporales _con({
    double? pecho,
    double? cintura,
    double? cadera,
    double? hombros,
    double? manga,
    double? pierna,
  }) =>
      MedidasCorporales(
        altura: altura,
        pecho: pecho ?? this.pecho,
        cintura: cintura ?? this.cintura,
        cadera: cadera ?? this.cadera,
        hombros: hombros ?? this.hombros,
        manga: manga ?? this.manga,
        pierna: pierna ?? this.pierna,
      );
}

/// Tipos de talla que el recomendador entiende.
enum SistemaTalla {
  prendasSuperiores('Prendas superiores',
      ['XS', 'S', 'M', 'L', 'XL', 'XXL']),
  pantalones('Pantalones', ['36', '38', '40', '42', '44', '46', '48']);

  const SistemaTalla(this.etiqueta, this.tallas);

  final String etiqueta;
  final List<String> tallas;
}

/// Recomendación de talla con explicación y confianza. Nunca garantiza el
/// resultado: orienta la compra.
class RecomendacionTalla {
  const RecomendacionTalla({
    required this.sistema,
    required this.talla,
    required this.confianza,
    required this.explicaciones,
    required this.tallaAlternativa,
  });

  final SistemaTalla sistema;
  final String talla;
  final String? tallaAlternativa;

  /// 0.0 - 1.0 según la certeza de los datos usados.
  final double confianza;
  final List<String> explicaciones;
}

/// Motor determinista de recomendación de tallas.
///
/// Reglas simples y explicables:
/// - Prendas superiores: la tabla mapea el PERÍMETRO DE PECHO REAL del
///   usuario a talla; el corte de la prenda añade margen (ajustado +0,
///   regular +4, oversize +10 cm) antes de buscar el rango.
/// - Pantalones: cintura en cm convertida a la talla europea habitual
///   (talla EU ≈ cintura en pulgadas redondeada a par).
/// Si falta una medida, lo explica y baja la confianza; no inventa.
class MotorTallas {
  const MotorTallas();

  /// Margen (cm) que añade el corte sobre el pecho real.
  static const double _margenRegular = 4;
  static const double _margenAjustado = 0;
  static const double _margenOversize = 10;

  /// Rangos de pecho REAL del usuario (cm) por talla.
  static const _rangosPecho = [
    ('XS', 78.0, 86.0),
    ('S', 86.0, 94.0),
    ('M', 94.0, 102.0),
    ('L', 102.0, 110.0),
    ('XL', 110.0, 118.0),
    ('XXL', 118.0, 130.0),
  ];

  RecomendacionTalla? recomendarSuperior(
    MedidasCorporales m, {
    String corte = 'regular',
  }) {
    final pecho = m.pecho;
    if (pecho == null) {
      return RecomendacionTalla(
        sistema: SistemaTalla.prendasSuperiores,
        talla: 'M',
        tallaAlternativa: null,
        confianza: 0.15,
        explicaciones: [
          'Sin tu perímetro de pecho no puedo estimar una talla fiable. '
              'Se muestra M como referencia de población media, no como '
              'recomendación.',
        ],
      );
    }

    final margen = switch (corte.toLowerCase()) {
      'ajustado' || 'slim' => _margenAjustado,
      'oversize' || 'holgado' => _margenOversize,
      _ => _margenRegular,
    };
    final objetivo = pecho + margen;

    for (final (talla, min, max) in _rangosPecho) {
      if (objetivo >= min && objetivo < max) {
        final siguiente = _siguiente(talla);
        final alBordeSuperior = (max - objetivo) < 2 && siguiente != null;
        return RecomendacionTalla(
          sistema: SistemaTalla.prendasSuperiores,
          talla: talla,
          tallaAlternativa: alBordeSuperior ? siguiente : null,
          confianza: 0.75,
          explicaciones: [
            'Pecho $pecho cm con margen $margen cm '
                '(${corte.toLowerCase()}) → $objetivo cm de referencia.',
            if (alBordeSuperior)
              'Estás en el borde de la talla $talla: si prefieres más '
                  'comodidad, la $siguiente suele encajar mejor.',
            'Diferencias entre marcas de hasta una talla son habituales: '
                'consulta la tabla del fabricante cuando la tengas.',
          ],
        );
      }
    }

    final fuera = objetivo < _rangosPecho.first.$2
        ? _rangosPecho.first.$1
        : _rangosPecho.last.$1;
    return RecomendacionTalla(
      sistema: SistemaTalla.prendasSuperiores,
      talla: fuera,
      tallaAlternativa: null,
      confianza: 0.5,
      explicaciones: [
        'Tu pecho con holgura ($objetivo cm) queda fuera de la tabla '
            'estándar; usa la medida de la prenda del fabricante.',
      ],
    );
  }

  RecomendacionTalla? recomendarPantalon(MedidasCorporales m) {
    final cintura = m.cintura;
    if (cintura == null) {
      return RecomendacionTalla(
        sistema: SistemaTalla.pantalones,
        talla: '40',
        tallaAlternativa: null,
        confianza: 0.15,
        explicaciones: [
          'Sin tu perímetro de cintura no puedo estimar una talla fiable. '
              'Se muestra 40 como referencia, no como recomendación.',
        ],
      );
    }
    final pulgadas = cintura / 2.54;
    var talla = (pulgadas / 2).round() * 2; // pares: 30, 32, 34, 36...
    talla = talla.clamp(26, 52);
    final ajuste = pulgadas - talla;
    final explicaciones = <String>[
      'Cintura $cintura cm ≈ ${pulgadas.toStringAsFixed(1)} pulgadas; '
          'talla europea habitual ${talla.toStringAsFixed(0)}.',
      'Cinturas de pantalón varían mucho entre marcas: verifica la '
          'tabla del fabricante.',
    ];
    String? alternativa;
    if (ajuste < -0.75) {
      alternativa = (talla - 2).toString();
      explicaciones.add('Tu cintura está más cerca de la talla '
          '$alternativa; si la marca corta grande, pruébala.');
    } else if (ajuste > 0.75) {
      alternativa = (talla + 2).toString();
      explicaciones.add('Tu cintura está más cerca de la talla '
          '$alternativa; si la marca corta pequeño, pruébala.');
    }
    return RecomendacionTalla(
      sistema: SistemaTalla.pantalones,
      talla: talla.toString(),
      tallaAlternativa: alternativa,
      confianza: 0.7,
      explicaciones: explicaciones,
    );
  }

  String? _siguiente(String talla) {
    final tallas = SistemaTalla.prendasSuperiores.tallas;
    final i = tallas.indexOf(talla);
    if (i < 0 || i == tallas.length - 1) return null;
    return tallas[i + 1];
  }
}
