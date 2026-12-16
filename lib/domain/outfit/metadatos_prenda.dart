import '../../data/database/app_database.dart';
import '../models/enums.dart';

/// Familia de material a efectos de textura, grosor y temporada.
enum FamiliaMaterial {
  lana,
  algodon,
  lino,
  denim,
  piel,
  ante,
  punto,
  tecnico,
  sintetico,
  seda,
  viscosa,
  otro,
  desconocido;

  String get etiqueta => switch (this) {
        FamiliaMaterial.lana => 'lana',
        FamiliaMaterial.algodon => 'algodón',
        FamiliaMaterial.lino => 'lino',
        FamiliaMaterial.denim => 'denim',
        FamiliaMaterial.piel => 'piel',
        FamiliaMaterial.ante => 'ante',
        FamiliaMaterial.punto => 'punto',
        FamiliaMaterial.tecnico => 'tejido técnico',
        FamiliaMaterial.sintetico => 'sintético',
        FamiliaMaterial.seda => 'seda',
        FamiliaMaterial.viscosa => 'viscosa',
        FamiliaMaterial.otro => 'otro material',
        FamiliaMaterial.desconocido => 'material sin declarar',
      };
}

/// Silueta declarada o deducida de la ficha (nunca inventada en la base).
enum Silueta { slim, regular, relaxed, oversize;

  String get etiqueta => switch (this) {
        Silueta.slim => 'ajustada',
        Silueta.regular => 'recta',
        Silueta.relaxed => 'holgada',
        Silueta.oversize => 'oversize',
      };
}

/// Estructura física de la prenda: rígida, a medio camino o fluida.
enum EstructuraPrenda {
  estructurada,
  semiestructurada,
  fluida;

  String get etiqueta => switch (this) {
        EstructuraPrenda.estructurada => 'estructurada',
        EstructuraPrenda.semiestructurada => 'semiestructurada',
        EstructuraPrenda.fluida => 'fluida',
      };
}

/// Tipo de cuello normalizado.
enum TipoCuello {
  ninguno,
  redondo,
  pico,
  camisa,
  vuelto,
  capucha,
  otros;

  /// Cuello que compite visualmente como «cuello protagonista».
  bool get estructurado =>
      this == TipoCuello.camisa || this == TipoCuello.vuelto;
}

/// Metadatos de sastrería y confección derivados de forma determinista.
///
/// Regla de honestidad: si la ficha guarda el metadato (columnas v6) se usa
/// tal cual; si falta, se deduce de categoría, subcategoría, nombre y campos
/// observables con reglas explícitas. No se modifican ni se inventan datos
/// en la base de datos: todo se calcula en memoria para el motor.
class MetadatosPrenda {
  const MetadatosPrenda({
    required this.prenda,
    required this.rolEstructural,
    required this.nivelCapa,
    required this.estructura,
    required this.aislamiento,
    required this.cuello,
    required this.tieneSolapa,
    required this.solapa,
    required this.modoUso,
    required this.materialFamilia,
    required this.silueta,
    required this.volumen,
    required this.formalidad,
    required this.estilo,
    required this.tieneCapucha,
    required this.esImpermeable,
    required this.esLigero,
    required this.esTranspirable,
    required this.calorApto,
    required this.temporadas,
    required this.tempMinEfectiva,
    required this.tempMaxEfectiva,
  });

  final Prenda prenda;
  final String rolEstructural;

  /// 1 base, 2 intermedia, 3 exterior ligera, 4 abrigo.
  final int nivelCapa;
  final EstructuraPrenda estructura;

  /// 0 (muy ligero) a 4 (mucho abrigo).
  final int aislamiento;
  final TipoCuello cuello;
  final bool tieneSolapa;
  final String? solapa;

  /// Para capas exteriores: abierto, cerrado o ambas. Null si no aplica.
  final String? modoUso;
  final FamiliaMaterial materialFamilia;
  final Silueta silueta;
  final int volumen;
  final int formalidad;
  final Estilo estilo;
  final bool tieneCapucha;
  final bool esImpermeable;
  final bool esLigero;
  final bool esTranspirable;

