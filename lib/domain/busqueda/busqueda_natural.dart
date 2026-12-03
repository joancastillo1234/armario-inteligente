import 'package:material_ui/material_ui.dart' show Color;

import '../../core/utils/colores.dart';
import '../../data/database/app_database.dart';
import '../../domain/models/enums.dart';

/// Filtros interpretados a partir de una búsqueda en lenguaje natural.
///
/// Ejemplos admitidos: «camisetas azul marino», «ropa para días fríos»,
/// «prendas deportivas», «pantalones para verano», «formal»…
class FiltrosBusqueda {
  Categoria? categoria;
  final Set<Color> colores = {};
  Estacion? estacion;
  Estilo? estilo;
  Disponibilidad? disponibilidad;

  /// Temperatura máxima pedida («días fríos» → prendas que aguantan frío).
  double? tempMaxDeseada;

  /// Temperatura mínima pedida («para calor» → prendas de calor).
  double? tempMinDeseada;

  bool get vacia =>
      categoria == null &&
      colores.isEmpty &&
      estacion == null &&
      estilo == null &&
      disponibilidad == null &&
      tempMaxDeseada == null &&
      tempMinDeseada == null;

  /// Etiquetas de lo interpretado, para mostrarlas bajo el buscador.
  List<String> get etiquetas => [
        if (categoria != null) 'Categoría: ${categoria!.etiqueta}',
        if (estilo != null) 'Estilo: ${estilo!.etiqueta}',
        if (estacion != null) 'Temporada: ${estacion!.etiqueta}',
        if (disponibilidad != null)
          'Disponibilidad: ${disponibilidad!.etiqueta}',
        if (colores.isNotEmpty) 'Color: ${colores.length} tono(s)',
        if (tempMaxDeseada != null) 'Para frío',
        if (tempMinDeseada != null) 'Para calor',
      ];
}

/// Interpreta una consulta en lenguaje natural española y la convierte en
/// filtros estructurados sobre el armario.
///
/// Es una interpretación por palabras clave (local, sin IA, instantánea y
/// privada); las palabras desconocidas se ignoran sin romper el filtro.
FiltrosBusqueda interpretarBusqueda(String consulta) {
  final filtros = FiltrosBusqueda();
  final texto = _normalizar(consulta);
  if (texto.isEmpty) return filtros;

  // ---- Categorías (con plurales y sinónimos frecuentes) -----------------
  const categorias = <Categoria, List<String>>{
    Categoria.camisetas: ['camiseta', 't-shirt', 'tshirt'],
    Categoria.camisas: ['camisa', 'blusa'],
    Categoria.polos: ['polo'],
    Categoria.jerseys: ['jersey', 'sueter', 'pullover', 'cardigan'],
    Categoria.sudaderas: ['sudadera', 'hoodie'],
    Categoria.chaquetas: ['chaqueta', 'blazer', 'cazadora', 'bomber'],
    Categoria.abrigos: ['abrigo', 'parka', 'gabardina'],
    Categoria.pantalones: ['pantalon', 'jean', 'vaquero', 'chino'],
    Categoria.bermudas: ['bermuda', 'short'],
    Categoria.ropaDeportiva: ['deportiva', 'deportivo', 'training'],
    Categoria.calzado: ['calzado', 'zapato', 'zapatilla', 'bota', 'sandalia'],
    Categoria.relojes: ['reloj'],
    Categoria.cinturones: ['cinturon'],
    Categoria.gorras: ['gorra', 'sombrero', 'beanie'],
    Categoria.bufandas: ['bufanda', 'panuela', 'scarf'],
    Categoria.guantes: ['guante'],
    Categoria.gafas: ['gafa', 'lentes'],
    Categoria.otrosComplementos: ['complemento', 'accesorio'],
  };
  for (final entrada in categorias.entries) {
    for (final clave in entrada.value) {
      if (texto.contains(clave)) {
        filtros.categoria = entrada.key;
        break;
      }
    }
    if (filtros.categoria != null) break;
  }

  // ---- Colores ----------------------------------------------------------
  // Se busca el nombre y también su raíz sin género/plural («rojo» →
  // «roj») para que «rojas», «blancos» o «verdes» también funcionen.
  for (final (nombre, valor) in paletaBase) {
    final clave = _normalizar(nombre);
    final raiz = _raizColor(clave);
    if (texto.contains(clave) ||
        (raiz != null && texto.contains(raiz))) {
      filtros.colores.add(colorDePaleta(valor));
    }
  }

  // ---- Estaciones -------------------------------------------------------
  if (texto.contains('verano')) filtros.estacion = Estacion.verano;
  if (texto.contains('invierno')) filtros.estacion = Estacion.invierno;
  if (texto.contains('primavera')) filtros.estacion = Estacion.primavera;
  if (texto.contains('otono') || texto.contains('otono')) {
    filtros.estacion = Estacion.otono;
  }

  // ---- Temperatura ------------------------------------------------------
  if (texto.contains('frio') ||
      texto.contains('frias') ||
      texto.contains('abrig')) {
    // Prendas cómodas con frío: que aguanten hasta unos 10 °C o menos.
    filtros.tempMaxDeseada = 14;
  }
  if (texto.contains('calor') ||
      texto.contains('caluroso') ||
      texto.contains('verano')) {
    filtros.tempMinDeseada = 20;
  }

  // ---- Estilo -----------------------------------------------------------
  if (texto.contains('formal') || texto.contains('elegante')) {
    filtros.estilo = Estilo.formal;
  }
  if (texto.contains('deportiv')) filtros.estilo = Estilo.deportivo;
  if (texto.contains('callejero') || texto.contains('streetwear')) {
    filtros.estilo = Estilo.callejero;
  }
  if (texto.contains('clasico')) filtros.estilo = Estilo.clasico;
  if (texto.contains('casual')) filtros.estilo = Estilo.casual;

  // ---- Disponibilidad ---------------------------------------------------
  if (texto.contains('limpia') || texto.contains('disponible')) {
    filtros.disponibilidad = Disponibilidad.disponible;
  }
  if (texto.contains('lavando') || texto.contains('sucia')) {
    filtros.disponibilidad = Disponibilidad.lavandose;
  }

  return filtros;
}

