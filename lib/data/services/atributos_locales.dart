import '../../domain/models/enums.dart';

/// Atributos estimados LOCALMENTE para una prenda, a partir de su categoría
/// y subcategoría reconocidas por el clasificador neuronal del dispositivo.
///
/// No es IA generativa ni simula una: es una base de conocimiento del vestuario
/// (material probable, cuello, corte, cierre, textura, estilo, formalidad y
/// ocasiones típicas de cada tipo de prenda), aplicada con transparencia:
/// los campos llegan a la ficha marcados como «sugeridos» y SIEMPRE son
/// editables. 100 % local, gratis y sin ninguna configuración por usuario.
class AtributosLocales {
  /// Claves que devuelve el mapa:
  /// material, cuello, corte, ajuste, longitud, cierre, textura, estampado:
  /// String (campos de texto).
  /// estilo: Estilo (enum). formalidad: int 1-5. usos: List de String.
  static Map<String, Object> estimar({
    required Categoria categoria,
    required String subcategoria,
    required bool tieneColoresSecundarios,
  }) {
    final sub = subcategoria.toLowerCase();
    final datos = <String, Object>{};

    void poner(String clave, Object valor) {
      datos[clave] = valor;
    }

    switch (categoria) {
      case Categoria.camisetas:
        poner('material', 'Algodón');
        poner('cuello', 'Redondo');
        poner('manga', sub.contains('manga larga') ? 'Larga' : 'Corta');
        poner('corte', 'Recto');
        poner('textura', 'Punto liso');
        poner('estilo', Estilo.casual);
        poner('formalidad', 1);
        poner('usos', ['Casual', 'Paseo', 'Deporte']);

      case Categoria.camisas:
        poner('material', sub.contains('lino') ? 'Lino' : 'Algodón');
        poner('cuello', 'Camisero');
        poner('manga', 'Larga');
        poner('cierre', 'Botones');
        poner('longitud', 'A la cadera');
        if (sub.contains('oxford')) {
          poner('textura', 'Piqué o oxford');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
        } else if (sub.contains('vestir')) {
          poner('textura', 'Tejido liso');
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
        } else if (sub.contains('cuadros')) {
          poner('estampado', 'Cuadros');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
        } else if (sub.contains('lino')) {
          poner('textura', 'Lino');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
        } else {
          poner('textura', 'Tejido liso');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
        }
        poner('usos', ['Oficina', 'Formal', 'Casual']);

      case Categoria.polos:
        poner('material', 'Algodón piqué');
        poner('cuello', 'Polo');
        poner('manga', 'Corta');
        poner('estilo', Estilo.casual);
        poner('formalidad', 2);
        poner('usos', ['Casual', 'Paseo']);

      case Categoria.jerseys:
        poner('material', 'Lana mezcla');
        poner('manga', 'Larga');
        poner('textura', 'Punto');
        if (sub.contains('cardigan') || sub.contains('cárdigan')) {
          poner('cuello', 'Abierto');
          poner('cierre', 'Botones');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
        } else if (sub.contains('cuello pico') || sub.contains('v-neck') ||
            sub.contains('pico')) {
          poner('cuello', 'Pico');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
        } else if (sub.contains('cuello vuelto') || sub.contains('tortuga') ||
            sub.contains('turtleneck')) {
          poner('cuello', 'Vuelto');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
        } else {
          poner('cuello', 'Redondo');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
        }
        poner('usos', ['Oficina', 'Casual']);

      case Categoria.sudaderas:
        poner('material', 'Felpa de algodón');
        poner('manga', 'Larga');
        poner('cuello', sub.contains('capucha') ? 'Capucha' : 'Redondo');
        poner('corte', 'Recto');
        poner('estilo', Estilo.callejero);
        poner('formalidad', 1);
        poner('usos', ['Casual', 'Deporte', 'Paseo']);

      case Categoria.chaquetas:
        if (sub.contains('americana')) {
          poner('material', 'Lana o mezcla');
          poner('cierre', 'Botones');
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
          poner('usos', ['Oficina', 'Formal']);
        } else if (sub.contains('cuero') || sub.contains('moto')) {
          poner('material', 'Cuero');
          poner('cierre', 'Cremallera');
          poner('estilo', Estilo.callejero);
          poner('formalidad', 2);
          poner('usos', ['Casual', 'Paseo']);
        } else if (sub.contains('vaquera') || sub.contains('denim')) {
          poner('material', 'Denim');
          poner('cierre', 'Botones');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
          poner('usos', ['Casual', 'Paseo']);
        } else if (sub.contains('bomber')) {
          poner('material', 'Nailon o poliéster');
          poner('cierre', 'Cremallera');
          poner('estilo', Estilo.callejero);
          poner('formalidad', 2);
          poner('usos', ['Casual', 'Paseo']);
        } else {
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
          poner('usos', ['Casual', 'Paseo']);
        }
        if (sub.contains('impermeable') || sub.contains('chubasquero')) {
          poner('material', 'Poliéster técnico');
        }

      case Categoria.abrigos:
        poner('material', 'Lana');
        poner('manga', 'Larga');
        if (sub.contains('gabardina') || sub.contains('trench')) {
          poner('cierre', 'Botones');
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
          poner('usos', ['Oficina', 'Formal', 'Paseo']);
        } else if (sub.contains('plumífero') || sub.contains('pluma')) {
          poner('material', 'Poliéster acolchado');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
          poner('usos', ['Casual', 'Paseo']);
        } else if (sub.contains('parka')) {
          poner('material', 'Poliéster técnico');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
          poner('usos', ['Casual', 'Paseo']);
        } else {
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
          poner('usos', ['Oficina', 'Formal']);
        }

      case Categoria.pantalones:
        if (sub.contains('vaquero') || sub.contains('denim')) {
          poner('material', 'Denim');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
        } else if (sub.contains('vestir') || sub.contains('traje')) {
          poner('material', 'Lana o mezcla');
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
        } else if (sub.contains('chino')) {
          poner('material', 'Algodón');
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
        } else {
          poner('material', 'Algodón');
          poner('estilo', Estilo.casual);
          poner('formalidad', 2);
        }
        poner('corte', sub.contains('pitillo') || sub.contains('slim')
            ? 'Slim'
            : 'Recto');
        poner('longitud', 'Al tobillo');
        poner('usos', ['Casual', 'Oficina', 'Paseo']);

      case Categoria.bermudas:
        poner('material', 'Algodón');
        poner('longitud', 'A la rodilla');
        poner('estilo', Estilo.casual);
        poner('formalidad', 1);
        poner('usos', ['Casual', 'Paseo', 'Deporte']);

      case Categoria.ropaDeportiva:
        poner('material', 'Poliéster técnico');
        poner('textura', 'Transpirable');
        poner('estilo', Estilo.deportivo);
        poner('formalidad', 1);
        poner('usos', ['Deporte']);

      case Categoria.calzado:
        if (sub.contains('zapatilla') || sub.contains('sneaker')) {
          poner('material', 'Sintético y tela');
          poner('estilo', Estilo.deportivo);
          poner('formalidad', 1);
          poner('usos', ['Casual', 'Deporte', 'Paseo']);
        } else if (sub.contains('mocasin') || sub.contains('loafer')) {
          poner('material', 'Cuero');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
          poner('usos', ['Oficina', 'Formal', 'Paseo']);
        } else if (sub.contains('vestir') || sub.contains('oxford')) {
          poner('material', 'Cuero');
          poner('estilo', Estilo.formal);
          poner('formalidad', 4);
          poner('usos', ['Oficina', 'Formal']);
        } else {
          poner('formalidad', 2);
          poner('estilo', Estilo.casual);
        }

      case Categoria.relojes:
        poner('material', 'Acero');
        poner('estilo', Estilo.clasico);
        poner('formalidad', 3);
        poner('usos', ['Casual', 'Oficina', 'Formal']);

      case Categoria.cinturones:
        poner('material', 'Cuero');
        poner('estilo', Estilo.clasico);
        poner('formalidad', 3);
        poner('usos', ['Casual', 'Oficina']);

      case Categoria.sombreros:
        if (sub.contains('gorro') || sub.contains('beanie')) {
          poner('material', 'Punto o lana');
          poner('estilo', Estilo.casual);
          poner('formalidad', 1);
          poner('usos', ['Casual', 'Paseo']);
        } else {
          poner('material', 'Lana fieltro');
          poner('estilo', Estilo.clasico);
          poner('formalidad', 3);
          poner('usos', ['Oficina', 'Formal', 'Paseo']);
        }

      case Categoria.gorras:
        poner('material', 'Algodón');
        poner('estilo', Estilo.callejero);
        poner('usos', ['Paseo', 'Deporte']);

      case Categoria.bufandas:
        poner('material', 'Lana');
        poner('textura', 'Punto');
        poner('usos', ['Casual', 'Oficina']);

      case Categoria.guantes:
        poner('material', 'Lana');
        poner('usos', ['Casual', 'Oficina']);

      case Categoria.gafas:
        poner('material', 'Plástico');
        poner('usos', ['Paseo', 'Casual']);

      case Categoria.otrosComplementos:
        break;
    }

    // Estampado honesto: el detector de color ve varios colores dominantes
    // → la prenda es multicolor; con un solo color se sugiere lisa.
    if (tieneColoresSecundarios) {
      poner('estampado', 'Multicolor');
    }

    _agregarSastre(datos, categoria, subcategoria);
    return datos;
  }

