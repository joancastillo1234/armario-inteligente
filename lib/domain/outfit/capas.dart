import '../../data/database/app_database.dart';
import '../models/enums.dart';

/// Posición de una prenda dentro del conjunto.
///
/// El motor y la interfaz comparten este modelo: no hay dos criterios
/// distintos sobre qué prenda es la exterior. El orden de la enumeración va
/// de fuera hacia dentro (el abrigo es lo primero que se ve, la camisa lo
/// último).
enum Capa {
  abrigo,
  americana,
  chaqueta,
  cardigan,
  jersey,
  camisa,
  base;

  /// Posición de visualización: menor = más exterior.
  int get orden => index;

  String get etiqueta => switch (this) {
        Capa.abrigo => 'Abrigo',
        Capa.americana => 'Americana',
        Capa.chaqueta => 'Chaqueta',
        Capa.cardigan => 'Cárdigan',
        Capa.jersey => 'Jersey',
        Capa.camisa => 'Camisa',
        Capa.base => 'Camiseta',
      };

  /// Capas que se llevan por encima de una camisa.
  bool get esCapaExterior => this == Capa.abrigo || this == Capa.americana;
}

/// Clasifica una prenda en su capa real a partir de categoría, subcategoría,
/// nombre y formalidad.
Capa capaDe(Prenda p) {
  final texto = '${p.nombre} ${p.subcategoria}'.toLowerCase();
  switch (p.categoria) {
    case Categoria.abrigos:
      return Capa.abrigo;
    case Categoria.chaquetas:
      final esTraje = texto.contains('americana') ||
          texto.contains('blazer') ||
          texto.contains('traje') ||
          p.formalidad >= 4;
      return esTraje ? Capa.americana : Capa.chaqueta;
    case Categoria.jerseys:
      final esCardigan = texto.contains('cardigan') || texto.contains('cárdigan');
      return esCardigan ? Capa.cardigan : Capa.jersey;
    case Categoria.sudaderas:
      return Capa.jersey;
    case Categoria.camisas:
      return Capa.camisa;
    case Categoria.camisetas:
    case Categoria.polos:
    case Categoria.ropaDeportiva:
      return Capa.base;
    default:
      return Capa.base;
  }
}

/// Prendas superiores ordenadas de exterior a interior.
List<Prenda> ordenarCapas(List<Prenda> superiores) {
  final copia = List<Prenda>.from(superiores);
  copia.sort((a, b) {
    final diferencia = capaDe(a).orden.compareTo(capaDe(b).orden);
    return diferencia != 0 ? diferencia : a.id.compareTo(b.id);
  });
  return copia;
}

/// Orden visual completo del conjunto, de arriba abajo:
/// sombrero/gorra → abrigo → americana/chaqueta → cárdigan → jersey →
/// camisa → pantalón → zapatos → cinturón → reloj.
///
/// Es la única fuente de verdad para pintar un outfit: la usan tanto la
/// tarjeta como las pantallas de conjuntos, historial y calendario.
List<Prenda> ordenVisualOutfit(Map<Rol, List<Prenda>> porRol) {
  final sombreros = <Prenda>[
    ...?porRol[Rol.complemento]?.where((p) =>
        p.categoria == Categoria.sombreros || p.categoria == Categoria.gorras),
  ];
  final superiores = ordenarCapas(porRol[Rol.parteSuperior] ?? const []);
  return <Prenda>[
    ...sombreros,
    ...?porRol[Rol.abrigo],
    ...superiores,
    ...?porRol[Rol.parteInferior],
    ...?porRol[Rol.calzado],
    ...?porRol[Rol.cinturon],
    ...?porRol[Rol.reloj],
  ];
}

/// Orden de vestir: de la prenda más interna a la más externa.
///
/// Útil para animaciones, listas de texto y para explicar el conjunto.
List<Prenda> ordenDeVestir(Map<Rol, List<Prenda>> porRol) {
  final visual = ordenVisualOutfit(porRol);
  final superiores = <Prenda>{
    ...?porRol[Rol.parteSuperior],
  };
  final invertidas = ordenarCapas(superiores.toList()).reversed.toList();
  final resto = visual
      .where((p) => !superiores.contains(p))
      .where((p) => p.categoria != Categoria.sombreros && p.categoria != Categoria.gorras)
      .toList();
  // Camisa → jersey → abrigo, y después el resto (pantalón, calzado…).
  return <Prenda>[...invertidas, ...resto];
}
