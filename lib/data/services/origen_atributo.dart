/// Procedencia de un dato de la ficha de una prenda.
///
/// Se guarda por atributo en `Items.origenAtributos` para que la ficha pueda
/// distinguir siempre qué vio el modelo, qué estimó, qué infirió una regla
/// local y qué escribió el usuario. Las correcciones del usuario tienen
/// prioridad y nunca se sobreescriben con un análisis posterior.
enum OrigenAtributo {
  /// Confirmado visualmente por el modelo de visión o el clasificador local
  /// (categoría, subcategoría con margen de confianza, colores dominantes).
  detectado,

  /// Estimado con confianza media o a partir de una señal parcial (por
  /// ejemplo, un color con poca presencia o sin separación del fondo).
  estimado,

  /// Inferido por reglas locales deterministas (material probable, cuello,
  /// estructura, grosor, formalidad…): conocimiento de vestuario, nunca
  /// detección visual.
  regla,

  /// Escrito o corregido por el usuario.
  usuario;

  String get etiqueta => switch (this) {
        OrigenAtributo.detectado => 'detectado',
        OrigenAtributo.estimado => 'estimado',
        OrigenAtributo.regla => 'inferido por reglas',
        OrigenAtributo.usuario => 'escrito por ti',
      };

  static OrigenAtributo? desdeClave(String? clave) {
    if (clave == null) return null;
    for (final o in OrigenAtributo.values) {
      if (o.name == clave) return o;
    }
    return null;
  }
}