  /// Aptitud para días de calor (≥25 °C) según material declarado.
  final bool calorApto;
  final Set<Estacion> temporadas;
  final double tempMinEfectiva;
  final double tempMaxEfectiva;

  bool get esCapaExterior => nivelCapa >= 3;
  bool get esAbrigo => nivelCapa >= 4;

  /// Una capa exterior «ligera y abierta» que puede llevarse en tiempo
  /// templado (18–24 °C) sin recargar el conjunto.
  bool get esExteriorLigeroAbierto {
    if (nivelCapa != 3) return false;
    if (aislamiento > 2) return false;
    final modo = (modoUso ?? '').toLowerCase();
    if (modo.contains('cerrad') || modo == 'cerrada') return false;
    if (estructura == EstructuraPrenda.estructurada && aislamiento >= 2) {
      // Un abrigo estructurado y grueso no es «ligero».
      return false;
    }
    return true;
  }

  /// Función exterior para detectar redundancia (blazer y cazadora son
  /// ambas exteriores ligeras, pero no la misma función).
  String get funcionExterior {
    if (!esCapaExterior) return '';
    final r = rolEstructural;
    if (r.contains('blazer') ||
        r.contains('americana') ||
        r.contains('traje')) {
      return 'sastreria';
    }
    if (r.contains('cazadora') ||
        r.contains('bomber') ||
        r.contains('chaqueta')) {
      return 'chaqueta';
    }
    if (r.contains('gabardina') ||
        r.contains('trench') ||
        r.contains('impermeable')) {
      return 'impermeable';
    }
    if (r.contains('parka') || r.contains('anorak')) return 'parka';
    if (r.contains('abrigo') || r.contains('trenca') || r.contains('capa')) {
      return 'abrigo';
    }
    return nivelCapa >= 4 ? 'abrigo' : 'chaqueta';
  }

  /// Puede llevarse abierta (se usa para el look en capas templado).
  bool get puedeAbierta {
    final modo = (modoUso ?? '').toLowerCase();
    if (modo.contains('cerrad')) return modo.contains('amb');
    return true;
  }

  bool get puedeCerrada {
    final modo = (modoUso ?? '').toLowerCase();
    if (modo.contains('abiert')) return modo.contains('amb');
    return true;
  }
}

String _sinAcentos(String s) {
  const mapa = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
    'à': 'a',
    'è': 'e',
    'ì': 'i',
    'ò': 'o',
    'ù': 'u',
  };
  var salida = s.toLowerCase();
  for (final e in mapa.entries) {
    salida = salida.replaceAll(e.key, e.value);
  }
  return salida;
}

String _textoDe(Prenda p) => _sinAcentos(
      '${p.nombre} ${p.subcategoria} ${p.material ?? ''} '
      '${p.cuello ?? ''} ${p.cierre ?? ''} ${p.ajuste ?? ''} '
      '${p.corte ?? ''} ${p.longitud ?? ''} ${p.textura ?? ''}',
    );

