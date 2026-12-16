import 'package:drift/drift.dart';

import '../../domain/models/enums.dart';

/// Convierte el conjunto de estaciones en una máscara de bits entera.
class EstacionesConvertidor extends TypeConverter<Set<Estacion>, int> {
  const EstacionesConvertidor();

  @override
  Set<Estacion> fromSql(int desdeDb) => {
        for (final e in Estacion.values)
          if ((desdeDb >> e.index) & 1 == 1) e,
      };

  @override
  int toSql(Set<Estacion> valor) =>
      valor.fold(0, (acc, e) => acc | (1 << e.index));
}

/// Ficha completa de un artículo del armario.
@DataClassName('Prenda')
class Items extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get nombre => text().withLength(min: 1, max: 150)();
  IntColumn get categoria => intEnum<Categoria>()();
  TextColumn get subcategoria => text().withDefault(const Constant(''))();

  /// Color principal en formato '#RRGGBB'.
  TextColumn get colorPrincipal => text()();

  /// Colores secundarios separados por comas ('#RRGGBB,#RRGGBB').
  TextColumn get coloresSecundarios => text().withDefault(const Constant(''))();

  /// Máscara de bits de [Estacion]; por defecto, todas las estaciones.
  IntColumn get estaciones =>
      integer().map(const EstacionesConvertidor()).withDefault(const Constant(15))();

  /// Rango de temperatura cómodo de uso (°C). Nulo = sin límite definido.
  RealColumn get tempMin => real().nullable()();
  RealColumn get tempMax => real().nullable()();

  IntColumn get estilo =>
      intEnum<Estilo>().withDefault(const Constant(0))(); // 0 = casual

  /// Formalidad de 1 (muy informal) a 5 (muy formal).
  IntColumn get formalidad => integer().withDefault(const Constant(2))();

  TextColumn get material => text().nullable()();

  IntColumn get disponibilidad =>
      intEnum<Disponibilidad>().withDefault(const Constant(0))();

  /// Ruta de la fotografía optimizada y de la miniatura.
  TextColumn get fotoPath => text().nullable()();
  TextColumn get thumbPath => text().nullable()();

  DateTimeColumn get fechaAlta => dateTime().withDefault(currentDateAndTime)();
  IntColumn get vecesUsado => integer().withDefault(const Constant(0))();
  DateTimeColumn get ultimoUso => dateTime().nullable()();

  // ---- Atributos físicos observables (v2). -------------------------------
  // Todos opcionales: solo se rellenan con lo que se ve o declara el
  // usuario; la IA los propone como estimación, nunca como dato comprobado.
  TextColumn get manga => text().nullable()(); // p. ej. «manga corta»
  TextColumn get cuello => text().nullable()(); // p. ej. «cuello redondo»
  TextColumn get corte => text().nullable()(); // p. ej. «recto»
  TextColumn get ajuste => text().nullable()(); // p. ej. «holgado»
  TextColumn get longitud => text().nullable()(); // p. ej. «a la cadera»
  TextColumn get cierre => text().nullable()(); // p. ej. «botones»
  TextColumn get estampado => text().nullable()(); // p. ej. «cuadros»
  TextColumn get textura => text().nullable()(); // p. ej. «punto grueso»
  TextColumn get detalles => text().nullable()(); // notas libres
  TextColumn get usos => text().nullable()(); // CSV de ocasiones adecuadas

  /// Confianza global del reconocimiento IA (0-1) que rellenó la ficha.
  RealColumn get confianzaIA => real().nullable()();

  // ---- Preferencias del usuario (v3). -----------------------------------
  /// Marcada como favorita: el motor la bonifica en las recomendaciones.
  BoolColumn get favorita =>
      boolean().withDefault(const Constant(false))();

  /// «No encaja con mi estilo»: excluida del motor, sigue en el armario.
  BoolColumn get enDescarte =>
      boolean().withDefault(const Constant(false))();
}

/// Valoración de un outfit sugerido (v3).
///
/// Alimenta el aprendizaje local del motor: los conjuntos valorados con
/// disgusto se penalizan en futuras combinaciones; los que gustan, se
/// bonifican. Todo explicable y con decaimiento temporal.
@DataClassName('Valoracion')
class Valoraciones extends Table {
  IntColumn get id => integer().autoIncrement()();
  DateTimeColumn get fecha => dateTime()();
  TextColumn get idsPrendas => text()(); // CSV de ids del conjunto
  IntColumn get valoracion => intEnum<ValoracionOutfit>()();
}