/// ¿Cumple la prenda los filtros interpretados? Aplicado en memoria sobre
/// los resultados de la base de datos.
bool cumpleFiltros(Prenda prenda, FiltrosBusqueda f) {
  if (f.vacia) return true;
  if (f.categoria != null && prenda.categoria != f.categoria) return false;
  if (f.estacion != null && !prenda.estaciones.contains(f.estacion)) {
    return false;
  }
  if (f.estilo != null && prenda.estilo != f.estilo) return false;
  if (f.disponibilidad != null && prenda.disponibilidad != f.disponibilidad) {
    return false;
  }
  if (f.tempMaxDeseada != null) {
    final max = prenda.tempMax ?? 45;
    // La prenda debe aguantar bien el frío pedido.
    if (max > f.tempMaxDeseada! + 3) return false;
  }
  if (f.tempMinDeseada != null) {
    final min = prenda.tempMin ?? -20;
    if (min < f.tempMinDeseada! - 3) return false;
  }
  if (f.colores.isNotEmpty) {
    final principal = colorDeHex(prenda.colorPrincipal);
    final secundarios = coloresSecundariosDe(prenda.coloresSecundarios);
    final coincide = f.colores.any((c) =>
        coloresParecidos(c, principal) ||
        secundarios.any((s) => coloresParecidos(c, s)));
    if (!coincide) return false;
  }
  return true;
}

/// ¿Cumple la prenda los filtros interpretados? Aplicado en memoria sobre
/// los resultados de la base de datos.

/// Raíz de un nombre de color sin desinencias de género y número:
/// «rojo» → «roj», «blancos» → «blanc». Devuelve null si la raíz queda
/// demasiado corta para ser fiable.
String? _raizColor(String clave) {
  final sinPlural = clave.endsWith('s') && clave.length > 3
      ? clave.substring(0, clave.length - 1)
      : clave;
  final raiz = sinPlural.endsWith('o') || sinPlural.endsWith('a')
      ? sinPlural.substring(0, sinPlural.length - 1)
      : sinPlural;
  return raiz.length >= 3 ? raiz : null;
}

String _normalizar(String s) => s
    .trim()
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ñ', 'n');
