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

    return datos;
  }
}