/// Avatar corporal del usuario (v4, fotos propias en v5).
///
/// Guarda medidas numéricas orientativas (cm) y su consentimiento
/// explícito. Las FOTOGRAFÍAS DEL CUERPO que el usuario sube viven en la
/// tabla [AvatarFotos], solo en el dispositivo y solo tras consentirlo.
@DataClassName('Avatar')
class Avatares extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Altura en cm (dato que el usuario conoce con precisión).
  RealColumn get alturaCm => real()();

  RealColumn get pechoCm => real().nullable()();
  RealColumn get cinturaCm => real().nullable()();
  RealColumn get caderaCm => real().nullable()();
  RealColumn get hombrosCm => real().nullable()();
  RealColumn get mangaCm => real().nullable()();
  RealColumn get piernaCm => real().nullable()();

  /// Orígenes por campo: CSV de pares campo:valorDeOrigenMedida
  /// (0 usuario, 1 estimada, 2 inferida) para mostrar la confianza real.
  TextColumn get origenes => text().withDefault(const Constant(''))();

  /// Consentimiento explícito para tratar estos datos corporales.
  BoolColumn get consentimiento => boolean().withDefault(const Constant(false))();

  DateTimeColumn get creado => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get actualizado => dateTime().withDefault(currentDateAndTime)();
}

/// Fotografía corporal del usuario usada como avatar 2D real (v5).
///
/// Una fila por ángulo (frontal, lateral, espalda). La pose detectada se
/// guarda normalizada (0-1) para poder superponer prendas y guías sin
/// volver a ejecutar el modelo. Solo existe con consentimiento explícito
/// y se borra junto al avatar.
@DataClassName('AvatarFoto')
class AvatarFotos extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Ángulo: 'frontal', 'lateral' o 'espalda'.
  TextColumn get angulo => text().withLength(min: 1, max: 20)();

  /// Ruta del JPEG optimizado en la carpeta `avatar/` del dispositivo.
  TextColumn get fotoPath => text()();

  /// Pose normalizada (JSON) o null si no se pudo estimar.
  TextColumn get poseJson => text().nullable()();

  DateTimeColumn get creado => dateTime().withDefault(currentDateAndTime)();
}

/// Un outfit: conjunto de prendas usado o planificado para una fecha.
@DataClassName('Conjunto')
class Outfits extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Fecha de uso real o fecha planificada.
  DateTimeColumn get fecha => dateTime()();
  BoolColumn get aceptado => boolean().withDefault(const Constant(false))();
  BoolColumn get planificado => boolean().withDefault(const Constant(false))();

  IntColumn get ocasion =>
      intEnum<Ocasion>().withDefault(const Constant(0))(); // 0 = normal

  /// Condiciones meteorológicas del día en que se usó.
  RealColumn get tempReal => real().nullable()();
  RealColumn get sensacion => real().nullable()();
  TextColumn get condicion => text().withDefault(const Constant(''))();

  TextColumn get nota => text().withDefault(const Constant(''))();
}

/// Relación entre outfits y prendas, con el rol de cada prenda.
@DataClassName('ItemDeConjunto')
class OutfitItems extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get conjuntoId => integer().references(Outfits, #id)();
  IntColumn get prendaId => integer().references(Items, #id)();
  IntColumn get rol => intEnum<Rol>()();
}

/// Ajustes clave-valor de la aplicación (ubicación, IA, preferencias…).
class Ajustes extends Table {
  TextColumn get clave => text()();
  TextColumn get valor => text()();

  @override
  Set<Column> get primaryKey => {clave};
}

/// Última previsión meteorológica descargada, para usar sin conexión.
@DataClassName('RegistroMeteo')
class MeteoCache extends Table {
  TextColumn get clave => text()();
  TextColumn get datos => text()(); // JSON tal cual de Open-Meteo
  DateTimeColumn get actualizado => dateTime()();
  RealColumn get latitud => real()();
  RealColumn get longitud => real()();
  TextColumn get lugar => text()();

  @override
  Set<Column> get primaryKey => {clave};
}