String _derivarRol(Prenda p, String texto) {
  final guardado = p.rolEstructural?.trim();
  if (guardado != null && guardado.isNotEmpty) {
    return _sinAcentos(guardado).replaceAll(' ', '_');
  }
  switch (p.categoria) {
    case Categoria.abrigos:
      if (texto.contains('gabardina') || texto.contains('trench')) {
        return 'gabardina';
      }
      if (texto.contains('impermeable') || texto.contains('waterproof')) {
        return 'impermeable';
      }
      if (texto.contains('parka') || texto.contains('anorak')) {
        return 'parka';
      }
      if (texto.contains('trenca')) return 'trenca';
      if (texto.contains('capa')) return 'capa';
      return 'abrigo';
    case Categoria.chaquetas:
      if (texto.contains('blazer') ||
          texto.contains('americana') ||
          texto.contains('traje')) {
        return 'blazer';
      }
      if (texto.contains('punto')) return 'chaqueta_punto';
      if (texto.contains('cazadora') ||
          texto.contains('bomber') ||
          texto.contains('vaquera') ||
          texto.contains('denim')) {
        return 'cazadora';
      }
      return 'chaqueta';
    case Categoria.jerseys:
      if (texto.contains('cardigan') || texto.contains('chaqueta de punto')) {
        return 'cardigan';
      }
      if (texto.contains('vuelto') ||
          texto.contains('tortuga') ||
          texto.contains('turtleneck')) {
        return 'tortuga';
      }
      if (texto.contains('media cremallera') ||
          texto.contains('half zip') ||
          texto.contains('half-zip')) {
        return 'mediacremallera';
      }
      return 'jersey';
    case Categoria.sudaderas:
      if (texto.contains('media cremallera') ||
          texto.contains('half zip') ||
          texto.contains('half-zip')) {
        return 'mediacremallera';
      }
      return 'sudadera';
    case Categoria.camisas:
      return 'camisa';
    case Categoria.polos:
      return 'polo';
    case Categoria.camisetas:
      return 'camiseta';
    case Categoria.ropaDeportiva:
      return texto.contains('pantalon') ||
              texto.contains('malla') ||
              texto.contains('short') ||
              texto.contains('legging')
          ? 'deportiva_inferior'
          : 'deportiva_superior';
    case Categoria.pantalones:
      return texto.contains('vaquero') || texto.contains('denim')
          ? 'vaquero'
          : 'pantalon';
    case Categoria.bermudas:
      return 'bermuda';
    case Categoria.calzado:
      if (texto.contains('sandalia') || texto.contains('chancla')) {
        return 'sandalia';
      }
      if (texto.contains('bota') || texto.contains('botin')) return 'bota';
      if (texto.contains('zapatilla') ||
          texto.contains('sneaker') ||
          texto.contains('deportiv')) {
        return 'zapatilla';
      }
      if (texto.contains('zapato') || texto.contains('vestir')) return 'zapato';
      return 'calzado';
    case Categoria.relojes:
      return 'reloj';
    case Categoria.cinturones:
      return 'cinturon';
    default:
      return _sinAcentos(p.categoria.name);
  }
}

int _derivarNivel(Prenda p, String rol, String texto, FamiliaMaterial mat) {
  final guardado = p.nivelCapa;
  if (guardado != null && guardado >= 1 && guardado <= 4) return guardado;
  switch (p.categoria) {
    case Categoria.abrigos:
      final ligero = texto.contains('gabardina') ||
          texto.contains('trench') ||
          texto.contains('ligero') ||
          texto.contains('impermeable') ||
          (mat == FamiliaMaterial.lino || mat == FamiliaMaterial.algodon);
      return ligero ? 3 : 4;
    case Categoria.chaquetas:
      if (rol == 'chaqueta_punto') return 2;
      return 3;
    case Categoria.jerseys:
      // El cuello vuelto y el medio cierre se llevan directamente sobre el
      // cuerpo (prendas de una pieza); el resto de jerseys y cárdigans son
      // capas intermedias.
      if (rol == 'tortuga' || rol == 'mediacremallera') return 1;
      return 2;
    case Categoria.sudaderas:
      if (rol == 'mediacremallera') return 1;
      return 2;
    case Categoria.camisas:
    case Categoria.camisetas:
    case Categoria.polos:
    case Categoria.ropaDeportiva:
      return 1;
    default:
      return 1;
  }
}

EstructuraPrenda _derivarEstructura(Prenda p, String rol, String texto) {
  final guardado = _sinAcentos(p.estructura ?? '').trim();
  if (guardado.isNotEmpty) {
    if (guardado.contains('estructurada') && !guardado.contains('semi')) {
      return EstructuraPrenda.estructurada;
    }
    if (guardado.contains('semi')) return EstructuraPrenda.semiestructurada;
    if (guardado.contains('fluid')) return EstructuraPrenda.fluida;
  }
  if (rol.startsWith('deportiva')) return EstructuraPrenda.fluida;
  if (p.categoria == Categoria.abrigos) {
    return texto.contains('ligero') || texto.contains('gabardina')
        ? EstructuraPrenda.semiestructurada
        : EstructuraPrenda.estructurada;
  }
  if (p.categoria == Categoria.chaquetas) {
    if (rol == 'blazer') {
      return texto.contains('punto')
          ? EstructuraPrenda.semiestructurada
          : EstructuraPrenda.estructurada;
    }
    if (rol == 'chaqueta_punto') return EstructuraPrenda.fluida;
    return EstructuraPrenda.semiestructurada;
  }
  if (p.categoria == Categoria.sudaderas) {
    return EstructuraPrenda.semiestructurada;
  }
  if (p.categoria == Categoria.jerseys) {
    return EstructuraPrenda.fluida;
  }
  if (p.categoria == Categoria.pantalones) {
    return texto.contains('vaquero') || texto.contains('denim')
        ? EstructuraPrenda.semiestructurada
        : EstructuraPrenda.fluida;
  }
  return EstructuraPrenda.fluida;
}

