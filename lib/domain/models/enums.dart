/// Catálogo completo de categorías del armario.
enum Categoria {
  camisetas,
  camisas,
  polos,
  jerseys,
  sudaderas,
  chaquetas,
  abrigos,
  pantalones,
  bermudas,
  ropaDeportiva,
  calzado,
  relojes,
  cinturones,
  sombreros,
  gorras,
  bufandas,
  guantes,
  gafas,
  otrosComplementos;

  String get etiqueta => switch (this) {
        Categoria.camisetas => 'Camisetas',
        Categoria.camisas => 'Camisas',
        Categoria.polos => 'Polos',
        Categoria.jerseys => 'Jerseys',
        Categoria.sudaderas => 'Sudaderas',
        Categoria.chaquetas => 'Chaquetas',
        Categoria.abrigos => 'Abrigos',
        Categoria.pantalones => 'Pantalones',
        Categoria.bermudas => 'Bermudas',
        Categoria.ropaDeportiva => 'Ropa deportiva',
        Categoria.calzado => 'Calzado',
        Categoria.relojes => 'Relojes',
        Categoria.cinturones => 'Cinturones',
        Categoria.sombreros => 'Sombreros',
        Categoria.gorras => 'Gorras',
        Categoria.bufandas => 'Bufandas',
        Categoria.guantes => 'Guantes',
        Categoria.gafas => 'Gafas',
        Categoria.otrosComplementos => 'Otros complementos',
      };

  /// Temperatura mínima cómoda por defecto (°C) si el usuario no la indica.
  double get tempMinDefecto => switch (this) {
        Categoria.jerseys => 2,
        Categoria.abrigos => -5,
        Categoria.bufandas => -5,
        Categoria.guantes => -10,
        Categoria.sudaderas => 8,
        Categoria.chaquetas => 5,
        Categoria.camisas => 12,
        Categoria.pantalones => 5,
        Categoria.camisetas => 18,
        Categoria.polos => 16,
        Categoria.bermudas => 22,
        Categoria.ropaDeportiva => 5,
        Categoria.calzado => 0,
        Categoria.relojes => -10,
        Categoria.cinturones => -10,
        Categoria.sombreros => 5,
        Categoria.gorras => 5,
        Categoria.gafas => 15,
        Categoria.otrosComplementos => -10,
      };

  /// Temperatura máxima cómoda por defecto (°C) si el usuario no la indica.
  double get tempMaxDefecto => switch (this) {
        Categoria.jerseys => 16,
        Categoria.abrigos => 10,
        Categoria.bufandas => 10,
        Categoria.guantes => 8,
        Categoria.sudaderas => 20,
        Categoria.chaquetas => 18,
        Categoria.camisas => 32,
        Categoria.pantalones => 35,
        Categoria.camisetas => 40,
        Categoria.polos => 35,
        Categoria.bermudas => 42,
        Categoria.ropaDeportiva => 30,
        Categoria.calzado => 35,
        Categoria.relojes => 45,
        Categoria.cinturones => 45,
        Categoria.sombreros => 30,
        Categoria.gorras => 35,
        Categoria.gafas => 45,
        Categoria.otrosComplementos => 45,
      };

  /// Rol que desempeña la categoría dentro de un outfit.
  ///
  /// La ropa deportiva se decide por subcategoría: pantalón, malla o short
  /// van a la parte inferior; el resto, a la superior.
  Rol get rol => switch (this) {
        Categoria.camisetas ||
        Categoria.camisas ||
        Categoria.polos ||
        Categoria.jerseys ||
        Categoria.sudaderas ||
        Categoria.ropaDeportiva =>
          Rol.parteSuperior,
        Categoria.pantalones || Categoria.bermudas => Rol.parteInferior,
        Categoria.calzado => Rol.calzado,
        Categoria.chaquetas || Categoria.abrigos => Rol.abrigo,
        Categoria.relojes => Rol.reloj,
        Categoria.cinturones => Rol.cinturon,
        Categoria.sombreros => Rol.complemento,
        Categoria.gorras => Rol.complemento,
        _ => Rol.complemento,
      };

  /// Rol con la subcategoría en cuenta (necesario para ropa deportiva).
  Rol rolPara(Ocasion ocasion, {String subcategoria = ''}) {
    if (this != Categoria.ropaDeportiva) return rol;
    final s = subcategoria.toLowerCase();
    final esInferior = s.contains('pantalon') ||
        s.contains('pantalón') ||
        s.contains('malla') ||
        s.contains('legging') ||
        s.contains('culotte') ||
        s.contains('short');
    return esInferior ? Rol.parteInferior : Rol.parteSuperior;
  }
}

/// Papel que juega un artículo dentro de un conjunto (outfit).
enum Rol {
  parteSuperior,
  parteInferior,
  calzado,
  abrigo,
  reloj,
  cinturon,
  complemento;

  String get etiqueta => switch (this) {
        Rol.parteSuperior => 'Parte superior',
        Rol.parteInferior => 'Parte inferior',
        Rol.calzado => 'Calzado',
        Rol.abrigo => 'Abrigo',
        Rol.reloj => 'Reloj',
        Rol.cinturon => 'Cinturón',
        Rol.complemento => 'Complemento',
      };
}

/// Estaciones del año. Un artículo puede pertenecer a varias.
enum Estacion {
  primavera,
  verano,
  otono,
  invierno;

  String get etiqueta => switch (this) {
        Estacion.primavera => 'Primavera',
        Estacion.verano => 'Verano',
        Estacion.otono => 'Otoño',
        Estacion.invierno => 'Invierno',
      };
}

/// Estilo de vestir del artículo.
enum Estilo {
  casual,
  formal,
  deportivo,
  callejero,
  clasico;

  String get etiqueta => switch (this) {
        Estilo.casual => 'Casual',
        Estilo.formal => 'Formal',
        Estilo.deportivo => 'Deportivo',
        Estilo.callejero => 'Callejero',
        Estilo.clasico => 'Clásico',
      };
}

/// Disponibilidad actual del artículo.
enum Disponibilidad {
  disponible,
  enUso,
  lavandose,
  noDisponible;

  String get etiqueta => switch (this) {
        Disponibilidad.disponible => 'Disponible',
        Disponibilidad.enUso => 'En uso',
        Disponibilidad.lavandose => 'Lavándose',
        Disponibilidad.noDisponible => 'No disponible',
      };
}

/// Tipo de ocasión para la que se genera un outfit.
enum Ocasion {
  normal,
  formal,
  paseo,
  deporte;

  String get etiqueta => switch (this) {
        Ocasion.normal => 'Día normal',
        Ocasion.formal => 'Ocasión formal',
        Ocasion.paseo => 'Paseo',
        Ocasion.deporte => 'Deporte',
      };

  /// Formalidad objetivo (1 muy informal … 5 muy formal).
  int get formalidadObjetivo => switch (this) {
        Ocasion.normal => 2,
        Ocasion.formal => 4,
        Ocasion.paseo => 1,
        Ocasion.deporte => 2,
      };
}

/// Valoración que el usuario da a un outfit sugerido. Alimenta el
/// aprendizaje local, explicable, del motor de recomendaciones.
enum ValoracionOutfit {
  gusto,
  disgusto,
  cambiado;

  String get etiqueta => switch (this) {
        ValoracionOutfit.gusto => 'Me gusta',
        ValoracionOutfit.disgusto => 'No me gusta',
        ValoracionOutfit.cambiado => 'He cambiado una prenda',
      };
}