  /// Estructura, capa, aislamiento, rol estructural, temporada y rango
  /// térmico estimados por reglas locales a partir de la categoría y la
  /// subcategoría. Son valores editables y marcados como «regla», nunca
  /// como detectados por visión.
  static void _agregarSastre(
    Map<String, Object> datos,
    Categoria categoria,
    String subcategoria,
  ) {
    final sub = subcategoria.toLowerCase();
    void poner(String clave, Object valor) => datos[clave] = valor;

    // Rol estructural real (no solo la categoría comercial).
    final rol = switch (categoria) {
      Categoria.camisetas => 'camiseta',
      Categoria.camisas => 'camisa',
      Categoria.polos => 'polo',
      Categoria.jerseys =>
        (sub.contains('cardigan') || sub.contains('cárdigan'))
            ? 'cardigan'
            : 'jersey',
      Categoria.sudaderas => 'sudadera',
      Categoria.chaquetas => (sub.contains('americana') || sub.contains('blazer'))
          ? 'blazer'
          : ((sub.contains('vaquera') ||
                  sub.contains('denim') ||
                  sub.contains('bomber') ||
                  sub.contains('cuero') ||
                  sub.contains('moto'))
              ? 'cazadora'
              : 'chaqueta'),
      Categoria.abrigos => 'abrigo',
      Categoria.pantalones => 'pantalon',
      Categoria.bermudas => 'bermuda',
      Categoria.ropaDeportiva => 'deportiva',
      Categoria.calzado => 'calzado',
      Categoria.relojes => 'reloj',
      Categoria.cinturones => 'cinturon',
      Categoria.sombreros => 'sombrero',
      Categoria.gorras => 'gorra',
      Categoria.bufandas => 'bufanda',
      Categoria.guantes => 'guantes',
      Categoria.gafas => 'gafas',
      Categoria.otrosComplementos => 'complemento',
    };
    poner('rolEstructural', rol);

    // Nivel de capa (solo prendas de tronco superior).
    final nivel = switch (categoria) {
      Categoria.camisetas ||
      Categoria.camisas ||
      Categoria.polos =>
        1,
      Categoria.jerseys || Categoria.sudaderas => 2,
      Categoria.chaquetas => 3,
      Categoria.abrigos => 4,
      _ => null,
    };
    if (nivel != null) poner('nivelCapa', nivel);

    // Estructura real de la prenda.
    final estructura = switch (categoria) {
      Categoria.camisetas ||
      Categoria.polos ||
      Categoria.sudaderas ||
      Categoria.jerseys =>
        'fluida',
      Categoria.camisas => (sub.contains('vestir') || sub.contains('oxford'))
          ? 'estructurada'
          : 'semiestructurada',
      Categoria.chaquetas =>
        (sub.contains('americana') || sub.contains('blazer'))
            ? 'estructurada'
            : ((sub.contains('vaquera') ||
                    sub.contains('bomber') ||
                    sub.contains('cuero') ||
                    sub.contains('moto'))
                ? 'semiestructurada'
                : 'fluida'),
      Categoria.abrigos =>
        (sub.contains('plum') || sub.contains('parka') || sub.contains('gabardina') || sub.contains('trench'))
            ? 'semiestructurada'
            : 'estructurada',
      Categoria.pantalones =>
        (sub.contains('vestir') || sub.contains('traje'))
            ? 'estructurada'
            : 'semiestructurada',
      Categoria.bermudas => 'fluida',
      Categoria.ropaDeportiva => 'fluida',
      Categoria.calzado => (sub.contains('vestir') || sub.contains('oxford'))
          ? 'estructurada'
          : 'semiestructurada',
      _ => null,
    };
    if (estructura != null) poner('estructura', estructura);

    // Grosor / aislamiento orientativo 0..4.
    final aislamiento = switch (categoria) {
      Categoria.camisetas => sub.contains('larga') ? 1 : 0,
      Categoria.camisas => sub.contains('lino')
          ? 0
          : (sub.contains('franela') || sub.contains('lana') ? 2 : 1),
      Categoria.polos => 0,
      Categoria.jerseys => (sub.contains('grueso') ||
              sub.contains('gordo') ||
              sub.contains('lana'))
          ? 3
          : 2,
      Categoria.sudaderas => 2,
      Categoria.chaquetas => (sub.contains('plum') ||
              sub.contains('acolchad') ||
              sub.contains('invierno'))
          ? 3
          : (sub.contains('americana') || sub.contains('blazer')
              ? 1
              : 2),
      Categoria.abrigos => (sub.contains('plum') || sub.contains('parka'))
          ? 4
          : ((sub.contains('gabardina') || sub.contains('trench')) ? 2 : 3),
      Categoria.pantalones => sub.contains('denim') || sub.contains('vaquero')
          ? 2
          : (sub.contains('vestir') || sub.contains('lana') ? 2 : 1),
      Categoria.bermudas => 0,
      Categoria.ropaDeportiva => 0,
      Categoria.guantes || Categoria.bufandas || Categoria.sombreros => 3,
      Categoria.calzado => sub.contains('bota') ? 2 : 1,
      _ => null,
    };
    if (aislamiento != null) poner('aislamiento', aislamiento);

    // Solapa y modo de uso solo cuando la prenda exterior la tiene.
    if (categoria == Categoria.chaquetas &&
        (sub.contains('americana') ||
            sub.contains('blazer') ||
            sub.contains('chaqueta') ||
            sub.contains('cazadora') ||
            sub.contains('bomber'))) {
      poner('solapa', (sub.contains('americana') || sub.contains('blazer'))
          ? 'si'
          : 'no');
      poner('modoUso', 'ambas');
    } else if (categoria == Categoria.abrigos) {
      poner('solapa', 'si');
      poner('modoUso', 'ambas');
    } else if (categoria == Categoria.jerseys && datos['rolEstructural'] == 'cardigan') {
      poner('modoUso', 'abierta');
    }

    // Temporada recomendada (estimada, editable).
    final estaciones = switch (categoria) {
      Categoria.abrigos ||
      Categoria.bufandas ||
      Categoria.guantes ||
      Categoria.sombreros =>
        {Estacion.otono, Estacion.invierno},
      Categoria.jerseys ||
      Categoria.sudaderas ||
      Categoria.chaquetas =>
        {Estacion.otono, Estacion.invierno, Estacion.primavera},
      Categoria.bermudas || Categoria.ropaDeportiva =>
        {Estacion.primavera, Estacion.verano},
      Categoria.camisetas || Categoria.polos =>
        {Estacion.primavera, Estacion.verano, Estacion.otono},
      _ => sub.contains('lino') || sub.contains('liger')
          ? {Estacion.primavera, Estacion.verano}
          : Estacion.values.toSet(),
    };
    poner('estaciones', estaciones);

    // Rango térmico orientativo: parte del valor de la categoría y se afina
    // con el aislamiento estimado.
    var tMin = categoria.tempMinDefecto;
    var tMax = categoria.tempMaxDefecto;
    if (aislamiento != null) {
      if (aislamiento >= 3) {
        tMin = tMin - 2;
        tMax = tMax + 2;
      } else if (aislamiento == 0) {
        tMin = tMin + 2;
        tMax = tMax + 2;
      }
    }
    poner('tempMin', tMin);
    poner('tempMax', tMax);
  }