TipoCuello _derivarCuello(Prenda p, String rol, String texto) {
  final c = _sinAcentos(p.cuello ?? '').trim();
  if (c.isNotEmpty) {
    if (c.contains('pico') || c == 'v' || c.contains('v-neck') || c.contains('v neck')) {
      return TipoCuello.pico;
    }
    if (c.contains('vuelto') ||
        c.contains('tortuga') ||
        c.contains('turtleneck') ||
        c.contains('cisne')) {
      return TipoCuello.vuelto;
    }
    if (c.contains('redondo') || c.contains('crew')) return TipoCuello.redondo;
    if (c.contains('camisa') ||
        c.contains('italiano') ||
        c.contains('mandarina') ||
        c.contains('mao') ||
        c.contains('polo')) {
      return TipoCuello.camisa;
    }
    if (c.contains('capucha') || c.contains('hood')) {
      return TipoCuello.capucha;
    }
    return TipoCuello.otros;
  }
  if (rol == 'camisa' ||
      rol == 'polo' ||
      rol == 'deportiva_superior' && texto.contains('polo')) {
    return TipoCuello.camisa;
  }
  if (rol == 'tortuga') return TipoCuello.vuelto;
  if (texto.contains('capucha') || // hoodie, sudadera con capucha
      (p.categoria == Categoria.sudaderas && texto.contains('hood'))) {
    return TipoCuello.capucha;
  }
  if (p.categoria == Categoria.camisetas ||
      p.categoria == Categoria.jerseys ||
      p.categoria == Categoria.sudaderas ||
      p.categoria == Categoria.polos) {
    return TipoCuello.redondo;
  }
  return TipoCuello.ninguno;
}

bool _derivarSolapa(Prenda p, String rol, EstructuraPrenda estructura) {
  final s = _sinAcentos(p.solapa ?? '').trim();
  if (s.isNotEmpty) {
    if (s == 'no' || s == 'false' || s == 'ninguna' || s == 'sin') return false;
    return true;
  }
  if (rol == 'blazer' || rol == 'abrigo' || rol == 'trenca') return true;
  if (rol == 'gabardina' || rol == 'impermeable') {
    return estructura != EstructuraPrenda.fluida;
  }
  return false;
}

String? _derivarModoUso(Prenda p, int nivel, String rol, String texto) {
  if (nivel < 3) return null;
  final m = _sinAcentos(p.modoUso ?? '').trim();
  if (m.isNotEmpty) {
    if (m.contains('abiert')) return 'abierto';
    if (m.contains('cerrad')) return 'cerrado';
    if (m.contains('amb')) return 'ambas';
  }
  if (texto.contains('impermeable') ||
      texto.contains('anorak') ||
      texto.contains('parka') ||
      texto.contains('cerrad')) {
    return 'ambas';
  }
  if (rol == 'blazer' || rol == 'cazadora' || rol == 'chaqueta') {
    return 'ambas';
  }
  if (rol == 'abrigo' || rol == 'trenca') return 'ambas';
  return 'abierto';
}

FamiliaMaterial _familiaMaterial(Prenda p, String texto) {
  final m = _sinAcentos(p.material ?? '').trim();
  final fuente = m.isEmpty ? texto : m;
  if (fuente.contains('lino') || fuente.contains('linen')) {
    return FamiliaMaterial.lino;
  }
  if (fuente.contains('lana') || fuente.contains('wool') ||
      fuente.contains('cachemira') || fuente.contains('cashmere') ||
      fuente.contains('merino')) {
    return FamiliaMaterial.lana;
  }
  if (fuente.contains('algodon') || fuente.contains('cotton')) {
    return FamiliaMaterial.algodon;
  }
  if (fuente.contains('denim') ||
      fuente.contains('vaquero') ||
      fuente.contains('mezclilla')) {
    return FamiliaMaterial.denim;
  }
  if (fuente.contains('ante') ||
      fuente.contains('suede') ||
      fuente.contains('gamuza') ||
      fuente.contains('serraje') ||
      fuente.contains('nubuck')) {
    return FamiliaMaterial.ante;
  }
  if (fuente.contains('piel') ||
      fuente.contains('cuero') ||
      fuente.contains('leather') ||
      fuente.contains('charol')) {
    return FamiliaMaterial.piel;
  }
  if (fuente.contains('punto') ||
      fuente.contains('knit') ||
      fuente.contains('jersey') && m.isNotEmpty) {
    return FamiliaMaterial.punto;
  }
  if (fuente.contains('seda') || fuente.contains('satin')) {
    return FamiliaMaterial.seda;
  }
  if (fuente.contains('viscosa') || fuente.contains('lyocell') ||
      fuente.contains('modal') || fuente.contains('rayon')) {
    return FamiliaMaterial.viscosa;
  }
  if (fuente.contains('tecnico') ||
      fuente.contains('técnico') ||
      fuente.contains('impermeable') ||
      fuente.contains('waterproof') ||
      fuente.contains('gore') ||
      fuente.contains('poliamida') ||
      fuente.contains('nylon') ||
      fuente.contains('nailon')) {
    return FamiliaMaterial.tecnico;
  }
  if (fuente.contains('poliester') ||
      fuente.contains('poliéster') ||
      fuente.contains('acrilico') ||
      fuente.contains('elastano') ||
      fuente.contains('spandex') ||
      fuente.contains('sintetic')) {
    return FamiliaMaterial.sintetico;
  }
  if (fuente.contains('lona') || fuente.contains('canvas') ||
      fuente.contains('tweed')) {
    return FamiliaMaterial.algodon;
  }
  // Sin material declarado y sin pista textil en el nombre: desconocido
  // (no se penaliza como si fuera un material concreto).
  if (m.isEmpty) return FamiliaMaterial.desconocido;
  return FamiliaMaterial.otro;
}

Silueta _silueta(Prenda p, String texto) {
  final a = _sinAcentos('${p.ajuste ?? ''} ${p.corte ?? ''}').trim();
  if (a.isNotEmpty) {
    if (a.contains('oversize')) return Silueta.oversize;
    if (a.contains('holgad') ||
        a.contains('relax') ||
        a.contains('wide') ||
        a.contains('amplio') ||
        a.contains('baggy')) {
      return Silueta.relaxed;
    }
    if (a.contains('slim') ||
        a.contains('entallad') ||
        a.contains('ajustad') ||
        a.contains('skinny') ||
        a.contains('pitillo')) {
      return Silueta.slim;
    }
    if (a.contains('rect') || a.contains('regular')) return Silueta.regular;
  }
  if (texto.contains('oversize')) return Silueta.oversize;
  if (texto.contains('holgad') ||
      texto.contains('relaxed') ||
      texto.contains('wide leg') ||
      texto.contains('palazzo')) {
    return Silueta.relaxed;
  }
  if (texto.contains('slim') ||
      texto.contains('entallad') ||
      texto.contains('ajustad') ||
      texto.contains('pitillo') ||
      texto.contains('skinny')) {
    return Silueta.slim;
  }
  return Silueta.regular;
}