  /// Confianza independiente (0..1) de cada atributo estimado por reglas.
  /// La subcategoría concreta sube la confianza de los atributos que de ella
  /// dependen; los valores genéricos quedan en una franja más baja.
  static Map<String, double> confianzas({
    required Categoria? categoria,
    required String subcategoria,
  }) {
    if (categoria == null) return const {};
    final concreta = subcategoria.trim().isNotEmpty;
    final base = concreta ? 0.62 : 0.5;
    final mapa = <String, double>{
      'material': base,
      'cuello': base + 0.04,
      'manga': base + 0.03,
      'corte': base - 0.02,
      'ajuste': base - 0.08,
      'longitud': base,
      'cierre': base,
      'estampado': base - 0.05,
      'textura': base - 0.02,
      'estilo': base,
      'formalidad': base,
      'usos': base,
      'rolEstructural': base + 0.1,
      'nivelCapa': base + 0.06,
      'estructura': base - 0.04,
      'aislamiento': base - 0.08,
      'solapa': base - 0.1,
      'modoUso': base - 0.1,
      'estaciones': base - 0.06,
      'tempMin': base - 0.1,
      'tempMax': base - 0.1,
    };
    return {
      for (final e in mapa.entries)
        e.key: e.value.clamp(0.2, 0.85).toDouble(),
    };
  }
}