MetadatosPrenda metadatosDe(Prenda p) {
  final texto = _textoDe(p);
  final mat = _familiaMaterial(p, texto);
  final rol = _derivarRol(p, texto);
  final nivel = _derivarNivel(p, rol, texto, mat);
  final estructura = _derivarEstructura(p, rol, texto);
  final cuello = _derivarCuello(p, rol, texto);
  final solapa = _derivarSolapa(p, rol, estructura);
  final modoUso = _derivarModoUso(p, nivel, rol, texto);
  final silueta = _silueta(p, texto);

  int aislamiento;
  if (p.aislamiento != null) {
    aislamiento = p.aislamiento!.clamp(0, 4);
  } else {
    final base = switch (p.categoria) {
      Categoria.abrigos => texto.contains('ligero') ||
              texto.contains('gabardina') ||
              texto.contains('trench') ||
              texto.contains('impermeable')
          ? 2
          : 4,
      Categoria.chaquetas =>
        rol == 'blazer' ? 1 : (rol == 'chaqueta_punto' ? 2 : 2),
      Categoria.jerseys || Categoria.sudaderas => switch (mat) {
          FamiliaMaterial.lana => 3,
          FamiliaMaterial.punto => 2,
          FamiliaMaterial.algodon => 2,
          FamiliaMaterial.lino => 1,
          _ => 2,
        },
      Categoria.camisas => switch (mat) {
          FamiliaMaterial.lino => 0,
          FamiliaMaterial.lana => 2,
          FamiliaMaterial.denim => 2,
          _ => 1,
        },
      Categoria.camisetas => mat == FamiliaMaterial.lino ? 0 : 1,
      Categoria.polos => mat == FamiliaMaterial.lino ? 0 : 1,
      Categoria.ropaDeportiva => 0,
      Categoria.pantalones => switch (mat) {
          FamiliaMaterial.lino => 0,
          FamiliaMaterial.denim => 2,
          FamiliaMaterial.lana => 2,
          _ => 1,
        },
      Categoria.bermudas => 0,
      Categoria.calzado => 1,
      _ => 0,
    };
    aislamiento = base.clamp(0, 4);
  }

  final volumenBase = switch (silueta) {
    Silueta.slim => 0,
    Silueta.regular => 1,
    Silueta.relaxed => 2,
    Silueta.oversize => 3,
  };
  final volumen = (volumenBase + (nivel >= 4 && aislamiento >= 3 ? 1 : 0))
      .clamp(0, 3);

  final tieneCapucha = cuello == TipoCuello.capucha ||
      texto.contains('capucha') ||
      texto.contains('hoodie');
  final esImpermeable = texto.contains('impermeable') ||
      texto.contains('waterproof') ||
      texto.contains('gore') ||
      mat == FamiliaMaterial.tecnico && p.categoria == Categoria.abrigos;
  final esLigero = aislamiento <= 1 ||
      (nivel <= 3 && mat == FamiliaMaterial.lino);
  final esTranspirable = mat == FamiliaMaterial.lino ||
      mat == FamiliaMaterial.algodon ||
      mat == FamiliaMaterial.seda ||
      mat == FamiliaMaterial.viscosa ||
      mat == FamiliaMaterial.tecnico ||
      mat == FamiliaMaterial.desconocido;

  final esTopBase = nivel == 1 &&
      (p.categoria == Categoria.camisetas ||
          p.categoria == Categoria.camisas ||
          p.categoria == Categoria.polos ||
          p.categoria == Categoria.ropaDeportiva ||
          p.categoria == Categoria.jerseys ||
          p.categoria == Categoria.sudaderas);
  final matCalorMalo = mat == FamiliaMaterial.lana ||
      mat == FamiliaMaterial.piel ||
      mat == FamiliaMaterial.ante ||
      mat == FamiliaMaterial.denim ||
      mat == FamiliaMaterial.punto;
  final calorApto = !esTopBase ||
      (aislamiento <= 1 && !matCalorMalo && esTranspirable);
  // Un material desconocido nunca se penaliza como si fuera grueso: se
  // acepta sin bonificación (regla de honestidad).

  return MetadatosPrenda(
    prenda: p,
    rolEstructural: rol,
    nivelCapa: nivel,
    estructura: estructura,
    aislamiento: aislamiento,
    cuello: cuello,
    tieneSolapa: solapa,
    solapa: p.solapa,
    modoUso: modoUso,
    materialFamilia: mat,
    silueta: silueta,
    volumen: volumen,
    formalidad: p.formalidad.clamp(1, 5),
    estilo: p.estilo,
    tieneCapucha: tieneCapucha,
    esImpermeable: esImpermeable,
    esLigero: esLigero,
    esTranspirable: esTranspirable,
    calorApto: calorApto,
    temporadas: p.estaciones,
    tempMinEfectiva: p.tempMin ?? -20,
    tempMaxEfectiva: p.tempMax ?? 45,
  );
}
