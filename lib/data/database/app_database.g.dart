// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ItemsTable extends Items with TableInfo<$ItemsTable, Prenda> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 150,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Categoria, int> categoria =
      GeneratedColumn<int>(
        'categoria',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Categoria>($ItemsTable.$convertercategoria);
  static const VerificationMeta _subcategoriaMeta = const VerificationMeta(
    'subcategoria',
  );
  @override
  late final GeneratedColumn<String> subcategoria = GeneratedColumn<String>(
    'subcategoria',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _colorPrincipalMeta = const VerificationMeta(
    'colorPrincipal',
  );
  @override
  late final GeneratedColumn<String> colorPrincipal = GeneratedColumn<String>(
    'color_principal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _coloresSecundariosMeta =
      const VerificationMeta('coloresSecundarios');
  @override
  late final GeneratedColumn<String> coloresSecundarios =
      GeneratedColumn<String>(
        'colores_secundarios',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  @override
  late final GeneratedColumnWithTypeConverter<Set<Estacion>, int> estaciones =
      GeneratedColumn<int>(
        'estaciones',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(15),
      ).withConverter<Set<Estacion>>($ItemsTable.$converterestaciones);
  static const VerificationMeta _tempMinMeta = const VerificationMeta(
    'tempMin',
  );
  @override
  late final GeneratedColumn<double> tempMin = GeneratedColumn<double>(
    'temp_min',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempMaxMeta = const VerificationMeta(
    'tempMax',
  );
  @override
  late final GeneratedColumn<double> tempMax = GeneratedColumn<double>(
    'temp_max',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Estilo, int> estilo =
      GeneratedColumn<int>(
        'estilo',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Estilo>($ItemsTable.$converterestilo);
  static const VerificationMeta _formalidadMeta = const VerificationMeta(
    'formalidad',
  );
  @override
  late final GeneratedColumn<int> formalidad = GeneratedColumn<int>(
    'formalidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _materialMeta = const VerificationMeta(
    'material',
  );
  @override
  late final GeneratedColumn<String> material = GeneratedColumn<String>(
    'material',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Disponibilidad, int>
  disponibilidad = GeneratedColumn<int>(
    'disponibilidad',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  ).withConverter<Disponibilidad>($ItemsTable.$converterdisponibilidad);
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbPathMeta = const VerificationMeta(
    'thumbPath',
  );
  @override
  late final GeneratedColumn<String> thumbPath = GeneratedColumn<String>(
    'thumb_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaAltaMeta = const VerificationMeta(
    'fechaAlta',
  );
  @override
  late final GeneratedColumn<DateTime> fechaAlta = GeneratedColumn<DateTime>(
    'fecha_alta',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _vecesUsadoMeta = const VerificationMeta(
    'vecesUsado',
  );
  @override
  late final GeneratedColumn<int> vecesUsado = GeneratedColumn<int>(
    'veces_usado',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _ultimoUsoMeta = const VerificationMeta(
    'ultimoUso',
  );
  @override
  late final GeneratedColumn<DateTime> ultimoUso = GeneratedColumn<DateTime>(
    'ultimo_uso',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mangaMeta = const VerificationMeta('manga');
  @override
  late final GeneratedColumn<String> manga = GeneratedColumn<String>(
    'manga',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cuelloMeta = const VerificationMeta('cuello');
  @override
  late final GeneratedColumn<String> cuello = GeneratedColumn<String>(
    'cuello',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corteMeta = const VerificationMeta('corte');
  @override
  late final GeneratedColumn<String> corte = GeneratedColumn<String>(
    'corte',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ajusteMeta = const VerificationMeta('ajuste');
  @override
  late final GeneratedColumn<String> ajuste = GeneratedColumn<String>(
    'ajuste',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<String> longitud = GeneratedColumn<String>(
    'longitud',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cierreMeta = const VerificationMeta('cierre');
  @override
  late final GeneratedColumn<String> cierre = GeneratedColumn<String>(
    'cierre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estampadoMeta = const VerificationMeta(
    'estampado',
  );
  @override
  late final GeneratedColumn<String> estampado = GeneratedColumn<String>(
    'estampado',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _texturaMeta = const VerificationMeta(
    'textura',
  );
  @override
  late final GeneratedColumn<String> textura = GeneratedColumn<String>(
    'textura',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _detallesMeta = const VerificationMeta(
    'detalles',
  );
  @override
  late final GeneratedColumn<String> detalles = GeneratedColumn<String>(
    'detalles',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usosMeta = const VerificationMeta('usos');
  @override
  late final GeneratedColumn<String> usos = GeneratedColumn<String>(
    'usos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confianzaIAMeta = const VerificationMeta(
    'confianzaIA',
  );
  @override
  late final GeneratedColumn<double> confianzaIA = GeneratedColumn<double>(
    'confianza_i_a',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _favoritaMeta = const VerificationMeta(
    'favorita',
  );
  @override
  late final GeneratedColumn<bool> favorita = GeneratedColumn<bool>(
    'favorita',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("favorita" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _enDescarteMeta = const VerificationMeta(
    'enDescarte',
  );
  @override
  late final GeneratedColumn<bool> enDescarte = GeneratedColumn<bool>(
    'en_descarte',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("en_descarte" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _propietarioIdMeta = const VerificationMeta(
    'propietarioId',
  );
  @override
  late final GeneratedColumn<int> propietarioId = GeneratedColumn<int>(
    'propietario_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nivelCapaMeta = const VerificationMeta(
    'nivelCapa',
  );
  @override
  late final GeneratedColumn<int> nivelCapa = GeneratedColumn<int>(
    'nivel_capa',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rolEstructuralMeta = const VerificationMeta(
    'rolEstructural',
  );
  @override
  late final GeneratedColumn<String> rolEstructural = GeneratedColumn<String>(
    'rol_estructural',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estructuraMeta = const VerificationMeta(
    'estructura',
  );
  @override
  late final GeneratedColumn<String> estructura = GeneratedColumn<String>(
    'estructura',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aislamientoMeta = const VerificationMeta(
    'aislamiento',
  );
  @override
  late final GeneratedColumn<int> aislamiento = GeneratedColumn<int>(
    'aislamiento',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _solapaMeta = const VerificationMeta('solapa');
  @override
  late final GeneratedColumn<String> solapa = GeneratedColumn<String>(
    'solapa',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modoUsoMeta = const VerificationMeta(
    'modoUso',
  );
  @override
  late final GeneratedColumn<String> modoUso = GeneratedColumn<String>(
    'modo_uso',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _compatibilidadCapasMeta =
      const VerificationMeta('compatibilidadCapas');
  @override
  late final GeneratedColumn<String> compatibilidadCapas =
      GeneratedColumn<String>(
        'compatibilidad_capas',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _origenAtributosMeta = const VerificationMeta(
    'origenAtributos',
  );
  @override
  late final GeneratedColumn<String> origenAtributos = GeneratedColumn<String>(
    'origen_atributos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _confianzaAtributosMeta =
      const VerificationMeta('confianzaAtributos');
  @override
  late final GeneratedColumn<String> confianzaAtributos =
      GeneratedColumn<String>(
        'confianza_atributos',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    nombre,
    categoria,
    subcategoria,
    colorPrincipal,
    coloresSecundarios,
    estaciones,
    tempMin,
    tempMax,
    estilo,
    formalidad,
    material,
    disponibilidad,
    fotoPath,
    thumbPath,
    fechaAlta,
    vecesUsado,
    ultimoUso,
    manga,
    cuello,
    corte,
    ajuste,
    longitud,
    cierre,
    estampado,
    textura,
    detalles,
    usos,
    confianzaIA,
    favorita,
    enDescarte,
    propietarioId,
    nivelCapa,
    rolEstructural,
    estructura,
    aislamiento,
    solapa,
    modoUso,
    compatibilidadCapas,
    origenAtributos,
    confianzaAtributos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'items';
  @override
  VerificationContext validateIntegrity(
    Insertable<Prenda> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    } else if (isInserting) {
      context.missing(_nombreMeta);
    }
    if (data.containsKey('subcategoria')) {
      context.handle(
        _subcategoriaMeta,
        subcategoria.isAcceptableOrUnknown(
          data['subcategoria']!,
          _subcategoriaMeta,
        ),
      );
    }
    if (data.containsKey('color_principal')) {
      context.handle(
        _colorPrincipalMeta,
        colorPrincipal.isAcceptableOrUnknown(
          data['color_principal']!,
          _colorPrincipalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_colorPrincipalMeta);
    }
    if (data.containsKey('colores_secundarios')) {
      context.handle(
        _coloresSecundariosMeta,
        coloresSecundarios.isAcceptableOrUnknown(
          data['colores_secundarios']!,
          _coloresSecundariosMeta,
        ),
      );
    }
    if (data.containsKey('temp_min')) {
      context.handle(
        _tempMinMeta,
        tempMin.isAcceptableOrUnknown(data['temp_min']!, _tempMinMeta),
      );
    }
    if (data.containsKey('temp_max')) {
      context.handle(
        _tempMaxMeta,
        tempMax.isAcceptableOrUnknown(data['temp_max']!, _tempMaxMeta),
      );
    }
    if (data.containsKey('formalidad')) {
      context.handle(
        _formalidadMeta,
        formalidad.isAcceptableOrUnknown(data['formalidad']!, _formalidadMeta),
      );
    }
    if (data.containsKey('material')) {
      context.handle(
        _materialMeta,
        material.isAcceptableOrUnknown(data['material']!, _materialMeta),
      );
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    }
    if (data.containsKey('thumb_path')) {
      context.handle(
        _thumbPathMeta,
        thumbPath.isAcceptableOrUnknown(data['thumb_path']!, _thumbPathMeta),
      );
    }
    if (data.containsKey('fecha_alta')) {
      context.handle(
        _fechaAltaMeta,
        fechaAlta.isAcceptableOrUnknown(data['fecha_alta']!, _fechaAltaMeta),
      );
    }
    if (data.containsKey('veces_usado')) {
      context.handle(
        _vecesUsadoMeta,
        vecesUsado.isAcceptableOrUnknown(data['veces_usado']!, _vecesUsadoMeta),
      );
    }
    if (data.containsKey('ultimo_uso')) {
      context.handle(
        _ultimoUsoMeta,
        ultimoUso.isAcceptableOrUnknown(data['ultimo_uso']!, _ultimoUsoMeta),
      );
    }
    if (data.containsKey('manga')) {
      context.handle(
        _mangaMeta,
        manga.isAcceptableOrUnknown(data['manga']!, _mangaMeta),
      );
    }
    if (data.containsKey('cuello')) {
      context.handle(
        _cuelloMeta,
        cuello.isAcceptableOrUnknown(data['cuello']!, _cuelloMeta),
      );
    }
    if (data.containsKey('corte')) {
      context.handle(
        _corteMeta,
        corte.isAcceptableOrUnknown(data['corte']!, _corteMeta),
      );
    }
    if (data.containsKey('ajuste')) {
      context.handle(
        _ajusteMeta,
        ajuste.isAcceptableOrUnknown(data['ajuste']!, _ajusteMeta),
      );
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    }
    if (data.containsKey('cierre')) {
      context.handle(
        _cierreMeta,
        cierre.isAcceptableOrUnknown(data['cierre']!, _cierreMeta),
      );
    }
    if (data.containsKey('estampado')) {
      context.handle(
        _estampadoMeta,
        estampado.isAcceptableOrUnknown(data['estampado']!, _estampadoMeta),
      );
    }
    if (data.containsKey('textura')) {
      context.handle(
        _texturaMeta,
        textura.isAcceptableOrUnknown(data['textura']!, _texturaMeta),
      );
    }
    if (data.containsKey('detalles')) {
      context.handle(
        _detallesMeta,
        detalles.isAcceptableOrUnknown(data['detalles']!, _detallesMeta),
      );
    }
    if (data.containsKey('usos')) {
      context.handle(
        _usosMeta,
        usos.isAcceptableOrUnknown(data['usos']!, _usosMeta),
      );
    }
    if (data.containsKey('confianza_i_a')) {
      context.handle(
        _confianzaIAMeta,
        confianzaIA.isAcceptableOrUnknown(
          data['confianza_i_a']!,
          _confianzaIAMeta,
        ),
      );
    }
    if (data.containsKey('favorita')) {
      context.handle(
        _favoritaMeta,
        favorita.isAcceptableOrUnknown(data['favorita']!, _favoritaMeta),
      );
    }
    if (data.containsKey('en_descarte')) {
      context.handle(
        _enDescarteMeta,
        enDescarte.isAcceptableOrUnknown(data['en_descarte']!, _enDescarteMeta),
      );
    }
    if (data.containsKey('propietario_id')) {
      context.handle(
        _propietarioIdMeta,
        propietarioId.isAcceptableOrUnknown(
          data['propietario_id']!,
          _propietarioIdMeta,
        ),
      );
    }
    if (data.containsKey('nivel_capa')) {
      context.handle(
        _nivelCapaMeta,
        nivelCapa.isAcceptableOrUnknown(data['nivel_capa']!, _nivelCapaMeta),
      );
    }
    if (data.containsKey('rol_estructural')) {
      context.handle(
        _rolEstructuralMeta,
        rolEstructural.isAcceptableOrUnknown(
          data['rol_estructural']!,
          _rolEstructuralMeta,
        ),
      );
    }
    if (data.containsKey('estructura')) {
      context.handle(
        _estructuraMeta,
        estructura.isAcceptableOrUnknown(data['estructura']!, _estructuraMeta),
      );
    }
    if (data.containsKey('aislamiento')) {
      context.handle(
        _aislamientoMeta,
        aislamiento.isAcceptableOrUnknown(
          data['aislamiento']!,
          _aislamientoMeta,
        ),
      );
    }
    if (data.containsKey('solapa')) {
      context.handle(
        _solapaMeta,
        solapa.isAcceptableOrUnknown(data['solapa']!, _solapaMeta),
      );
    }
    if (data.containsKey('modo_uso')) {
      context.handle(
        _modoUsoMeta,
        modoUso.isAcceptableOrUnknown(data['modo_uso']!, _modoUsoMeta),
      );
    }
    if (data.containsKey('compatibilidad_capas')) {
      context.handle(
        _compatibilidadCapasMeta,
        compatibilidadCapas.isAcceptableOrUnknown(
          data['compatibilidad_capas']!,
          _compatibilidadCapasMeta,
        ),
      );
    }
    if (data.containsKey('origen_atributos')) {
      context.handle(
        _origenAtributosMeta,
        origenAtributos.isAcceptableOrUnknown(
          data['origen_atributos']!,
          _origenAtributosMeta,
        ),
      );
    }
    if (data.containsKey('confianza_atributos')) {
      context.handle(
        _confianzaAtributosMeta,
        confianzaAtributos.isAcceptableOrUnknown(
          data['confianza_atributos']!,
          _confianzaAtributosMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Prenda map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Prenda(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      )!,
      categoria: $ItemsTable.$convertercategoria.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}categoria'],
        )!,
      ),
      subcategoria: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategoria'],
      )!,
      colorPrincipal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_principal'],
      )!,
      coloresSecundarios: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colores_secundarios'],
      )!,
      estaciones: $ItemsTable.$converterestaciones.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}estaciones'],
        )!,
      ),
      tempMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_min'],
      ),
      tempMax: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_max'],
      ),
      estilo: $ItemsTable.$converterestilo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}estilo'],
        )!,
      ),
      formalidad: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}formalidad'],
      )!,
      material: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}material'],
      ),
      disponibilidad: $ItemsTable.$converterdisponibilidad.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}disponibilidad'],
        )!,
      ),
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      ),
      thumbPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_path'],
      ),
      fechaAlta: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_alta'],
      )!,
      vecesUsado: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}veces_usado'],
      )!,
      ultimoUso: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultimo_uso'],
      ),
      manga: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}manga'],
      ),
      cuello: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cuello'],
      ),
      corte: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}corte'],
      ),
      ajuste: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ajuste'],
      ),
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}longitud'],
      ),
      cierre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cierre'],
      ),
      estampado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estampado'],
      ),
      textura: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}textura'],
      ),
      detalles: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}detalles'],
      ),
      usos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}usos'],
      ),
      confianzaIA: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confianza_i_a'],
      ),
      favorita: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}favorita'],
      )!,
      enDescarte: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}en_descarte'],
      )!,
      propietarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}propietario_id'],
      ),
      nivelCapa: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nivel_capa'],
      ),
      rolEstructural: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rol_estructural'],
      ),
      estructura: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estructura'],
      ),
      aislamiento: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}aislamiento'],
      ),
      solapa: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}solapa'],
      ),
      modoUso: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}modo_uso'],
      ),
      compatibilidadCapas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}compatibilidad_capas'],
      ),
      origenAtributos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origen_atributos'],
      ),
      confianzaAtributos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}confianza_atributos'],
      ),
    );
  }

  @override
  $ItemsTable createAlias(String alias) {
    return $ItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Categoria, int, int> $convertercategoria =
      const EnumIndexConverter<Categoria>(Categoria.values);
  static TypeConverter<Set<Estacion>, int> $converterestaciones =
      const EstacionesConvertidor();
  static JsonTypeConverter2<Estilo, int, int> $converterestilo =
      const EnumIndexConverter<Estilo>(Estilo.values);
  static JsonTypeConverter2<Disponibilidad, int, int> $converterdisponibilidad =
      const EnumIndexConverter<Disponibilidad>(Disponibilidad.values);
}

class Prenda extends DataClass implements Insertable<Prenda> {
  final int id;
  final String nombre;
  final Categoria categoria;
  final String subcategoria;

  /// Color principal en formato '#RRGGBB'.
  final String colorPrincipal;

  /// Colores secundarios separados por comas ('#RRGGBB,#RRGGBB').
  final String coloresSecundarios;

  /// Máscara de bits de [Estacion]; por defecto, todas las estaciones.
  final Set<Estacion> estaciones;

  /// Rango de temperatura cómodo de uso (°C). Nulo = sin límite definido.
  final double? tempMin;
  final double? tempMax;
  final Estilo estilo;

  /// Formalidad de 1 (muy informal) a 5 (muy formal).
  final int formalidad;
  final String? material;
  final Disponibilidad disponibilidad;

  /// Ruta de la fotografía optimizada y de la miniatura.
  final String? fotoPath;
  final String? thumbPath;
  final DateTime fechaAlta;
  final int vecesUsado;
  final DateTime? ultimoUso;
  final String? manga;
  final String? cuello;
  final String? corte;
  final String? ajuste;
  final String? longitud;
  final String? cierre;
  final String? estampado;
  final String? textura;
  final String? detalles;
  final String? usos;

  /// Confianza global del reconocimiento IA (0-1) que rellenó la ficha.
  final double? confianzaIA;

  /// Marcada como favorita: el motor la bonifica en las recomendaciones.
  final bool favorita;

  /// «No encaja con mi estilo»: excluida del motor, sigue en el armario.
  final bool enDescarte;

  /// Propietario de la fila (null = propietario local heredado, id 1).
  final int? propietarioId;

  /// Nivel de capa: 1 base, 2 intermedia, 3 exterior ligera, 4 abrigo.
  final int? nivelCapa;

  /// Función estructural («camisa», «jersey», «blazer», «abrigo»…).
  final String? rolEstructural;

  /// Estructura: «estructurada», «semiestructurada» o «fluida».
  final String? estructura;

  /// Aislamiento térmico orientativo (0 = muy ligero, 4 = mucho abrigo).
  final int? aislamiento;

  /// Solapa: «si», «no» o tipo («notch», «pico»…).
  final String? solapa;

  /// Modo de uso exterior: «abierta», «cerrada» o «ambas».
  final String? modoUso;

  /// Notas de compatibilidad entre capas (texto breve).
  final String? compatibilidadCapas;

  /// Origen por atributo (JSON: campo → detectado/estimado/regla/usuario).
  final String? origenAtributos;

  /// Confianza por atributo (JSON: campo → 0..1).
  final String? confianzaAtributos;
  const Prenda({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.subcategoria,
    required this.colorPrincipal,
    required this.coloresSecundarios,
    required this.estaciones,
    this.tempMin,
    this.tempMax,
    required this.estilo,
    required this.formalidad,
    this.material,
    required this.disponibilidad,
    this.fotoPath,
    this.thumbPath,
    required this.fechaAlta,
    required this.vecesUsado,
    this.ultimoUso,
    this.manga,
    this.cuello,
    this.corte,
    this.ajuste,
    this.longitud,
    this.cierre,
    this.estampado,
    this.textura,
    this.detalles,
    this.usos,
    this.confianzaIA,
    required this.favorita,
    required this.enDescarte,
    this.propietarioId,
    this.nivelCapa,
    this.rolEstructural,
    this.estructura,
    this.aislamiento,
    this.solapa,
    this.modoUso,
    this.compatibilidadCapas,
    this.origenAtributos,
    this.confianzaAtributos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['nombre'] = Variable<String>(nombre);
    {
      map['categoria'] = Variable<int>(
        $ItemsTable.$convertercategoria.toSql(categoria),
      );
    }
    map['subcategoria'] = Variable<String>(subcategoria);
    map['color_principal'] = Variable<String>(colorPrincipal);
    map['colores_secundarios'] = Variable<String>(coloresSecundarios);
    {
      map['estaciones'] = Variable<int>(
        $ItemsTable.$converterestaciones.toSql(estaciones),
      );
    }
    if (!nullToAbsent || tempMin != null) {
      map['temp_min'] = Variable<double>(tempMin);
    }
    if (!nullToAbsent || tempMax != null) {
      map['temp_max'] = Variable<double>(tempMax);
    }
    {
      map['estilo'] = Variable<int>($ItemsTable.$converterestilo.toSql(estilo));
    }
    map['formalidad'] = Variable<int>(formalidad);
    if (!nullToAbsent || material != null) {
      map['material'] = Variable<String>(material);
    }
    {
      map['disponibilidad'] = Variable<int>(
        $ItemsTable.$converterdisponibilidad.toSql(disponibilidad),
      );
    }
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    if (!nullToAbsent || thumbPath != null) {
      map['thumb_path'] = Variable<String>(thumbPath);
    }
    map['fecha_alta'] = Variable<DateTime>(fechaAlta);
    map['veces_usado'] = Variable<int>(vecesUsado);
    if (!nullToAbsent || ultimoUso != null) {
      map['ultimo_uso'] = Variable<DateTime>(ultimoUso);
    }
    if (!nullToAbsent || manga != null) {
      map['manga'] = Variable<String>(manga);
    }
    if (!nullToAbsent || cuello != null) {
      map['cuello'] = Variable<String>(cuello);
    }
    if (!nullToAbsent || corte != null) {
      map['corte'] = Variable<String>(corte);
    }
    if (!nullToAbsent || ajuste != null) {
      map['ajuste'] = Variable<String>(ajuste);
    }
    if (!nullToAbsent || longitud != null) {
      map['longitud'] = Variable<String>(longitud);
    }
    if (!nullToAbsent || cierre != null) {
      map['cierre'] = Variable<String>(cierre);
    }
    if (!nullToAbsent || estampado != null) {
      map['estampado'] = Variable<String>(estampado);
    }
    if (!nullToAbsent || textura != null) {
      map['textura'] = Variable<String>(textura);
    }
    if (!nullToAbsent || detalles != null) {
      map['detalles'] = Variable<String>(detalles);
    }
    if (!nullToAbsent || usos != null) {
      map['usos'] = Variable<String>(usos);
    }
    if (!nullToAbsent || confianzaIA != null) {
      map['confianza_i_a'] = Variable<double>(confianzaIA);
    }
    map['favorita'] = Variable<bool>(favorita);
    map['en_descarte'] = Variable<bool>(enDescarte);
    if (!nullToAbsent || propietarioId != null) {
      map['propietario_id'] = Variable<int>(propietarioId);
    }
    if (!nullToAbsent || nivelCapa != null) {
      map['nivel_capa'] = Variable<int>(nivelCapa);
    }
    if (!nullToAbsent || rolEstructural != null) {
      map['rol_estructural'] = Variable<String>(rolEstructural);
    }
    if (!nullToAbsent || estructura != null) {
      map['estructura'] = Variable<String>(estructura);
    }
    if (!nullToAbsent || aislamiento != null) {
      map['aislamiento'] = Variable<int>(aislamiento);
    }
    if (!nullToAbsent || solapa != null) {
      map['solapa'] = Variable<String>(solapa);
    }
    if (!nullToAbsent || modoUso != null) {
      map['modo_uso'] = Variable<String>(modoUso);
    }
    if (!nullToAbsent || compatibilidadCapas != null) {
      map['compatibilidad_capas'] = Variable<String>(compatibilidadCapas);
    }
    if (!nullToAbsent || origenAtributos != null) {
      map['origen_atributos'] = Variable<String>(origenAtributos);
    }
    if (!nullToAbsent || confianzaAtributos != null) {
      map['confianza_atributos'] = Variable<String>(confianzaAtributos);
    }
    return map;
  }

  ItemsCompanion toCompanion(bool nullToAbsent) {
    return ItemsCompanion(
      id: Value(id),
      nombre: Value(nombre),
      categoria: Value(categoria),
      subcategoria: Value(subcategoria),
      colorPrincipal: Value(colorPrincipal),
      coloresSecundarios: Value(coloresSecundarios),
      estaciones: Value(estaciones),
      tempMin: tempMin == null && nullToAbsent
          ? const Value.absent()
          : Value(tempMin),
      tempMax: tempMax == null && nullToAbsent
          ? const Value.absent()
          : Value(tempMax),
      estilo: Value(estilo),
      formalidad: Value(formalidad),
      material: material == null && nullToAbsent
          ? const Value.absent()
          : Value(material),
      disponibilidad: Value(disponibilidad),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
      thumbPath: thumbPath == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbPath),
      fechaAlta: Value(fechaAlta),
      vecesUsado: Value(vecesUsado),
      ultimoUso: ultimoUso == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoUso),
      manga: manga == null && nullToAbsent
          ? const Value.absent()
          : Value(manga),
      cuello: cuello == null && nullToAbsent
          ? const Value.absent()
          : Value(cuello),
      corte: corte == null && nullToAbsent
          ? const Value.absent()
          : Value(corte),
      ajuste: ajuste == null && nullToAbsent
          ? const Value.absent()
          : Value(ajuste),
      longitud: longitud == null && nullToAbsent
          ? const Value.absent()
          : Value(longitud),
      cierre: cierre == null && nullToAbsent
          ? const Value.absent()
          : Value(cierre),
      estampado: estampado == null && nullToAbsent
          ? const Value.absent()
          : Value(estampado),
      textura: textura == null && nullToAbsent
          ? const Value.absent()
          : Value(textura),
      detalles: detalles == null && nullToAbsent
          ? const Value.absent()
          : Value(detalles),
      usos: usos == null && nullToAbsent ? const Value.absent() : Value(usos),
      confianzaIA: confianzaIA == null && nullToAbsent
          ? const Value.absent()
          : Value(confianzaIA),
      favorita: Value(favorita),
      enDescarte: Value(enDescarte),
      propietarioId: propietarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(propietarioId),
      nivelCapa: nivelCapa == null && nullToAbsent
          ? const Value.absent()
          : Value(nivelCapa),
      rolEstructural: rolEstructural == null && nullToAbsent
          ? const Value.absent()
          : Value(rolEstructural),
      estructura: estructura == null && nullToAbsent
          ? const Value.absent()
          : Value(estructura),
      aislamiento: aislamiento == null && nullToAbsent
          ? const Value.absent()
          : Value(aislamiento),
      solapa: solapa == null && nullToAbsent
          ? const Value.absent()
          : Value(solapa),
      modoUso: modoUso == null && nullToAbsent
          ? const Value.absent()
          : Value(modoUso),
      compatibilidadCapas: compatibilidadCapas == null && nullToAbsent
          ? const Value.absent()
          : Value(compatibilidadCapas),
      origenAtributos: origenAtributos == null && nullToAbsent
          ? const Value.absent()
          : Value(origenAtributos),
      confianzaAtributos: confianzaAtributos == null && nullToAbsent
          ? const Value.absent()
          : Value(confianzaAtributos),
    );
  }

  factory Prenda.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Prenda(
      id: serializer.fromJson<int>(json['id']),
      nombre: serializer.fromJson<String>(json['nombre']),
      categoria: $ItemsTable.$convertercategoria.fromJson(
        serializer.fromJson<int>(json['categoria']),
      ),
      subcategoria: serializer.fromJson<String>(json['subcategoria']),
      colorPrincipal: serializer.fromJson<String>(json['colorPrincipal']),
      coloresSecundarios: serializer.fromJson<String>(
        json['coloresSecundarios'],
      ),
      estaciones: serializer.fromJson<Set<Estacion>>(json['estaciones']),
      tempMin: serializer.fromJson<double?>(json['tempMin']),
      tempMax: serializer.fromJson<double?>(json['tempMax']),
      estilo: $ItemsTable.$converterestilo.fromJson(
        serializer.fromJson<int>(json['estilo']),
      ),
      formalidad: serializer.fromJson<int>(json['formalidad']),
      material: serializer.fromJson<String?>(json['material']),
      disponibilidad: $ItemsTable.$converterdisponibilidad.fromJson(
        serializer.fromJson<int>(json['disponibilidad']),
      ),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
      thumbPath: serializer.fromJson<String?>(json['thumbPath']),
      fechaAlta: serializer.fromJson<DateTime>(json['fechaAlta']),
      vecesUsado: serializer.fromJson<int>(json['vecesUsado']),
      ultimoUso: serializer.fromJson<DateTime?>(json['ultimoUso']),
      manga: serializer.fromJson<String?>(json['manga']),
      cuello: serializer.fromJson<String?>(json['cuello']),
      corte: serializer.fromJson<String?>(json['corte']),
      ajuste: serializer.fromJson<String?>(json['ajuste']),
      longitud: serializer.fromJson<String?>(json['longitud']),
      cierre: serializer.fromJson<String?>(json['cierre']),
      estampado: serializer.fromJson<String?>(json['estampado']),
      textura: serializer.fromJson<String?>(json['textura']),
      detalles: serializer.fromJson<String?>(json['detalles']),
      usos: serializer.fromJson<String?>(json['usos']),
      confianzaIA: serializer.fromJson<double?>(json['confianzaIA']),
      favorita: serializer.fromJson<bool>(json['favorita']),
      enDescarte: serializer.fromJson<bool>(json['enDescarte']),
      propietarioId: serializer.fromJson<int?>(json['propietarioId']),
      nivelCapa: serializer.fromJson<int?>(json['nivelCapa']),
      rolEstructural: serializer.fromJson<String?>(json['rolEstructural']),
      estructura: serializer.fromJson<String?>(json['estructura']),
      aislamiento: serializer.fromJson<int?>(json['aislamiento']),
      solapa: serializer.fromJson<String?>(json['solapa']),
      modoUso: serializer.fromJson<String?>(json['modoUso']),
      compatibilidadCapas: serializer.fromJson<String?>(
        json['compatibilidadCapas'],
      ),
      origenAtributos: serializer.fromJson<String?>(json['origenAtributos']),
      confianzaAtributos: serializer.fromJson<String?>(
        json['confianzaAtributos'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'nombre': serializer.toJson<String>(nombre),
      'categoria': serializer.toJson<int>(
        $ItemsTable.$convertercategoria.toJson(categoria),
      ),
      'subcategoria': serializer.toJson<String>(subcategoria),
      'colorPrincipal': serializer.toJson<String>(colorPrincipal),
      'coloresSecundarios': serializer.toJson<String>(coloresSecundarios),
      'estaciones': serializer.toJson<Set<Estacion>>(estaciones),
      'tempMin': serializer.toJson<double?>(tempMin),
      'tempMax': serializer.toJson<double?>(tempMax),
      'estilo': serializer.toJson<int>(
        $ItemsTable.$converterestilo.toJson(estilo),
      ),
      'formalidad': serializer.toJson<int>(formalidad),
      'material': serializer.toJson<String?>(material),
      'disponibilidad': serializer.toJson<int>(
        $ItemsTable.$converterdisponibilidad.toJson(disponibilidad),
      ),
      'fotoPath': serializer.toJson<String?>(fotoPath),
      'thumbPath': serializer.toJson<String?>(thumbPath),
      'fechaAlta': serializer.toJson<DateTime>(fechaAlta),
      'vecesUsado': serializer.toJson<int>(vecesUsado),
      'ultimoUso': serializer.toJson<DateTime?>(ultimoUso),
      'manga': serializer.toJson<String?>(manga),
      'cuello': serializer.toJson<String?>(cuello),
      'corte': serializer.toJson<String?>(corte),
      'ajuste': serializer.toJson<String?>(ajuste),
      'longitud': serializer.toJson<String?>(longitud),
      'cierre': serializer.toJson<String?>(cierre),
      'estampado': serializer.toJson<String?>(estampado),
      'textura': serializer.toJson<String?>(textura),
      'detalles': serializer.toJson<String?>(detalles),
      'usos': serializer.toJson<String?>(usos),
      'confianzaIA': serializer.toJson<double?>(confianzaIA),
      'favorita': serializer.toJson<bool>(favorita),
      'enDescarte': serializer.toJson<bool>(enDescarte),
      'propietarioId': serializer.toJson<int?>(propietarioId),
      'nivelCapa': serializer.toJson<int?>(nivelCapa),
      'rolEstructural': serializer.toJson<String?>(rolEstructural),
      'estructura': serializer.toJson<String?>(estructura),
      'aislamiento': serializer.toJson<int?>(aislamiento),
      'solapa': serializer.toJson<String?>(solapa),
      'modoUso': serializer.toJson<String?>(modoUso),
      'compatibilidadCapas': serializer.toJson<String?>(compatibilidadCapas),
      'origenAtributos': serializer.toJson<String?>(origenAtributos),
      'confianzaAtributos': serializer.toJson<String?>(confianzaAtributos),
    };
  }

  Prenda copyWith({
    int? id,
    String? nombre,
    Categoria? categoria,
    String? subcategoria,
    String? colorPrincipal,
    String? coloresSecundarios,
    Set<Estacion>? estaciones,
    Value<double?> tempMin = const Value.absent(),
    Value<double?> tempMax = const Value.absent(),
    Estilo? estilo,
    int? formalidad,
    Value<String?> material = const Value.absent(),
    Disponibilidad? disponibilidad,
    Value<String?> fotoPath = const Value.absent(),
    Value<String?> thumbPath = const Value.absent(),
    DateTime? fechaAlta,
    int? vecesUsado,
    Value<DateTime?> ultimoUso = const Value.absent(),
    Value<String?> manga = const Value.absent(),
    Value<String?> cuello = const Value.absent(),
    Value<String?> corte = const Value.absent(),
    Value<String?> ajuste = const Value.absent(),
    Value<String?> longitud = const Value.absent(),
    Value<String?> cierre = const Value.absent(),
    Value<String?> estampado = const Value.absent(),
    Value<String?> textura = const Value.absent(),
    Value<String?> detalles = const Value.absent(),
    Value<String?> usos = const Value.absent(),
    Value<double?> confianzaIA = const Value.absent(),
    bool? favorita,
    bool? enDescarte,
    Value<int?> propietarioId = const Value.absent(),
    Value<int?> nivelCapa = const Value.absent(),
    Value<String?> rolEstructural = const Value.absent(),
    Value<String?> estructura = const Value.absent(),
    Value<int?> aislamiento = const Value.absent(),
    Value<String?> solapa = const Value.absent(),
    Value<String?> modoUso = const Value.absent(),
    Value<String?> compatibilidadCapas = const Value.absent(),
    Value<String?> origenAtributos = const Value.absent(),
    Value<String?> confianzaAtributos = const Value.absent(),
  }) => Prenda(
    id: id ?? this.id,
    nombre: nombre ?? this.nombre,
    categoria: categoria ?? this.categoria,
    subcategoria: subcategoria ?? this.subcategoria,
    colorPrincipal: colorPrincipal ?? this.colorPrincipal,
    coloresSecundarios: coloresSecundarios ?? this.coloresSecundarios,
    estaciones: estaciones ?? this.estaciones,
    tempMin: tempMin.present ? tempMin.value : this.tempMin,
    tempMax: tempMax.present ? tempMax.value : this.tempMax,
    estilo: estilo ?? this.estilo,
    formalidad: formalidad ?? this.formalidad,
    material: material.present ? material.value : this.material,
    disponibilidad: disponibilidad ?? this.disponibilidad,
    fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
    thumbPath: thumbPath.present ? thumbPath.value : this.thumbPath,
    fechaAlta: fechaAlta ?? this.fechaAlta,
    vecesUsado: vecesUsado ?? this.vecesUsado,
    ultimoUso: ultimoUso.present ? ultimoUso.value : this.ultimoUso,
    manga: manga.present ? manga.value : this.manga,
    cuello: cuello.present ? cuello.value : this.cuello,
    corte: corte.present ? corte.value : this.corte,
    ajuste: ajuste.present ? ajuste.value : this.ajuste,
    longitud: longitud.present ? longitud.value : this.longitud,
    cierre: cierre.present ? cierre.value : this.cierre,
    estampado: estampado.present ? estampado.value : this.estampado,
    textura: textura.present ? textura.value : this.textura,
    detalles: detalles.present ? detalles.value : this.detalles,
    usos: usos.present ? usos.value : this.usos,
    confianzaIA: confianzaIA.present ? confianzaIA.value : this.confianzaIA,
    favorita: favorita ?? this.favorita,
    enDescarte: enDescarte ?? this.enDescarte,
    propietarioId: propietarioId.present
        ? propietarioId.value
        : this.propietarioId,
    nivelCapa: nivelCapa.present ? nivelCapa.value : this.nivelCapa,
    rolEstructural: rolEstructural.present
        ? rolEstructural.value
        : this.rolEstructural,
    estructura: estructura.present ? estructura.value : this.estructura,
    aislamiento: aislamiento.present ? aislamiento.value : this.aislamiento,
    solapa: solapa.present ? solapa.value : this.solapa,
    modoUso: modoUso.present ? modoUso.value : this.modoUso,
    compatibilidadCapas: compatibilidadCapas.present
        ? compatibilidadCapas.value
        : this.compatibilidadCapas,
    origenAtributos: origenAtributos.present
        ? origenAtributos.value
        : this.origenAtributos,
    confianzaAtributos: confianzaAtributos.present
        ? confianzaAtributos.value
        : this.confianzaAtributos,
  );
  Prenda copyWithCompanion(ItemsCompanion data) {
    return Prenda(
      id: data.id.present ? data.id.value : this.id,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      categoria: data.categoria.present ? data.categoria.value : this.categoria,
      subcategoria: data.subcategoria.present
          ? data.subcategoria.value
          : this.subcategoria,
      colorPrincipal: data.colorPrincipal.present
          ? data.colorPrincipal.value
          : this.colorPrincipal,
      coloresSecundarios: data.coloresSecundarios.present
          ? data.coloresSecundarios.value
          : this.coloresSecundarios,
      estaciones: data.estaciones.present
          ? data.estaciones.value
          : this.estaciones,
      tempMin: data.tempMin.present ? data.tempMin.value : this.tempMin,
      tempMax: data.tempMax.present ? data.tempMax.value : this.tempMax,
      estilo: data.estilo.present ? data.estilo.value : this.estilo,
      formalidad: data.formalidad.present
          ? data.formalidad.value
          : this.formalidad,
      material: data.material.present ? data.material.value : this.material,
      disponibilidad: data.disponibilidad.present
          ? data.disponibilidad.value
          : this.disponibilidad,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      thumbPath: data.thumbPath.present ? data.thumbPath.value : this.thumbPath,
      fechaAlta: data.fechaAlta.present ? data.fechaAlta.value : this.fechaAlta,
      vecesUsado: data.vecesUsado.present
          ? data.vecesUsado.value
          : this.vecesUsado,
      ultimoUso: data.ultimoUso.present ? data.ultimoUso.value : this.ultimoUso,
      manga: data.manga.present ? data.manga.value : this.manga,
      cuello: data.cuello.present ? data.cuello.value : this.cuello,
      corte: data.corte.present ? data.corte.value : this.corte,
      ajuste: data.ajuste.present ? data.ajuste.value : this.ajuste,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      cierre: data.cierre.present ? data.cierre.value : this.cierre,
      estampado: data.estampado.present ? data.estampado.value : this.estampado,
      textura: data.textura.present ? data.textura.value : this.textura,
      detalles: data.detalles.present ? data.detalles.value : this.detalles,
      usos: data.usos.present ? data.usos.value : this.usos,
      confianzaIA: data.confianzaIA.present
          ? data.confianzaIA.value
          : this.confianzaIA,
      favorita: data.favorita.present ? data.favorita.value : this.favorita,
      enDescarte: data.enDescarte.present
          ? data.enDescarte.value
          : this.enDescarte,
      propietarioId: data.propietarioId.present
          ? data.propietarioId.value
          : this.propietarioId,
      nivelCapa: data.nivelCapa.present ? data.nivelCapa.value : this.nivelCapa,
      rolEstructural: data.rolEstructural.present
          ? data.rolEstructural.value
          : this.rolEstructural,
      estructura: data.estructura.present
          ? data.estructura.value
          : this.estructura,
      aislamiento: data.aislamiento.present
          ? data.aislamiento.value
          : this.aislamiento,
      solapa: data.solapa.present ? data.solapa.value : this.solapa,
      modoUso: data.modoUso.present ? data.modoUso.value : this.modoUso,
      compatibilidadCapas: data.compatibilidadCapas.present
          ? data.compatibilidadCapas.value
          : this.compatibilidadCapas,
      origenAtributos: data.origenAtributos.present
          ? data.origenAtributos.value
          : this.origenAtributos,
      confianzaAtributos: data.confianzaAtributos.present
          ? data.confianzaAtributos.value
          : this.confianzaAtributos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Prenda(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('categoria: $categoria, ')
          ..write('subcategoria: $subcategoria, ')
          ..write('colorPrincipal: $colorPrincipal, ')
          ..write('coloresSecundarios: $coloresSecundarios, ')
          ..write('estaciones: $estaciones, ')
          ..write('tempMin: $tempMin, ')
          ..write('tempMax: $tempMax, ')
          ..write('estilo: $estilo, ')
          ..write('formalidad: $formalidad, ')
          ..write('material: $material, ')
          ..write('disponibilidad: $disponibilidad, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('fechaAlta: $fechaAlta, ')
          ..write('vecesUsado: $vecesUsado, ')
          ..write('ultimoUso: $ultimoUso, ')
          ..write('manga: $manga, ')
          ..write('cuello: $cuello, ')
          ..write('corte: $corte, ')
          ..write('ajuste: $ajuste, ')
          ..write('longitud: $longitud, ')
          ..write('cierre: $cierre, ')
          ..write('estampado: $estampado, ')
          ..write('textura: $textura, ')
          ..write('detalles: $detalles, ')
          ..write('usos: $usos, ')
          ..write('confianzaIA: $confianzaIA, ')
          ..write('favorita: $favorita, ')
          ..write('enDescarte: $enDescarte, ')
          ..write('propietarioId: $propietarioId, ')
          ..write('nivelCapa: $nivelCapa, ')
          ..write('rolEstructural: $rolEstructural, ')
          ..write('estructura: $estructura, ')
          ..write('aislamiento: $aislamiento, ')
          ..write('solapa: $solapa, ')
          ..write('modoUso: $modoUso, ')
          ..write('compatibilidadCapas: $compatibilidadCapas, ')
          ..write('origenAtributos: $origenAtributos, ')
          ..write('confianzaAtributos: $confianzaAtributos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    nombre,
    categoria,
    subcategoria,
    colorPrincipal,
    coloresSecundarios,
    estaciones,
    tempMin,
    tempMax,
    estilo,
    formalidad,
    material,
    disponibilidad,
    fotoPath,
    thumbPath,
    fechaAlta,
    vecesUsado,
    ultimoUso,
    manga,
    cuello,
    corte,
    ajuste,
    longitud,
    cierre,
    estampado,
    textura,
    detalles,
    usos,
    confianzaIA,
    favorita,
    enDescarte,
    propietarioId,
    nivelCapa,
    rolEstructural,
    estructura,
    aislamiento,
    solapa,
    modoUso,
    compatibilidadCapas,
    origenAtributos,
    confianzaAtributos,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Prenda &&
          other.id == this.id &&
          other.nombre == this.nombre &&
          other.categoria == this.categoria &&
          other.subcategoria == this.subcategoria &&
          other.colorPrincipal == this.colorPrincipal &&
          other.coloresSecundarios == this.coloresSecundarios &&
          other.estaciones == this.estaciones &&
          other.tempMin == this.tempMin &&
          other.tempMax == this.tempMax &&
          other.estilo == this.estilo &&
          other.formalidad == this.formalidad &&
          other.material == this.material &&
          other.disponibilidad == this.disponibilidad &&
          other.fotoPath == this.fotoPath &&
          other.thumbPath == this.thumbPath &&
          other.fechaAlta == this.fechaAlta &&
          other.vecesUsado == this.vecesUsado &&
          other.ultimoUso == this.ultimoUso &&
          other.manga == this.manga &&
          other.cuello == this.cuello &&
          other.corte == this.corte &&
          other.ajuste == this.ajuste &&
          other.longitud == this.longitud &&
          other.cierre == this.cierre &&
          other.estampado == this.estampado &&
          other.textura == this.textura &&
          other.detalles == this.detalles &&
          other.usos == this.usos &&
          other.confianzaIA == this.confianzaIA &&
          other.favorita == this.favorita &&
          other.enDescarte == this.enDescarte &&
          other.propietarioId == this.propietarioId &&
          other.nivelCapa == this.nivelCapa &&
          other.rolEstructural == this.rolEstructural &&
          other.estructura == this.estructura &&
          other.aislamiento == this.aislamiento &&
          other.solapa == this.solapa &&
          other.modoUso == this.modoUso &&
          other.compatibilidadCapas == this.compatibilidadCapas &&
          other.origenAtributos == this.origenAtributos &&
          other.confianzaAtributos == this.confianzaAtributos);
}

class ItemsCompanion extends UpdateCompanion<Prenda> {
  final Value<int> id;
  final Value<String> nombre;
  final Value<Categoria> categoria;
  final Value<String> subcategoria;
  final Value<String> colorPrincipal;
  final Value<String> coloresSecundarios;
  final Value<Set<Estacion>> estaciones;
  final Value<double?> tempMin;
  final Value<double?> tempMax;
  final Value<Estilo> estilo;
  final Value<int> formalidad;
  final Value<String?> material;
  final Value<Disponibilidad> disponibilidad;
  final Value<String?> fotoPath;
  final Value<String?> thumbPath;
  final Value<DateTime> fechaAlta;
  final Value<int> vecesUsado;
  final Value<DateTime?> ultimoUso;
  final Value<String?> manga;
  final Value<String?> cuello;
  final Value<String?> corte;
  final Value<String?> ajuste;
  final Value<String?> longitud;
  final Value<String?> cierre;
  final Value<String?> estampado;
  final Value<String?> textura;
  final Value<String?> detalles;
  final Value<String?> usos;
  final Value<double?> confianzaIA;
  final Value<bool> favorita;
  final Value<bool> enDescarte;
  final Value<int?> propietarioId;
  final Value<int?> nivelCapa;
  final Value<String?> rolEstructural;
  final Value<String?> estructura;
  final Value<int?> aislamiento;
  final Value<String?> solapa;
  final Value<String?> modoUso;
  final Value<String?> compatibilidadCapas;
  final Value<String?> origenAtributos;
  final Value<String?> confianzaAtributos;
  const ItemsCompanion({
    this.id = const Value.absent(),
    this.nombre = const Value.absent(),
    this.categoria = const Value.absent(),
    this.subcategoria = const Value.absent(),
    this.colorPrincipal = const Value.absent(),
    this.coloresSecundarios = const Value.absent(),
    this.estaciones = const Value.absent(),
    this.tempMin = const Value.absent(),
    this.tempMax = const Value.absent(),
    this.estilo = const Value.absent(),
    this.formalidad = const Value.absent(),
    this.material = const Value.absent(),
    this.disponibilidad = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.fechaAlta = const Value.absent(),
    this.vecesUsado = const Value.absent(),
    this.ultimoUso = const Value.absent(),
    this.manga = const Value.absent(),
    this.cuello = const Value.absent(),
    this.corte = const Value.absent(),
    this.ajuste = const Value.absent(),
    this.longitud = const Value.absent(),
    this.cierre = const Value.absent(),
    this.estampado = const Value.absent(),
    this.textura = const Value.absent(),
    this.detalles = const Value.absent(),
    this.usos = const Value.absent(),
    this.confianzaIA = const Value.absent(),
    this.favorita = const Value.absent(),
    this.enDescarte = const Value.absent(),
    this.propietarioId = const Value.absent(),
    this.nivelCapa = const Value.absent(),
    this.rolEstructural = const Value.absent(),
    this.estructura = const Value.absent(),
    this.aislamiento = const Value.absent(),
    this.solapa = const Value.absent(),
    this.modoUso = const Value.absent(),
    this.compatibilidadCapas = const Value.absent(),
    this.origenAtributos = const Value.absent(),
    this.confianzaAtributos = const Value.absent(),
  });
  ItemsCompanion.insert({
    this.id = const Value.absent(),
    required String nombre,
    required Categoria categoria,
    this.subcategoria = const Value.absent(),
    required String colorPrincipal,
    this.coloresSecundarios = const Value.absent(),
    this.estaciones = const Value.absent(),
    this.tempMin = const Value.absent(),
    this.tempMax = const Value.absent(),
    this.estilo = const Value.absent(),
    this.formalidad = const Value.absent(),
    this.material = const Value.absent(),
    this.disponibilidad = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.thumbPath = const Value.absent(),
    this.fechaAlta = const Value.absent(),
    this.vecesUsado = const Value.absent(),
    this.ultimoUso = const Value.absent(),
    this.manga = const Value.absent(),
    this.cuello = const Value.absent(),
    this.corte = const Value.absent(),
    this.ajuste = const Value.absent(),
    this.longitud = const Value.absent(),
    this.cierre = const Value.absent(),
    this.estampado = const Value.absent(),
    this.textura = const Value.absent(),
    this.detalles = const Value.absent(),
    this.usos = const Value.absent(),
    this.confianzaIA = const Value.absent(),
    this.favorita = const Value.absent(),
    this.enDescarte = const Value.absent(),
    this.propietarioId = const Value.absent(),
    this.nivelCapa = const Value.absent(),
    this.rolEstructural = const Value.absent(),
    this.estructura = const Value.absent(),
    this.aislamiento = const Value.absent(),
    this.solapa = const Value.absent(),
    this.modoUso = const Value.absent(),
    this.compatibilidadCapas = const Value.absent(),
    this.origenAtributos = const Value.absent(),
    this.confianzaAtributos = const Value.absent(),
  }) : nombre = Value(nombre),
       categoria = Value(categoria),
       colorPrincipal = Value(colorPrincipal);
  static Insertable<Prenda> custom({
    Expression<int>? id,
    Expression<String>? nombre,
    Expression<int>? categoria,
    Expression<String>? subcategoria,
    Expression<String>? colorPrincipal,
    Expression<String>? coloresSecundarios,
    Expression<int>? estaciones,
    Expression<double>? tempMin,
    Expression<double>? tempMax,
    Expression<int>? estilo,
    Expression<int>? formalidad,
    Expression<String>? material,
    Expression<int>? disponibilidad,
    Expression<String>? fotoPath,
    Expression<String>? thumbPath,
    Expression<DateTime>? fechaAlta,
    Expression<int>? vecesUsado,
    Expression<DateTime>? ultimoUso,
    Expression<String>? manga,
    Expression<String>? cuello,
    Expression<String>? corte,
    Expression<String>? ajuste,
    Expression<String>? longitud,
    Expression<String>? cierre,
    Expression<String>? estampado,
    Expression<String>? textura,
    Expression<String>? detalles,
    Expression<String>? usos,
    Expression<double>? confianzaIA,
    Expression<bool>? favorita,
    Expression<bool>? enDescarte,
    Expression<int>? propietarioId,
    Expression<int>? nivelCapa,
    Expression<String>? rolEstructural,
    Expression<String>? estructura,
    Expression<int>? aislamiento,
    Expression<String>? solapa,
    Expression<String>? modoUso,
    Expression<String>? compatibilidadCapas,
    Expression<String>? origenAtributos,
    Expression<String>? confianzaAtributos,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (nombre != null) 'nombre': nombre,
      if (categoria != null) 'categoria': categoria,
      if (subcategoria != null) 'subcategoria': subcategoria,
      if (colorPrincipal != null) 'color_principal': colorPrincipal,
      if (coloresSecundarios != null) 'colores_secundarios': coloresSecundarios,
      if (estaciones != null) 'estaciones': estaciones,
      if (tempMin != null) 'temp_min': tempMin,
      if (tempMax != null) 'temp_max': tempMax,
      if (estilo != null) 'estilo': estilo,
      if (formalidad != null) 'formalidad': formalidad,
      if (material != null) 'material': material,
      if (disponibilidad != null) 'disponibilidad': disponibilidad,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (thumbPath != null) 'thumb_path': thumbPath,
      if (fechaAlta != null) 'fecha_alta': fechaAlta,
      if (vecesUsado != null) 'veces_usado': vecesUsado,
      if (ultimoUso != null) 'ultimo_uso': ultimoUso,
      if (manga != null) 'manga': manga,
      if (cuello != null) 'cuello': cuello,
      if (corte != null) 'corte': corte,
      if (ajuste != null) 'ajuste': ajuste,
      if (longitud != null) 'longitud': longitud,
      if (cierre != null) 'cierre': cierre,
      if (estampado != null) 'estampado': estampado,
      if (textura != null) 'textura': textura,
      if (detalles != null) 'detalles': detalles,
      if (usos != null) 'usos': usos,
      if (confianzaIA != null) 'confianza_i_a': confianzaIA,
      if (favorita != null) 'favorita': favorita,
      if (enDescarte != null) 'en_descarte': enDescarte,
      if (propietarioId != null) 'propietario_id': propietarioId,
      if (nivelCapa != null) 'nivel_capa': nivelCapa,
      if (rolEstructural != null) 'rol_estructural': rolEstructural,
      if (estructura != null) 'estructura': estructura,
      if (aislamiento != null) 'aislamiento': aislamiento,
      if (solapa != null) 'solapa': solapa,
      if (modoUso != null) 'modo_uso': modoUso,
      if (compatibilidadCapas != null)
        'compatibilidad_capas': compatibilidadCapas,
      if (origenAtributos != null) 'origen_atributos': origenAtributos,
      if (confianzaAtributos != null) 'confianza_atributos': confianzaAtributos,
    });
  }

  ItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? nombre,
    Value<Categoria>? categoria,
    Value<String>? subcategoria,
    Value<String>? colorPrincipal,
    Value<String>? coloresSecundarios,
    Value<Set<Estacion>>? estaciones,
    Value<double?>? tempMin,
    Value<double?>? tempMax,
    Value<Estilo>? estilo,
    Value<int>? formalidad,
    Value<String?>? material,
    Value<Disponibilidad>? disponibilidad,
    Value<String?>? fotoPath,
    Value<String?>? thumbPath,
    Value<DateTime>? fechaAlta,
    Value<int>? vecesUsado,
    Value<DateTime?>? ultimoUso,
    Value<String?>? manga,
    Value<String?>? cuello,
    Value<String?>? corte,
    Value<String?>? ajuste,
    Value<String?>? longitud,
    Value<String?>? cierre,
    Value<String?>? estampado,
    Value<String?>? textura,
    Value<String?>? detalles,
    Value<String?>? usos,
    Value<double?>? confianzaIA,
    Value<bool>? favorita,
    Value<bool>? enDescarte,
    Value<int?>? propietarioId,
    Value<int?>? nivelCapa,
    Value<String?>? rolEstructural,
    Value<String?>? estructura,
    Value<int?>? aislamiento,
    Value<String?>? solapa,
    Value<String?>? modoUso,
    Value<String?>? compatibilidadCapas,
    Value<String?>? origenAtributos,
    Value<String?>? confianzaAtributos,
  }) {
    return ItemsCompanion(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      categoria: categoria ?? this.categoria,
      subcategoria: subcategoria ?? this.subcategoria,
      colorPrincipal: colorPrincipal ?? this.colorPrincipal,
      coloresSecundarios: coloresSecundarios ?? this.coloresSecundarios,
      estaciones: estaciones ?? this.estaciones,
      tempMin: tempMin ?? this.tempMin,
      tempMax: tempMax ?? this.tempMax,
      estilo: estilo ?? this.estilo,
      formalidad: formalidad ?? this.formalidad,
      material: material ?? this.material,
      disponibilidad: disponibilidad ?? this.disponibilidad,
      fotoPath: fotoPath ?? this.fotoPath,
      thumbPath: thumbPath ?? this.thumbPath,
      fechaAlta: fechaAlta ?? this.fechaAlta,
      vecesUsado: vecesUsado ?? this.vecesUsado,
      ultimoUso: ultimoUso ?? this.ultimoUso,
      manga: manga ?? this.manga,
      cuello: cuello ?? this.cuello,
      corte: corte ?? this.corte,
      ajuste: ajuste ?? this.ajuste,
      longitud: longitud ?? this.longitud,
      cierre: cierre ?? this.cierre,
      estampado: estampado ?? this.estampado,
      textura: textura ?? this.textura,
      detalles: detalles ?? this.detalles,
      usos: usos ?? this.usos,
      confianzaIA: confianzaIA ?? this.confianzaIA,
      favorita: favorita ?? this.favorita,
      enDescarte: enDescarte ?? this.enDescarte,
      propietarioId: propietarioId ?? this.propietarioId,
      nivelCapa: nivelCapa ?? this.nivelCapa,
      rolEstructural: rolEstructural ?? this.rolEstructural,
      estructura: estructura ?? this.estructura,
      aislamiento: aislamiento ?? this.aislamiento,
      solapa: solapa ?? this.solapa,
      modoUso: modoUso ?? this.modoUso,
      compatibilidadCapas: compatibilidadCapas ?? this.compatibilidadCapas,
      origenAtributos: origenAtributos ?? this.origenAtributos,
      confianzaAtributos: confianzaAtributos ?? this.confianzaAtributos,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (categoria.present) {
      map['categoria'] = Variable<int>(
        $ItemsTable.$convertercategoria.toSql(categoria.value),
      );
    }
    if (subcategoria.present) {
      map['subcategoria'] = Variable<String>(subcategoria.value);
    }
    if (colorPrincipal.present) {
      map['color_principal'] = Variable<String>(colorPrincipal.value);
    }
    if (coloresSecundarios.present) {
      map['colores_secundarios'] = Variable<String>(coloresSecundarios.value);
    }
    if (estaciones.present) {
      map['estaciones'] = Variable<int>(
        $ItemsTable.$converterestaciones.toSql(estaciones.value),
      );
    }
    if (tempMin.present) {
      map['temp_min'] = Variable<double>(tempMin.value);
    }
    if (tempMax.present) {
      map['temp_max'] = Variable<double>(tempMax.value);
    }
    if (estilo.present) {
      map['estilo'] = Variable<int>(
        $ItemsTable.$converterestilo.toSql(estilo.value),
      );
    }
    if (formalidad.present) {
      map['formalidad'] = Variable<int>(formalidad.value);
    }
    if (material.present) {
      map['material'] = Variable<String>(material.value);
    }
    if (disponibilidad.present) {
      map['disponibilidad'] = Variable<int>(
        $ItemsTable.$converterdisponibilidad.toSql(disponibilidad.value),
      );
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (thumbPath.present) {
      map['thumb_path'] = Variable<String>(thumbPath.value);
    }
    if (fechaAlta.present) {
      map['fecha_alta'] = Variable<DateTime>(fechaAlta.value);
    }
    if (vecesUsado.present) {
      map['veces_usado'] = Variable<int>(vecesUsado.value);
    }
    if (ultimoUso.present) {
      map['ultimo_uso'] = Variable<DateTime>(ultimoUso.value);
    }
    if (manga.present) {
      map['manga'] = Variable<String>(manga.value);
    }
    if (cuello.present) {
      map['cuello'] = Variable<String>(cuello.value);
    }
    if (corte.present) {
      map['corte'] = Variable<String>(corte.value);
    }
    if (ajuste.present) {
      map['ajuste'] = Variable<String>(ajuste.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<String>(longitud.value);
    }
    if (cierre.present) {
      map['cierre'] = Variable<String>(cierre.value);
    }
    if (estampado.present) {
      map['estampado'] = Variable<String>(estampado.value);
    }
    if (textura.present) {
      map['textura'] = Variable<String>(textura.value);
    }
    if (detalles.present) {
      map['detalles'] = Variable<String>(detalles.value);
    }
    if (usos.present) {
      map['usos'] = Variable<String>(usos.value);
    }
    if (confianzaIA.present) {
      map['confianza_i_a'] = Variable<double>(confianzaIA.value);
    }
    if (favorita.present) {
      map['favorita'] = Variable<bool>(favorita.value);
    }
    if (enDescarte.present) {
      map['en_descarte'] = Variable<bool>(enDescarte.value);
    }
    if (propietarioId.present) {
      map['propietario_id'] = Variable<int>(propietarioId.value);
    }
    if (nivelCapa.present) {
      map['nivel_capa'] = Variable<int>(nivelCapa.value);
    }
    if (rolEstructural.present) {
      map['rol_estructural'] = Variable<String>(rolEstructural.value);
    }
    if (estructura.present) {
      map['estructura'] = Variable<String>(estructura.value);
    }
    if (aislamiento.present) {
      map['aislamiento'] = Variable<int>(aislamiento.value);
    }
    if (solapa.present) {
      map['solapa'] = Variable<String>(solapa.value);
    }
    if (modoUso.present) {
      map['modo_uso'] = Variable<String>(modoUso.value);
    }
    if (compatibilidadCapas.present) {
      map['compatibilidad_capas'] = Variable<String>(compatibilidadCapas.value);
    }
    if (origenAtributos.present) {
      map['origen_atributos'] = Variable<String>(origenAtributos.value);
    }
    if (confianzaAtributos.present) {
      map['confianza_atributos'] = Variable<String>(confianzaAtributos.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemsCompanion(')
          ..write('id: $id, ')
          ..write('nombre: $nombre, ')
          ..write('categoria: $categoria, ')
          ..write('subcategoria: $subcategoria, ')
          ..write('colorPrincipal: $colorPrincipal, ')
          ..write('coloresSecundarios: $coloresSecundarios, ')
          ..write('estaciones: $estaciones, ')
          ..write('tempMin: $tempMin, ')
          ..write('tempMax: $tempMax, ')
          ..write('estilo: $estilo, ')
          ..write('formalidad: $formalidad, ')
          ..write('material: $material, ')
          ..write('disponibilidad: $disponibilidad, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('thumbPath: $thumbPath, ')
          ..write('fechaAlta: $fechaAlta, ')
          ..write('vecesUsado: $vecesUsado, ')
          ..write('ultimoUso: $ultimoUso, ')
          ..write('manga: $manga, ')
          ..write('cuello: $cuello, ')
          ..write('corte: $corte, ')
          ..write('ajuste: $ajuste, ')
          ..write('longitud: $longitud, ')
          ..write('cierre: $cierre, ')
          ..write('estampado: $estampado, ')
          ..write('textura: $textura, ')
          ..write('detalles: $detalles, ')
          ..write('usos: $usos, ')
          ..write('confianzaIA: $confianzaIA, ')
          ..write('favorita: $favorita, ')
          ..write('enDescarte: $enDescarte, ')
          ..write('propietarioId: $propietarioId, ')
          ..write('nivelCapa: $nivelCapa, ')
          ..write('rolEstructural: $rolEstructural, ')
          ..write('estructura: $estructura, ')
          ..write('aislamiento: $aislamiento, ')
          ..write('solapa: $solapa, ')
          ..write('modoUso: $modoUso, ')
          ..write('compatibilidadCapas: $compatibilidadCapas, ')
          ..write('origenAtributos: $origenAtributos, ')
          ..write('confianzaAtributos: $confianzaAtributos')
          ..write(')'))
        .toString();
  }
}

class $OutfitsTable extends Outfits with TableInfo<$OutfitsTable, Conjunto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _propietarioIdMeta = const VerificationMeta(
    'propietarioId',
  );
  @override
  late final GeneratedColumn<int> propietarioId = GeneratedColumn<int>(
    'propietario_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aceptadoMeta = const VerificationMeta(
    'aceptado',
  );
  @override
  late final GeneratedColumn<bool> aceptado = GeneratedColumn<bool>(
    'aceptado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("aceptado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _planificadoMeta = const VerificationMeta(
    'planificado',
  );
  @override
  late final GeneratedColumn<bool> planificado = GeneratedColumn<bool>(
    'planificado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("planificado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Ocasion, int> ocasion =
      GeneratedColumn<int>(
        'ocasion',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Ocasion>($OutfitsTable.$converterocasion);
  static const VerificationMeta _tempRealMeta = const VerificationMeta(
    'tempReal',
  );
  @override
  late final GeneratedColumn<double> tempReal = GeneratedColumn<double>(
    'temp_real',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sensacionMeta = const VerificationMeta(
    'sensacion',
  );
  @override
  late final GeneratedColumn<double> sensacion = GeneratedColumn<double>(
    'sensacion',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _condicionMeta = const VerificationMeta(
    'condicion',
  );
  @override
  late final GeneratedColumn<String> condicion = GeneratedColumn<String>(
    'condicion',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _notaMeta = const VerificationMeta('nota');
  @override
  late final GeneratedColumn<String> nota = GeneratedColumn<String>(
    'nota',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fecha,
    propietarioId,
    aceptado,
    planificado,
    ocasion,
    tempReal,
    sensacion,
    condicion,
    nota,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfits';
  @override
  VerificationContext validateIntegrity(
    Insertable<Conjunto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('propietario_id')) {
      context.handle(
        _propietarioIdMeta,
        propietarioId.isAcceptableOrUnknown(
          data['propietario_id']!,
          _propietarioIdMeta,
        ),
      );
    }
    if (data.containsKey('aceptado')) {
      context.handle(
        _aceptadoMeta,
        aceptado.isAcceptableOrUnknown(data['aceptado']!, _aceptadoMeta),
      );
    }
    if (data.containsKey('planificado')) {
      context.handle(
        _planificadoMeta,
        planificado.isAcceptableOrUnknown(
          data['planificado']!,
          _planificadoMeta,
        ),
      );
    }
    if (data.containsKey('temp_real')) {
      context.handle(
        _tempRealMeta,
        tempReal.isAcceptableOrUnknown(data['temp_real']!, _tempRealMeta),
      );
    }
    if (data.containsKey('sensacion')) {
      context.handle(
        _sensacionMeta,
        sensacion.isAcceptableOrUnknown(data['sensacion']!, _sensacionMeta),
      );
    }
    if (data.containsKey('condicion')) {
      context.handle(
        _condicionMeta,
        condicion.isAcceptableOrUnknown(data['condicion']!, _condicionMeta),
      );
    }
    if (data.containsKey('nota')) {
      context.handle(
        _notaMeta,
        nota.isAcceptableOrUnknown(data['nota']!, _notaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Conjunto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Conjunto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      propietarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}propietario_id'],
      ),
      aceptado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}aceptado'],
      )!,
      planificado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}planificado'],
      )!,
      ocasion: $OutfitsTable.$converterocasion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}ocasion'],
        )!,
      ),
      tempReal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_real'],
      ),
      sensacion: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sensacion'],
      ),
      condicion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}condicion'],
      )!,
      nota: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nota'],
      )!,
    );
  }

  @override
  $OutfitsTable createAlias(String alias) {
    return $OutfitsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Ocasion, int, int> $converterocasion =
      const EnumIndexConverter<Ocasion>(Ocasion.values);
}

class Conjunto extends DataClass implements Insertable<Conjunto> {
  final int id;

  /// Fecha de uso real o fecha planificada.
  final DateTime fecha;
  final int? propietarioId;
  final bool aceptado;
  final bool planificado;
  final Ocasion ocasion;

  /// Condiciones meteorológicas del día en que se usó.
  final double? tempReal;
  final double? sensacion;
  final String condicion;
  final String nota;
  const Conjunto({
    required this.id,
    required this.fecha,
    this.propietarioId,
    required this.aceptado,
    required this.planificado,
    required this.ocasion,
    this.tempReal,
    this.sensacion,
    required this.condicion,
    required this.nota,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['fecha'] = Variable<DateTime>(fecha);
    if (!nullToAbsent || propietarioId != null) {
      map['propietario_id'] = Variable<int>(propietarioId);
    }
    map['aceptado'] = Variable<bool>(aceptado);
    map['planificado'] = Variable<bool>(planificado);
    {
      map['ocasion'] = Variable<int>(
        $OutfitsTable.$converterocasion.toSql(ocasion),
      );
    }
    if (!nullToAbsent || tempReal != null) {
      map['temp_real'] = Variable<double>(tempReal);
    }
    if (!nullToAbsent || sensacion != null) {
      map['sensacion'] = Variable<double>(sensacion);
    }
    map['condicion'] = Variable<String>(condicion);
    map['nota'] = Variable<String>(nota);
    return map;
  }

  OutfitsCompanion toCompanion(bool nullToAbsent) {
    return OutfitsCompanion(
      id: Value(id),
      fecha: Value(fecha),
      propietarioId: propietarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(propietarioId),
      aceptado: Value(aceptado),
      planificado: Value(planificado),
      ocasion: Value(ocasion),
      tempReal: tempReal == null && nullToAbsent
          ? const Value.absent()
          : Value(tempReal),
      sensacion: sensacion == null && nullToAbsent
          ? const Value.absent()
          : Value(sensacion),
      condicion: Value(condicion),
      nota: Value(nota),
    );
  }

  factory Conjunto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Conjunto(
      id: serializer.fromJson<int>(json['id']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      propietarioId: serializer.fromJson<int?>(json['propietarioId']),
      aceptado: serializer.fromJson<bool>(json['aceptado']),
      planificado: serializer.fromJson<bool>(json['planificado']),
      ocasion: $OutfitsTable.$converterocasion.fromJson(
        serializer.fromJson<int>(json['ocasion']),
      ),
      tempReal: serializer.fromJson<double?>(json['tempReal']),
      sensacion: serializer.fromJson<double?>(json['sensacion']),
      condicion: serializer.fromJson<String>(json['condicion']),
      nota: serializer.fromJson<String>(json['nota']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'fecha': serializer.toJson<DateTime>(fecha),
      'propietarioId': serializer.toJson<int?>(propietarioId),
      'aceptado': serializer.toJson<bool>(aceptado),
      'planificado': serializer.toJson<bool>(planificado),
      'ocasion': serializer.toJson<int>(
        $OutfitsTable.$converterocasion.toJson(ocasion),
      ),
      'tempReal': serializer.toJson<double?>(tempReal),
      'sensacion': serializer.toJson<double?>(sensacion),
      'condicion': serializer.toJson<String>(condicion),
      'nota': serializer.toJson<String>(nota),
    };
  }

  Conjunto copyWith({
    int? id,
    DateTime? fecha,
    Value<int?> propietarioId = const Value.absent(),
    bool? aceptado,
    bool? planificado,
    Ocasion? ocasion,
    Value<double?> tempReal = const Value.absent(),
    Value<double?> sensacion = const Value.absent(),
    String? condicion,
    String? nota,
  }) => Conjunto(
    id: id ?? this.id,
    fecha: fecha ?? this.fecha,
    propietarioId: propietarioId.present
        ? propietarioId.value
        : this.propietarioId,
    aceptado: aceptado ?? this.aceptado,
    planificado: planificado ?? this.planificado,
    ocasion: ocasion ?? this.ocasion,
    tempReal: tempReal.present ? tempReal.value : this.tempReal,
    sensacion: sensacion.present ? sensacion.value : this.sensacion,
    condicion: condicion ?? this.condicion,
    nota: nota ?? this.nota,
  );
  Conjunto copyWithCompanion(OutfitsCompanion data) {
    return Conjunto(
      id: data.id.present ? data.id.value : this.id,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      propietarioId: data.propietarioId.present
          ? data.propietarioId.value
          : this.propietarioId,
      aceptado: data.aceptado.present ? data.aceptado.value : this.aceptado,
      planificado: data.planificado.present
          ? data.planificado.value
          : this.planificado,
      ocasion: data.ocasion.present ? data.ocasion.value : this.ocasion,
      tempReal: data.tempReal.present ? data.tempReal.value : this.tempReal,
      sensacion: data.sensacion.present ? data.sensacion.value : this.sensacion,
      condicion: data.condicion.present ? data.condicion.value : this.condicion,
      nota: data.nota.present ? data.nota.value : this.nota,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Conjunto(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('propietarioId: $propietarioId, ')
          ..write('aceptado: $aceptado, ')
          ..write('planificado: $planificado, ')
          ..write('ocasion: $ocasion, ')
          ..write('tempReal: $tempReal, ')
          ..write('sensacion: $sensacion, ')
          ..write('condicion: $condicion, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    fecha,
    propietarioId,
    aceptado,
    planificado,
    ocasion,
    tempReal,
    sensacion,
    condicion,
    nota,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Conjunto &&
          other.id == this.id &&
          other.fecha == this.fecha &&
          other.propietarioId == this.propietarioId &&
          other.aceptado == this.aceptado &&
          other.planificado == this.planificado &&
          other.ocasion == this.ocasion &&
          other.tempReal == this.tempReal &&
          other.sensacion == this.sensacion &&
          other.condicion == this.condicion &&
          other.nota == this.nota);
}

class OutfitsCompanion extends UpdateCompanion<Conjunto> {
  final Value<int> id;
  final Value<DateTime> fecha;
  final Value<int?> propietarioId;
  final Value<bool> aceptado;
  final Value<bool> planificado;
  final Value<Ocasion> ocasion;
  final Value<double?> tempReal;
  final Value<double?> sensacion;
  final Value<String> condicion;
  final Value<String> nota;
  const OutfitsCompanion({
    this.id = const Value.absent(),
    this.fecha = const Value.absent(),
    this.propietarioId = const Value.absent(),
    this.aceptado = const Value.absent(),
    this.planificado = const Value.absent(),
    this.ocasion = const Value.absent(),
    this.tempReal = const Value.absent(),
    this.sensacion = const Value.absent(),
    this.condicion = const Value.absent(),
    this.nota = const Value.absent(),
  });
  OutfitsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime fecha,
    this.propietarioId = const Value.absent(),
    this.aceptado = const Value.absent(),
    this.planificado = const Value.absent(),
    this.ocasion = const Value.absent(),
    this.tempReal = const Value.absent(),
    this.sensacion = const Value.absent(),
    this.condicion = const Value.absent(),
    this.nota = const Value.absent(),
  }) : fecha = Value(fecha);
  static Insertable<Conjunto> custom({
    Expression<int>? id,
    Expression<DateTime>? fecha,
    Expression<int>? propietarioId,
    Expression<bool>? aceptado,
    Expression<bool>? planificado,
    Expression<int>? ocasion,
    Expression<double>? tempReal,
    Expression<double>? sensacion,
    Expression<String>? condicion,
    Expression<String>? nota,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fecha != null) 'fecha': fecha,
      if (propietarioId != null) 'propietario_id': propietarioId,
      if (aceptado != null) 'aceptado': aceptado,
      if (planificado != null) 'planificado': planificado,
      if (ocasion != null) 'ocasion': ocasion,
      if (tempReal != null) 'temp_real': tempReal,
      if (sensacion != null) 'sensacion': sensacion,
      if (condicion != null) 'condicion': condicion,
      if (nota != null) 'nota': nota,
    });
  }

  OutfitsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? fecha,
    Value<int?>? propietarioId,
    Value<bool>? aceptado,
    Value<bool>? planificado,
    Value<Ocasion>? ocasion,
    Value<double?>? tempReal,
    Value<double?>? sensacion,
    Value<String>? condicion,
    Value<String>? nota,
  }) {
    return OutfitsCompanion(
      id: id ?? this.id,
      fecha: fecha ?? this.fecha,
      propietarioId: propietarioId ?? this.propietarioId,
      aceptado: aceptado ?? this.aceptado,
      planificado: planificado ?? this.planificado,
      ocasion: ocasion ?? this.ocasion,
      tempReal: tempReal ?? this.tempReal,
      sensacion: sensacion ?? this.sensacion,
      condicion: condicion ?? this.condicion,
      nota: nota ?? this.nota,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (propietarioId.present) {
      map['propietario_id'] = Variable<int>(propietarioId.value);
    }
    if (aceptado.present) {
      map['aceptado'] = Variable<bool>(aceptado.value);
    }
    if (planificado.present) {
      map['planificado'] = Variable<bool>(planificado.value);
    }
    if (ocasion.present) {
      map['ocasion'] = Variable<int>(
        $OutfitsTable.$converterocasion.toSql(ocasion.value),
      );
    }
    if (tempReal.present) {
      map['temp_real'] = Variable<double>(tempReal.value);
    }
    if (sensacion.present) {
      map['sensacion'] = Variable<double>(sensacion.value);
    }
    if (condicion.present) {
      map['condicion'] = Variable<String>(condicion.value);
    }
    if (nota.present) {
      map['nota'] = Variable<String>(nota.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitsCompanion(')
          ..write('id: $id, ')
          ..write('fecha: $fecha, ')
          ..write('propietarioId: $propietarioId, ')
          ..write('aceptado: $aceptado, ')
          ..write('planificado: $planificado, ')
          ..write('ocasion: $ocasion, ')
          ..write('tempReal: $tempReal, ')
          ..write('sensacion: $sensacion, ')
          ..write('condicion: $condicion, ')
          ..write('nota: $nota')
          ..write(')'))
        .toString();
  }
}

class $OutfitItemsTable extends OutfitItems
    with TableInfo<$OutfitItemsTable, ItemDeConjunto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutfitItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _conjuntoIdMeta = const VerificationMeta(
    'conjuntoId',
  );
  @override
  late final GeneratedColumn<int> conjuntoId = GeneratedColumn<int>(
    'conjunto_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES outfits (id)',
    ),
  );
  static const VerificationMeta _prendaIdMeta = const VerificationMeta(
    'prendaId',
  );
  @override
  late final GeneratedColumn<int> prendaId = GeneratedColumn<int>(
    'prenda_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES items (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Rol, int> rol =
      GeneratedColumn<int>(
        'rol',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<Rol>($OutfitItemsTable.$converterrol);
  @override
  List<GeneratedColumn> get $columns => [id, conjuntoId, prendaId, rol];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outfit_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemDeConjunto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('conjunto_id')) {
      context.handle(
        _conjuntoIdMeta,
        conjuntoId.isAcceptableOrUnknown(data['conjunto_id']!, _conjuntoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_conjuntoIdMeta);
    }
    if (data.containsKey('prenda_id')) {
      context.handle(
        _prendaIdMeta,
        prendaId.isAcceptableOrUnknown(data['prenda_id']!, _prendaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_prendaIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ItemDeConjunto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemDeConjunto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      conjuntoId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}conjunto_id'],
      )!,
      prendaId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}prenda_id'],
      )!,
      rol: $OutfitItemsTable.$converterrol.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}rol'],
        )!,
      ),
    );
  }

  @override
  $OutfitItemsTable createAlias(String alias) {
    return $OutfitItemsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Rol, int, int> $converterrol =
      const EnumIndexConverter<Rol>(Rol.values);
}

class ItemDeConjunto extends DataClass implements Insertable<ItemDeConjunto> {
  final int id;
  final int conjuntoId;
  final int prendaId;
  final Rol rol;
  const ItemDeConjunto({
    required this.id,
    required this.conjuntoId,
    required this.prendaId,
    required this.rol,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['conjunto_id'] = Variable<int>(conjuntoId);
    map['prenda_id'] = Variable<int>(prendaId);
    {
      map['rol'] = Variable<int>($OutfitItemsTable.$converterrol.toSql(rol));
    }
    return map;
  }

  OutfitItemsCompanion toCompanion(bool nullToAbsent) {
    return OutfitItemsCompanion(
      id: Value(id),
      conjuntoId: Value(conjuntoId),
      prendaId: Value(prendaId),
      rol: Value(rol),
    );
  }

  factory ItemDeConjunto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemDeConjunto(
      id: serializer.fromJson<int>(json['id']),
      conjuntoId: serializer.fromJson<int>(json['conjuntoId']),
      prendaId: serializer.fromJson<int>(json['prendaId']),
      rol: $OutfitItemsTable.$converterrol.fromJson(
        serializer.fromJson<int>(json['rol']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'conjuntoId': serializer.toJson<int>(conjuntoId),
      'prendaId': serializer.toJson<int>(prendaId),
      'rol': serializer.toJson<int>(
        $OutfitItemsTable.$converterrol.toJson(rol),
      ),
    };
  }

  ItemDeConjunto copyWith({
    int? id,
    int? conjuntoId,
    int? prendaId,
    Rol? rol,
  }) => ItemDeConjunto(
    id: id ?? this.id,
    conjuntoId: conjuntoId ?? this.conjuntoId,
    prendaId: prendaId ?? this.prendaId,
    rol: rol ?? this.rol,
  );
  ItemDeConjunto copyWithCompanion(OutfitItemsCompanion data) {
    return ItemDeConjunto(
      id: data.id.present ? data.id.value : this.id,
      conjuntoId: data.conjuntoId.present
          ? data.conjuntoId.value
          : this.conjuntoId,
      prendaId: data.prendaId.present ? data.prendaId.value : this.prendaId,
      rol: data.rol.present ? data.rol.value : this.rol,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemDeConjunto(')
          ..write('id: $id, ')
          ..write('conjuntoId: $conjuntoId, ')
          ..write('prendaId: $prendaId, ')
          ..write('rol: $rol')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, conjuntoId, prendaId, rol);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemDeConjunto &&
          other.id == this.id &&
          other.conjuntoId == this.conjuntoId &&
          other.prendaId == this.prendaId &&
          other.rol == this.rol);
}

class OutfitItemsCompanion extends UpdateCompanion<ItemDeConjunto> {
  final Value<int> id;
  final Value<int> conjuntoId;
  final Value<int> prendaId;
  final Value<Rol> rol;
  const OutfitItemsCompanion({
    this.id = const Value.absent(),
    this.conjuntoId = const Value.absent(),
    this.prendaId = const Value.absent(),
    this.rol = const Value.absent(),
  });
  OutfitItemsCompanion.insert({
    this.id = const Value.absent(),
    required int conjuntoId,
    required int prendaId,
    required Rol rol,
  }) : conjuntoId = Value(conjuntoId),
       prendaId = Value(prendaId),
       rol = Value(rol);
  static Insertable<ItemDeConjunto> custom({
    Expression<int>? id,
    Expression<int>? conjuntoId,
    Expression<int>? prendaId,
    Expression<int>? rol,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conjuntoId != null) 'conjunto_id': conjuntoId,
      if (prendaId != null) 'prenda_id': prendaId,
      if (rol != null) 'rol': rol,
    });
  }

  OutfitItemsCompanion copyWith({
    Value<int>? id,
    Value<int>? conjuntoId,
    Value<int>? prendaId,
    Value<Rol>? rol,
  }) {
    return OutfitItemsCompanion(
      id: id ?? this.id,
      conjuntoId: conjuntoId ?? this.conjuntoId,
      prendaId: prendaId ?? this.prendaId,
      rol: rol ?? this.rol,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (conjuntoId.present) {
      map['conjunto_id'] = Variable<int>(conjuntoId.value);
    }
    if (prendaId.present) {
      map['prenda_id'] = Variable<int>(prendaId.value);
    }
    if (rol.present) {
      map['rol'] = Variable<int>(
        $OutfitItemsTable.$converterrol.toSql(rol.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutfitItemsCompanion(')
          ..write('id: $id, ')
          ..write('conjuntoId: $conjuntoId, ')
          ..write('prendaId: $prendaId, ')
          ..write('rol: $rol')
          ..write(')'))
        .toString();
  }
}

class $AjustesTable extends Ajustes with TableInfo<$AjustesTable, Ajuste> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valorMeta = const VerificationMeta('valor');
  @override
  late final GeneratedColumn<String> valor = GeneratedColumn<String>(
    'valor',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [clave, valor];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Ajuste> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('valor')) {
      context.handle(
        _valorMeta,
        valor.isAcceptableOrUnknown(data['valor']!, _valorMeta),
      );
    } else if (isInserting) {
      context.missing(_valorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  Ajuste map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Ajuste(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      valor: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}valor'],
      )!,
    );
  }

  @override
  $AjustesTable createAlias(String alias) {
    return $AjustesTable(attachedDatabase, alias);
  }
}

class Ajuste extends DataClass implements Insertable<Ajuste> {
  final String clave;
  final String valor;
  const Ajuste({required this.clave, required this.valor});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['valor'] = Variable<String>(valor);
    return map;
  }

  AjustesCompanion toCompanion(bool nullToAbsent) {
    return AjustesCompanion(clave: Value(clave), valor: Value(valor));
  }

  factory Ajuste.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Ajuste(
      clave: serializer.fromJson<String>(json['clave']),
      valor: serializer.fromJson<String>(json['valor']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'valor': serializer.toJson<String>(valor),
    };
  }

  Ajuste copyWith({String? clave, String? valor}) =>
      Ajuste(clave: clave ?? this.clave, valor: valor ?? this.valor);
  Ajuste copyWithCompanion(AjustesCompanion data) {
    return Ajuste(
      clave: data.clave.present ? data.clave.value : this.clave,
      valor: data.valor.present ? data.valor.value : this.valor,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Ajuste(')
          ..write('clave: $clave, ')
          ..write('valor: $valor')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(clave, valor);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Ajuste &&
          other.clave == this.clave &&
          other.valor == this.valor);
}

class AjustesCompanion extends UpdateCompanion<Ajuste> {
  final Value<String> clave;
  final Value<String> valor;
  final Value<int> rowid;
  const AjustesCompanion({
    this.clave = const Value.absent(),
    this.valor = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesCompanion.insert({
    required String clave,
    required String valor,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       valor = Value(valor);
  static Insertable<Ajuste> custom({
    Expression<String>? clave,
    Expression<String>? valor,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (valor != null) 'valor': valor,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesCompanion copyWith({
    Value<String>? clave,
    Value<String>? valor,
    Value<int>? rowid,
  }) {
    return AjustesCompanion(
      clave: clave ?? this.clave,
      valor: valor ?? this.valor,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (valor.present) {
      map['valor'] = Variable<String>(valor.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesCompanion(')
          ..write('clave: $clave, ')
          ..write('valor: $valor, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeteoCacheTable extends MeteoCache
    with TableInfo<$MeteoCacheTable, RegistroMeteo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeteoCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _claveMeta = const VerificationMeta('clave');
  @override
  late final GeneratedColumn<String> clave = GeneratedColumn<String>(
    'clave',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _datosMeta = const VerificationMeta('datos');
  @override
  late final GeneratedColumn<String> datos = GeneratedColumn<String>(
    'datos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actualizadoMeta = const VerificationMeta(
    'actualizado',
  );
  @override
  late final GeneratedColumn<DateTime> actualizado = GeneratedColumn<DateTime>(
    'actualizado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudMeta = const VerificationMeta(
    'latitud',
  );
  @override
  late final GeneratedColumn<double> latitud = GeneratedColumn<double>(
    'latitud',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudMeta = const VerificationMeta(
    'longitud',
  );
  @override
  late final GeneratedColumn<double> longitud = GeneratedColumn<double>(
    'longitud',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lugarMeta = const VerificationMeta('lugar');
  @override
  late final GeneratedColumn<String> lugar = GeneratedColumn<String>(
    'lugar',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    clave,
    datos,
    actualizado,
    latitud,
    longitud,
    lugar,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meteo_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistroMeteo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('clave')) {
      context.handle(
        _claveMeta,
        clave.isAcceptableOrUnknown(data['clave']!, _claveMeta),
      );
    } else if (isInserting) {
      context.missing(_claveMeta);
    }
    if (data.containsKey('datos')) {
      context.handle(
        _datosMeta,
        datos.isAcceptableOrUnknown(data['datos']!, _datosMeta),
      );
    } else if (isInserting) {
      context.missing(_datosMeta);
    }
    if (data.containsKey('actualizado')) {
      context.handle(
        _actualizadoMeta,
        actualizado.isAcceptableOrUnknown(
          data['actualizado']!,
          _actualizadoMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_actualizadoMeta);
    }
    if (data.containsKey('latitud')) {
      context.handle(
        _latitudMeta,
        latitud.isAcceptableOrUnknown(data['latitud']!, _latitudMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudMeta);
    }
    if (data.containsKey('longitud')) {
      context.handle(
        _longitudMeta,
        longitud.isAcceptableOrUnknown(data['longitud']!, _longitudMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudMeta);
    }
    if (data.containsKey('lugar')) {
      context.handle(
        _lugarMeta,
        lugar.isAcceptableOrUnknown(data['lugar']!, _lugarMeta),
      );
    } else if (isInserting) {
      context.missing(_lugarMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {clave};
  @override
  RegistroMeteo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistroMeteo(
      clave: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}clave'],
      )!,
      datos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}datos'],
      )!,
      actualizado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado'],
      )!,
      latitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitud'],
      )!,
      longitud: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitud'],
      )!,
      lugar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lugar'],
      )!,
    );
  }

  @override
  $MeteoCacheTable createAlias(String alias) {
    return $MeteoCacheTable(attachedDatabase, alias);
  }
}

class RegistroMeteo extends DataClass implements Insertable<RegistroMeteo> {
  final String clave;
  final String datos;
  final DateTime actualizado;
  final double latitud;
  final double longitud;
  final String lugar;
  const RegistroMeteo({
    required this.clave,
    required this.datos,
    required this.actualizado,
    required this.latitud,
    required this.longitud,
    required this.lugar,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['clave'] = Variable<String>(clave);
    map['datos'] = Variable<String>(datos);
    map['actualizado'] = Variable<DateTime>(actualizado);
    map['latitud'] = Variable<double>(latitud);
    map['longitud'] = Variable<double>(longitud);
    map['lugar'] = Variable<String>(lugar);
    return map;
  }

  MeteoCacheCompanion toCompanion(bool nullToAbsent) {
    return MeteoCacheCompanion(
      clave: Value(clave),
      datos: Value(datos),
      actualizado: Value(actualizado),
      latitud: Value(latitud),
      longitud: Value(longitud),
      lugar: Value(lugar),
    );
  }

  factory RegistroMeteo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistroMeteo(
      clave: serializer.fromJson<String>(json['clave']),
      datos: serializer.fromJson<String>(json['datos']),
      actualizado: serializer.fromJson<DateTime>(json['actualizado']),
      latitud: serializer.fromJson<double>(json['latitud']),
      longitud: serializer.fromJson<double>(json['longitud']),
      lugar: serializer.fromJson<String>(json['lugar']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'clave': serializer.toJson<String>(clave),
      'datos': serializer.toJson<String>(datos),
      'actualizado': serializer.toJson<DateTime>(actualizado),
      'latitud': serializer.toJson<double>(latitud),
      'longitud': serializer.toJson<double>(longitud),
      'lugar': serializer.toJson<String>(lugar),
    };
  }

  RegistroMeteo copyWith({
    String? clave,
    String? datos,
    DateTime? actualizado,
    double? latitud,
    double? longitud,
    String? lugar,
  }) => RegistroMeteo(
    clave: clave ?? this.clave,
    datos: datos ?? this.datos,
    actualizado: actualizado ?? this.actualizado,
    latitud: latitud ?? this.latitud,
    longitud: longitud ?? this.longitud,
    lugar: lugar ?? this.lugar,
  );
  RegistroMeteo copyWithCompanion(MeteoCacheCompanion data) {
    return RegistroMeteo(
      clave: data.clave.present ? data.clave.value : this.clave,
      datos: data.datos.present ? data.datos.value : this.datos,
      actualizado: data.actualizado.present
          ? data.actualizado.value
          : this.actualizado,
      latitud: data.latitud.present ? data.latitud.value : this.latitud,
      longitud: data.longitud.present ? data.longitud.value : this.longitud,
      lugar: data.lugar.present ? data.lugar.value : this.lugar,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistroMeteo(')
          ..write('clave: $clave, ')
          ..write('datos: $datos, ')
          ..write('actualizado: $actualizado, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('lugar: $lugar')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(clave, datos, actualizado, latitud, longitud, lugar);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistroMeteo &&
          other.clave == this.clave &&
          other.datos == this.datos &&
          other.actualizado == this.actualizado &&
          other.latitud == this.latitud &&
          other.longitud == this.longitud &&
          other.lugar == this.lugar);
}

class MeteoCacheCompanion extends UpdateCompanion<RegistroMeteo> {
  final Value<String> clave;
  final Value<String> datos;
  final Value<DateTime> actualizado;
  final Value<double> latitud;
  final Value<double> longitud;
  final Value<String> lugar;
  final Value<int> rowid;
  const MeteoCacheCompanion({
    this.clave = const Value.absent(),
    this.datos = const Value.absent(),
    this.actualizado = const Value.absent(),
    this.latitud = const Value.absent(),
    this.longitud = const Value.absent(),
    this.lugar = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeteoCacheCompanion.insert({
    required String clave,
    required String datos,
    required DateTime actualizado,
    required double latitud,
    required double longitud,
    required String lugar,
    this.rowid = const Value.absent(),
  }) : clave = Value(clave),
       datos = Value(datos),
       actualizado = Value(actualizado),
       latitud = Value(latitud),
       longitud = Value(longitud),
       lugar = Value(lugar);
  static Insertable<RegistroMeteo> custom({
    Expression<String>? clave,
    Expression<String>? datos,
    Expression<DateTime>? actualizado,
    Expression<double>? latitud,
    Expression<double>? longitud,
    Expression<String>? lugar,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (clave != null) 'clave': clave,
      if (datos != null) 'datos': datos,
      if (actualizado != null) 'actualizado': actualizado,
      if (latitud != null) 'latitud': latitud,
      if (longitud != null) 'longitud': longitud,
      if (lugar != null) 'lugar': lugar,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeteoCacheCompanion copyWith({
    Value<String>? clave,
    Value<String>? datos,
    Value<DateTime>? actualizado,
    Value<double>? latitud,
    Value<double>? longitud,
    Value<String>? lugar,
    Value<int>? rowid,
  }) {
    return MeteoCacheCompanion(
      clave: clave ?? this.clave,
      datos: datos ?? this.datos,
      actualizado: actualizado ?? this.actualizado,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      lugar: lugar ?? this.lugar,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (clave.present) {
      map['clave'] = Variable<String>(clave.value);
    }
    if (datos.present) {
      map['datos'] = Variable<String>(datos.value);
    }
    if (actualizado.present) {
      map['actualizado'] = Variable<DateTime>(actualizado.value);
    }
    if (latitud.present) {
      map['latitud'] = Variable<double>(latitud.value);
    }
    if (longitud.present) {
      map['longitud'] = Variable<double>(longitud.value);
    }
    if (lugar.present) {
      map['lugar'] = Variable<String>(lugar.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeteoCacheCompanion(')
          ..write('clave: $clave, ')
          ..write('datos: $datos, ')
          ..write('actualizado: $actualizado, ')
          ..write('latitud: $latitud, ')
          ..write('longitud: $longitud, ')
          ..write('lugar: $lugar, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ValoracionesTable extends Valoraciones
    with TableInfo<$ValoracionesTable, Valoracion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ValoracionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _propietarioIdMeta = const VerificationMeta(
    'propietarioId',
  );
  @override
  late final GeneratedColumn<int> propietarioId = GeneratedColumn<int>(
    'propietario_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaMeta = const VerificationMeta('fecha');
  @override
  late final GeneratedColumn<DateTime> fecha = GeneratedColumn<DateTime>(
    'fecha',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _idsPrendasMeta = const VerificationMeta(
    'idsPrendas',
  );
  @override
  late final GeneratedColumn<String> idsPrendas = GeneratedColumn<String>(
    'ids_prendas',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ValoracionOutfit, int>
  valoracion = GeneratedColumn<int>(
    'valoracion',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  ).withConverter<ValoracionOutfit>($ValoracionesTable.$convertervaloracion);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    propietarioId,
    fecha,
    idsPrendas,
    valoracion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'valoraciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Valoracion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('propietario_id')) {
      context.handle(
        _propietarioIdMeta,
        propietarioId.isAcceptableOrUnknown(
          data['propietario_id']!,
          _propietarioIdMeta,
        ),
      );
    }
    if (data.containsKey('fecha')) {
      context.handle(
        _fechaMeta,
        fecha.isAcceptableOrUnknown(data['fecha']!, _fechaMeta),
      );
    } else if (isInserting) {
      context.missing(_fechaMeta);
    }
    if (data.containsKey('ids_prendas')) {
      context.handle(
        _idsPrendasMeta,
        idsPrendas.isAcceptableOrUnknown(data['ids_prendas']!, _idsPrendasMeta),
      );
    } else if (isInserting) {
      context.missing(_idsPrendasMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Valoracion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Valoracion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      propietarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}propietario_id'],
      ),
      fecha: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha'],
      )!,
      idsPrendas: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ids_prendas'],
      )!,
      valoracion: $ValoracionesTable.$convertervaloracion.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}valoracion'],
        )!,
      ),
    );
  }

  @override
  $ValoracionesTable createAlias(String alias) {
    return $ValoracionesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ValoracionOutfit, int, int> $convertervaloracion =
      const EnumIndexConverter<ValoracionOutfit>(ValoracionOutfit.values);
}

class Valoracion extends DataClass implements Insertable<Valoracion> {
  final int id;
  final int? propietarioId;
  final DateTime fecha;
  final String idsPrendas;
  final ValoracionOutfit valoracion;
  const Valoracion({
    required this.id,
    this.propietarioId,
    required this.fecha,
    required this.idsPrendas,
    required this.valoracion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || propietarioId != null) {
      map['propietario_id'] = Variable<int>(propietarioId);
    }
    map['fecha'] = Variable<DateTime>(fecha);
    map['ids_prendas'] = Variable<String>(idsPrendas);
    {
      map['valoracion'] = Variable<int>(
        $ValoracionesTable.$convertervaloracion.toSql(valoracion),
      );
    }
    return map;
  }

  ValoracionesCompanion toCompanion(bool nullToAbsent) {
    return ValoracionesCompanion(
      id: Value(id),
      propietarioId: propietarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(propietarioId),
      fecha: Value(fecha),
      idsPrendas: Value(idsPrendas),
      valoracion: Value(valoracion),
    );
  }

  factory Valoracion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Valoracion(
      id: serializer.fromJson<int>(json['id']),
      propietarioId: serializer.fromJson<int?>(json['propietarioId']),
      fecha: serializer.fromJson<DateTime>(json['fecha']),
      idsPrendas: serializer.fromJson<String>(json['idsPrendas']),
      valoracion: $ValoracionesTable.$convertervaloracion.fromJson(
        serializer.fromJson<int>(json['valoracion']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'propietarioId': serializer.toJson<int?>(propietarioId),
      'fecha': serializer.toJson<DateTime>(fecha),
      'idsPrendas': serializer.toJson<String>(idsPrendas),
      'valoracion': serializer.toJson<int>(
        $ValoracionesTable.$convertervaloracion.toJson(valoracion),
      ),
    };
  }

  Valoracion copyWith({
    int? id,
    Value<int?> propietarioId = const Value.absent(),
    DateTime? fecha,
    String? idsPrendas,
    ValoracionOutfit? valoracion,
  }) => Valoracion(
    id: id ?? this.id,
    propietarioId: propietarioId.present
        ? propietarioId.value
        : this.propietarioId,
    fecha: fecha ?? this.fecha,
    idsPrendas: idsPrendas ?? this.idsPrendas,
    valoracion: valoracion ?? this.valoracion,
  );
  Valoracion copyWithCompanion(ValoracionesCompanion data) {
    return Valoracion(
      id: data.id.present ? data.id.value : this.id,
      propietarioId: data.propietarioId.present
          ? data.propietarioId.value
          : this.propietarioId,
      fecha: data.fecha.present ? data.fecha.value : this.fecha,
      idsPrendas: data.idsPrendas.present
          ? data.idsPrendas.value
          : this.idsPrendas,
      valoracion: data.valoracion.present
          ? data.valoracion.value
          : this.valoracion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Valoracion(')
          ..write('id: $id, ')
          ..write('propietarioId: $propietarioId, ')
          ..write('fecha: $fecha, ')
          ..write('idsPrendas: $idsPrendas, ')
          ..write('valoracion: $valoracion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, propietarioId, fecha, idsPrendas, valoracion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Valoracion &&
          other.id == this.id &&
          other.propietarioId == this.propietarioId &&
          other.fecha == this.fecha &&
          other.idsPrendas == this.idsPrendas &&
          other.valoracion == this.valoracion);
}

class ValoracionesCompanion extends UpdateCompanion<Valoracion> {
  final Value<int> id;
  final Value<int?> propietarioId;
  final Value<DateTime> fecha;
  final Value<String> idsPrendas;
  final Value<ValoracionOutfit> valoracion;
  const ValoracionesCompanion({
    this.id = const Value.absent(),
    this.propietarioId = const Value.absent(),
    this.fecha = const Value.absent(),
    this.idsPrendas = const Value.absent(),
    this.valoracion = const Value.absent(),
  });
  ValoracionesCompanion.insert({
    this.id = const Value.absent(),
    this.propietarioId = const Value.absent(),
    required DateTime fecha,
    required String idsPrendas,
    required ValoracionOutfit valoracion,
  }) : fecha = Value(fecha),
       idsPrendas = Value(idsPrendas),
       valoracion = Value(valoracion);
  static Insertable<Valoracion> custom({
    Expression<int>? id,
    Expression<int>? propietarioId,
    Expression<DateTime>? fecha,
    Expression<String>? idsPrendas,
    Expression<int>? valoracion,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (propietarioId != null) 'propietario_id': propietarioId,
      if (fecha != null) 'fecha': fecha,
      if (idsPrendas != null) 'ids_prendas': idsPrendas,
      if (valoracion != null) 'valoracion': valoracion,
    });
  }

  ValoracionesCompanion copyWith({
    Value<int>? id,
    Value<int?>? propietarioId,
    Value<DateTime>? fecha,
    Value<String>? idsPrendas,
    Value<ValoracionOutfit>? valoracion,
  }) {
    return ValoracionesCompanion(
      id: id ?? this.id,
      propietarioId: propietarioId ?? this.propietarioId,
      fecha: fecha ?? this.fecha,
      idsPrendas: idsPrendas ?? this.idsPrendas,
      valoracion: valoracion ?? this.valoracion,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (propietarioId.present) {
      map['propietario_id'] = Variable<int>(propietarioId.value);
    }
    if (fecha.present) {
      map['fecha'] = Variable<DateTime>(fecha.value);
    }
    if (idsPrendas.present) {
      map['ids_prendas'] = Variable<String>(idsPrendas.value);
    }
    if (valoracion.present) {
      map['valoracion'] = Variable<int>(
        $ValoracionesTable.$convertervaloracion.toSql(valoracion.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ValoracionesCompanion(')
          ..write('id: $id, ')
          ..write('propietarioId: $propietarioId, ')
          ..write('fecha: $fecha, ')
          ..write('idsPrendas: $idsPrendas, ')
          ..write('valoracion: $valoracion')
          ..write(')'))
        .toString();
  }
}

class $AvataresTable extends Avatares with TableInfo<$AvataresTable, Avatar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvataresTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _alturaCmMeta = const VerificationMeta(
    'alturaCm',
  );
  @override
  late final GeneratedColumn<double> alturaCm = GeneratedColumn<double>(
    'altura_cm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pechoCmMeta = const VerificationMeta(
    'pechoCm',
  );
  @override
  late final GeneratedColumn<double> pechoCm = GeneratedColumn<double>(
    'pecho_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cinturaCmMeta = const VerificationMeta(
    'cinturaCm',
  );
  @override
  late final GeneratedColumn<double> cinturaCm = GeneratedColumn<double>(
    'cintura_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caderaCmMeta = const VerificationMeta(
    'caderaCm',
  );
  @override
  late final GeneratedColumn<double> caderaCm = GeneratedColumn<double>(
    'cadera_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hombrosCmMeta = const VerificationMeta(
    'hombrosCm',
  );
  @override
  late final GeneratedColumn<double> hombrosCm = GeneratedColumn<double>(
    'hombros_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mangaCmMeta = const VerificationMeta(
    'mangaCm',
  );
  @override
  late final GeneratedColumn<double> mangaCm = GeneratedColumn<double>(
    'manga_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _piernaCmMeta = const VerificationMeta(
    'piernaCm',
  );
  @override
  late final GeneratedColumn<double> piernaCm = GeneratedColumn<double>(
    'pierna_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _origenesMeta = const VerificationMeta(
    'origenes',
  );
  @override
  late final GeneratedColumn<String> origenes = GeneratedColumn<String>(
    'origenes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _consentimientoMeta = const VerificationMeta(
    'consentimiento',
  );
  @override
  late final GeneratedColumn<bool> consentimiento = GeneratedColumn<bool>(
    'consentimiento',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("consentimiento" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creadoMeta = const VerificationMeta('creado');
  @override
  late final GeneratedColumn<DateTime> creado = GeneratedColumn<DateTime>(
    'creado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _actualizadoMeta = const VerificationMeta(
    'actualizado',
  );
  @override
  late final GeneratedColumn<DateTime> actualizado = GeneratedColumn<DateTime>(
    'actualizado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    alturaCm,
    pechoCm,
    cinturaCm,
    caderaCm,
    hombrosCm,
    mangaCm,
    piernaCm,
    origenes,
    consentimiento,
    creado,
    actualizado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'avatares';
  @override
  VerificationContext validateIntegrity(
    Insertable<Avatar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('altura_cm')) {
      context.handle(
        _alturaCmMeta,
        alturaCm.isAcceptableOrUnknown(data['altura_cm']!, _alturaCmMeta),
      );
    } else if (isInserting) {
      context.missing(_alturaCmMeta);
    }
    if (data.containsKey('pecho_cm')) {
      context.handle(
        _pechoCmMeta,
        pechoCm.isAcceptableOrUnknown(data['pecho_cm']!, _pechoCmMeta),
      );
    }
    if (data.containsKey('cintura_cm')) {
      context.handle(
        _cinturaCmMeta,
        cinturaCm.isAcceptableOrUnknown(data['cintura_cm']!, _cinturaCmMeta),
      );
    }
    if (data.containsKey('cadera_cm')) {
      context.handle(
        _caderaCmMeta,
        caderaCm.isAcceptableOrUnknown(data['cadera_cm']!, _caderaCmMeta),
      );
    }
    if (data.containsKey('hombros_cm')) {
      context.handle(
        _hombrosCmMeta,
        hombrosCm.isAcceptableOrUnknown(data['hombros_cm']!, _hombrosCmMeta),
      );
    }
    if (data.containsKey('manga_cm')) {
      context.handle(
        _mangaCmMeta,
        mangaCm.isAcceptableOrUnknown(data['manga_cm']!, _mangaCmMeta),
      );
    }
    if (data.containsKey('pierna_cm')) {
      context.handle(
        _piernaCmMeta,
        piernaCm.isAcceptableOrUnknown(data['pierna_cm']!, _piernaCmMeta),
      );
    }
    if (data.containsKey('origenes')) {
      context.handle(
        _origenesMeta,
        origenes.isAcceptableOrUnknown(data['origenes']!, _origenesMeta),
      );
    }
    if (data.containsKey('consentimiento')) {
      context.handle(
        _consentimientoMeta,
        consentimiento.isAcceptableOrUnknown(
          data['consentimiento']!,
          _consentimientoMeta,
        ),
      );
    }
    if (data.containsKey('creado')) {
      context.handle(
        _creadoMeta,
        creado.isAcceptableOrUnknown(data['creado']!, _creadoMeta),
      );
    }
    if (data.containsKey('actualizado')) {
      context.handle(
        _actualizadoMeta,
        actualizado.isAcceptableOrUnknown(
          data['actualizado']!,
          _actualizadoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Avatar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Avatar(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      alturaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altura_cm'],
      )!,
      pechoCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pecho_cm'],
      ),
      cinturaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cintura_cm'],
      ),
      caderaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cadera_cm'],
      ),
      hombrosCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}hombros_cm'],
      ),
      mangaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}manga_cm'],
      ),
      piernaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pierna_cm'],
      ),
      origenes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origenes'],
      )!,
      consentimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}consentimiento'],
      )!,
      creado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado'],
      )!,
      actualizado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado'],
      )!,
    );
  }

  @override
  $AvataresTable createAlias(String alias) {
    return $AvataresTable(attachedDatabase, alias);
  }
}

class Avatar extends DataClass implements Insertable<Avatar> {
  final int id;

  /// Altura en cm (dato que el usuario conoce con precisión).
  final double alturaCm;
  final double? pechoCm;
  final double? cinturaCm;
  final double? caderaCm;
  final double? hombrosCm;
  final double? mangaCm;
  final double? piernaCm;

  /// Orígenes por campo: CSV de pares campo:valorDeOrigenMedida
  /// (0 usuario, 1 estimada, 2 inferida) para mostrar la confianza real.
  final String origenes;

  /// Consentimiento explícito para tratar estos datos corporales.
  final bool consentimiento;
  final DateTime creado;
  final DateTime actualizado;
  const Avatar({
    required this.id,
    required this.alturaCm,
    this.pechoCm,
    this.cinturaCm,
    this.caderaCm,
    this.hombrosCm,
    this.mangaCm,
    this.piernaCm,
    required this.origenes,
    required this.consentimiento,
    required this.creado,
    required this.actualizado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['altura_cm'] = Variable<double>(alturaCm);
    if (!nullToAbsent || pechoCm != null) {
      map['pecho_cm'] = Variable<double>(pechoCm);
    }
    if (!nullToAbsent || cinturaCm != null) {
      map['cintura_cm'] = Variable<double>(cinturaCm);
    }
    if (!nullToAbsent || caderaCm != null) {
      map['cadera_cm'] = Variable<double>(caderaCm);
    }
    if (!nullToAbsent || hombrosCm != null) {
      map['hombros_cm'] = Variable<double>(hombrosCm);
    }
    if (!nullToAbsent || mangaCm != null) {
      map['manga_cm'] = Variable<double>(mangaCm);
    }
    if (!nullToAbsent || piernaCm != null) {
      map['pierna_cm'] = Variable<double>(piernaCm);
    }
    map['origenes'] = Variable<String>(origenes);
    map['consentimiento'] = Variable<bool>(consentimiento);
    map['creado'] = Variable<DateTime>(creado);
    map['actualizado'] = Variable<DateTime>(actualizado);
    return map;
  }

  AvataresCompanion toCompanion(bool nullToAbsent) {
    return AvataresCompanion(
      id: Value(id),
      alturaCm: Value(alturaCm),
      pechoCm: pechoCm == null && nullToAbsent
          ? const Value.absent()
          : Value(pechoCm),
      cinturaCm: cinturaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(cinturaCm),
      caderaCm: caderaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(caderaCm),
      hombrosCm: hombrosCm == null && nullToAbsent
          ? const Value.absent()
          : Value(hombrosCm),
      mangaCm: mangaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(mangaCm),
      piernaCm: piernaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(piernaCm),
      origenes: Value(origenes),
      consentimiento: Value(consentimiento),
      creado: Value(creado),
      actualizado: Value(actualizado),
    );
  }

  factory Avatar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Avatar(
      id: serializer.fromJson<int>(json['id']),
      alturaCm: serializer.fromJson<double>(json['alturaCm']),
      pechoCm: serializer.fromJson<double?>(json['pechoCm']),
      cinturaCm: serializer.fromJson<double?>(json['cinturaCm']),
      caderaCm: serializer.fromJson<double?>(json['caderaCm']),
      hombrosCm: serializer.fromJson<double?>(json['hombrosCm']),
      mangaCm: serializer.fromJson<double?>(json['mangaCm']),
      piernaCm: serializer.fromJson<double?>(json['piernaCm']),
      origenes: serializer.fromJson<String>(json['origenes']),
      consentimiento: serializer.fromJson<bool>(json['consentimiento']),
      creado: serializer.fromJson<DateTime>(json['creado']),
      actualizado: serializer.fromJson<DateTime>(json['actualizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'alturaCm': serializer.toJson<double>(alturaCm),
      'pechoCm': serializer.toJson<double?>(pechoCm),
      'cinturaCm': serializer.toJson<double?>(cinturaCm),
      'caderaCm': serializer.toJson<double?>(caderaCm),
      'hombrosCm': serializer.toJson<double?>(hombrosCm),
      'mangaCm': serializer.toJson<double?>(mangaCm),
      'piernaCm': serializer.toJson<double?>(piernaCm),
      'origenes': serializer.toJson<String>(origenes),
      'consentimiento': serializer.toJson<bool>(consentimiento),
      'creado': serializer.toJson<DateTime>(creado),
      'actualizado': serializer.toJson<DateTime>(actualizado),
    };
  }

  Avatar copyWith({
    int? id,
    double? alturaCm,
    Value<double?> pechoCm = const Value.absent(),
    Value<double?> cinturaCm = const Value.absent(),
    Value<double?> caderaCm = const Value.absent(),
    Value<double?> hombrosCm = const Value.absent(),
    Value<double?> mangaCm = const Value.absent(),
    Value<double?> piernaCm = const Value.absent(),
    String? origenes,
    bool? consentimiento,
    DateTime? creado,
    DateTime? actualizado,
  }) => Avatar(
    id: id ?? this.id,
    alturaCm: alturaCm ?? this.alturaCm,
    pechoCm: pechoCm.present ? pechoCm.value : this.pechoCm,
    cinturaCm: cinturaCm.present ? cinturaCm.value : this.cinturaCm,
    caderaCm: caderaCm.present ? caderaCm.value : this.caderaCm,
    hombrosCm: hombrosCm.present ? hombrosCm.value : this.hombrosCm,
    mangaCm: mangaCm.present ? mangaCm.value : this.mangaCm,
    piernaCm: piernaCm.present ? piernaCm.value : this.piernaCm,
    origenes: origenes ?? this.origenes,
    consentimiento: consentimiento ?? this.consentimiento,
    creado: creado ?? this.creado,
    actualizado: actualizado ?? this.actualizado,
  );
  Avatar copyWithCompanion(AvataresCompanion data) {
    return Avatar(
      id: data.id.present ? data.id.value : this.id,
      alturaCm: data.alturaCm.present ? data.alturaCm.value : this.alturaCm,
      pechoCm: data.pechoCm.present ? data.pechoCm.value : this.pechoCm,
      cinturaCm: data.cinturaCm.present ? data.cinturaCm.value : this.cinturaCm,
      caderaCm: data.caderaCm.present ? data.caderaCm.value : this.caderaCm,
      hombrosCm: data.hombrosCm.present ? data.hombrosCm.value : this.hombrosCm,
      mangaCm: data.mangaCm.present ? data.mangaCm.value : this.mangaCm,
      piernaCm: data.piernaCm.present ? data.piernaCm.value : this.piernaCm,
      origenes: data.origenes.present ? data.origenes.value : this.origenes,
      consentimiento: data.consentimiento.present
          ? data.consentimiento.value
          : this.consentimiento,
      creado: data.creado.present ? data.creado.value : this.creado,
      actualizado: data.actualizado.present
          ? data.actualizado.value
          : this.actualizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Avatar(')
          ..write('id: $id, ')
          ..write('alturaCm: $alturaCm, ')
          ..write('pechoCm: $pechoCm, ')
          ..write('cinturaCm: $cinturaCm, ')
          ..write('caderaCm: $caderaCm, ')
          ..write('hombrosCm: $hombrosCm, ')
          ..write('mangaCm: $mangaCm, ')
          ..write('piernaCm: $piernaCm, ')
          ..write('origenes: $origenes, ')
          ..write('consentimiento: $consentimiento, ')
          ..write('creado: $creado, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    alturaCm,
    pechoCm,
    cinturaCm,
    caderaCm,
    hombrosCm,
    mangaCm,
    piernaCm,
    origenes,
    consentimiento,
    creado,
    actualizado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Avatar &&
          other.id == this.id &&
          other.alturaCm == this.alturaCm &&
          other.pechoCm == this.pechoCm &&
          other.cinturaCm == this.cinturaCm &&
          other.caderaCm == this.caderaCm &&
          other.hombrosCm == this.hombrosCm &&
          other.mangaCm == this.mangaCm &&
          other.piernaCm == this.piernaCm &&
          other.origenes == this.origenes &&
          other.consentimiento == this.consentimiento &&
          other.creado == this.creado &&
          other.actualizado == this.actualizado);
}

class AvataresCompanion extends UpdateCompanion<Avatar> {
  final Value<int> id;
  final Value<double> alturaCm;
  final Value<double?> pechoCm;
  final Value<double?> cinturaCm;
  final Value<double?> caderaCm;
  final Value<double?> hombrosCm;
  final Value<double?> mangaCm;
  final Value<double?> piernaCm;
  final Value<String> origenes;
  final Value<bool> consentimiento;
  final Value<DateTime> creado;
  final Value<DateTime> actualizado;
  const AvataresCompanion({
    this.id = const Value.absent(),
    this.alturaCm = const Value.absent(),
    this.pechoCm = const Value.absent(),
    this.cinturaCm = const Value.absent(),
    this.caderaCm = const Value.absent(),
    this.hombrosCm = const Value.absent(),
    this.mangaCm = const Value.absent(),
    this.piernaCm = const Value.absent(),
    this.origenes = const Value.absent(),
    this.consentimiento = const Value.absent(),
    this.creado = const Value.absent(),
    this.actualizado = const Value.absent(),
  });
  AvataresCompanion.insert({
    this.id = const Value.absent(),
    required double alturaCm,
    this.pechoCm = const Value.absent(),
    this.cinturaCm = const Value.absent(),
    this.caderaCm = const Value.absent(),
    this.hombrosCm = const Value.absent(),
    this.mangaCm = const Value.absent(),
    this.piernaCm = const Value.absent(),
    this.origenes = const Value.absent(),
    this.consentimiento = const Value.absent(),
    this.creado = const Value.absent(),
    this.actualizado = const Value.absent(),
  }) : alturaCm = Value(alturaCm);
  static Insertable<Avatar> custom({
    Expression<int>? id,
    Expression<double>? alturaCm,
    Expression<double>? pechoCm,
    Expression<double>? cinturaCm,
    Expression<double>? caderaCm,
    Expression<double>? hombrosCm,
    Expression<double>? mangaCm,
    Expression<double>? piernaCm,
    Expression<String>? origenes,
    Expression<bool>? consentimiento,
    Expression<DateTime>? creado,
    Expression<DateTime>? actualizado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (alturaCm != null) 'altura_cm': alturaCm,
      if (pechoCm != null) 'pecho_cm': pechoCm,
      if (cinturaCm != null) 'cintura_cm': cinturaCm,
      if (caderaCm != null) 'cadera_cm': caderaCm,
      if (hombrosCm != null) 'hombros_cm': hombrosCm,
      if (mangaCm != null) 'manga_cm': mangaCm,
      if (piernaCm != null) 'pierna_cm': piernaCm,
      if (origenes != null) 'origenes': origenes,
      if (consentimiento != null) 'consentimiento': consentimiento,
      if (creado != null) 'creado': creado,
      if (actualizado != null) 'actualizado': actualizado,
    });
  }

  AvataresCompanion copyWith({
    Value<int>? id,
    Value<double>? alturaCm,
    Value<double?>? pechoCm,
    Value<double?>? cinturaCm,
    Value<double?>? caderaCm,
    Value<double?>? hombrosCm,
    Value<double?>? mangaCm,
    Value<double?>? piernaCm,
    Value<String>? origenes,
    Value<bool>? consentimiento,
    Value<DateTime>? creado,
    Value<DateTime>? actualizado,
  }) {
    return AvataresCompanion(
      id: id ?? this.id,
      alturaCm: alturaCm ?? this.alturaCm,
      pechoCm: pechoCm ?? this.pechoCm,
      cinturaCm: cinturaCm ?? this.cinturaCm,
      caderaCm: caderaCm ?? this.caderaCm,
      hombrosCm: hombrosCm ?? this.hombrosCm,
      mangaCm: mangaCm ?? this.mangaCm,
      piernaCm: piernaCm ?? this.piernaCm,
      origenes: origenes ?? this.origenes,
      consentimiento: consentimiento ?? this.consentimiento,
      creado: creado ?? this.creado,
      actualizado: actualizado ?? this.actualizado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (alturaCm.present) {
      map['altura_cm'] = Variable<double>(alturaCm.value);
    }
    if (pechoCm.present) {
      map['pecho_cm'] = Variable<double>(pechoCm.value);
    }
    if (cinturaCm.present) {
      map['cintura_cm'] = Variable<double>(cinturaCm.value);
    }
    if (caderaCm.present) {
      map['cadera_cm'] = Variable<double>(caderaCm.value);
    }
    if (hombrosCm.present) {
      map['hombros_cm'] = Variable<double>(hombrosCm.value);
    }
    if (mangaCm.present) {
      map['manga_cm'] = Variable<double>(mangaCm.value);
    }
    if (piernaCm.present) {
      map['pierna_cm'] = Variable<double>(piernaCm.value);
    }
    if (origenes.present) {
      map['origenes'] = Variable<String>(origenes.value);
    }
    if (consentimiento.present) {
      map['consentimiento'] = Variable<bool>(consentimiento.value);
    }
    if (creado.present) {
      map['creado'] = Variable<DateTime>(creado.value);
    }
    if (actualizado.present) {
      map['actualizado'] = Variable<DateTime>(actualizado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AvataresCompanion(')
          ..write('id: $id, ')
          ..write('alturaCm: $alturaCm, ')
          ..write('pechoCm: $pechoCm, ')
          ..write('cinturaCm: $cinturaCm, ')
          ..write('caderaCm: $caderaCm, ')
          ..write('hombrosCm: $hombrosCm, ')
          ..write('mangaCm: $mangaCm, ')
          ..write('piernaCm: $piernaCm, ')
          ..write('origenes: $origenes, ')
          ..write('consentimiento: $consentimiento, ')
          ..write('creado: $creado, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }
}

class $AvatarFotosTable extends AvatarFotos
    with TableInfo<$AvatarFotosTable, AvatarFoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AvatarFotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _anguloMeta = const VerificationMeta('angulo');
  @override
  late final GeneratedColumn<String> angulo = GeneratedColumn<String>(
    'angulo',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 1,
      maxTextLength: 20,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _poseJsonMeta = const VerificationMeta(
    'poseJson',
  );
  @override
  late final GeneratedColumn<String> poseJson = GeneratedColumn<String>(
    'pose_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _creadoMeta = const VerificationMeta('creado');
  @override
  late final GeneratedColumn<DateTime> creado = GeneratedColumn<DateTime>(
    'creado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    angulo,
    fotoPath,
    poseJson,
    creado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'avatar_fotos';
  @override
  VerificationContext validateIntegrity(
    Insertable<AvatarFoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('angulo')) {
      context.handle(
        _anguloMeta,
        angulo.isAcceptableOrUnknown(data['angulo']!, _anguloMeta),
      );
    } else if (isInserting) {
      context.missing(_anguloMeta);
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_fotoPathMeta);
    }
    if (data.containsKey('pose_json')) {
      context.handle(
        _poseJsonMeta,
        poseJson.isAcceptableOrUnknown(data['pose_json']!, _poseJsonMeta),
      );
    }
    if (data.containsKey('creado')) {
      context.handle(
        _creadoMeta,
        creado.isAcceptableOrUnknown(data['creado']!, _creadoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AvatarFoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AvatarFoto(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      angulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}angulo'],
      )!,
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      )!,
      poseJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pose_json'],
      ),
      creado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado'],
      )!,
    );
  }

  @override
  $AvatarFotosTable createAlias(String alias) {
    return $AvatarFotosTable(attachedDatabase, alias);
  }
}

class AvatarFoto extends DataClass implements Insertable<AvatarFoto> {
  final int id;

  /// Ángulo: 'frontal', 'lateral' o 'espalda'.
  final String angulo;

  /// Ruta del JPEG optimizado en la carpeta `avatar/` del dispositivo.
  final String fotoPath;

  /// Pose normalizada (JSON) o null si no se pudo estimar.
  final String? poseJson;
  final DateTime creado;
  const AvatarFoto({
    required this.id,
    required this.angulo,
    required this.fotoPath,
    this.poseJson,
    required this.creado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['angulo'] = Variable<String>(angulo);
    map['foto_path'] = Variable<String>(fotoPath);
    if (!nullToAbsent || poseJson != null) {
      map['pose_json'] = Variable<String>(poseJson);
    }
    map['creado'] = Variable<DateTime>(creado);
    return map;
  }

  AvatarFotosCompanion toCompanion(bool nullToAbsent) {
    return AvatarFotosCompanion(
      id: Value(id),
      angulo: Value(angulo),
      fotoPath: Value(fotoPath),
      poseJson: poseJson == null && nullToAbsent
          ? const Value.absent()
          : Value(poseJson),
      creado: Value(creado),
    );
  }

  factory AvatarFoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AvatarFoto(
      id: serializer.fromJson<int>(json['id']),
      angulo: serializer.fromJson<String>(json['angulo']),
      fotoPath: serializer.fromJson<String>(json['fotoPath']),
      poseJson: serializer.fromJson<String?>(json['poseJson']),
      creado: serializer.fromJson<DateTime>(json['creado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'angulo': serializer.toJson<String>(angulo),
      'fotoPath': serializer.toJson<String>(fotoPath),
      'poseJson': serializer.toJson<String?>(poseJson),
      'creado': serializer.toJson<DateTime>(creado),
    };
  }

  AvatarFoto copyWith({
    int? id,
    String? angulo,
    String? fotoPath,
    Value<String?> poseJson = const Value.absent(),
    DateTime? creado,
  }) => AvatarFoto(
    id: id ?? this.id,
    angulo: angulo ?? this.angulo,
    fotoPath: fotoPath ?? this.fotoPath,
    poseJson: poseJson.present ? poseJson.value : this.poseJson,
    creado: creado ?? this.creado,
  );
  AvatarFoto copyWithCompanion(AvatarFotosCompanion data) {
    return AvatarFoto(
      id: data.id.present ? data.id.value : this.id,
      angulo: data.angulo.present ? data.angulo.value : this.angulo,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      poseJson: data.poseJson.present ? data.poseJson.value : this.poseJson,
      creado: data.creado.present ? data.creado.value : this.creado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AvatarFoto(')
          ..write('id: $id, ')
          ..write('angulo: $angulo, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('poseJson: $poseJson, ')
          ..write('creado: $creado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, angulo, fotoPath, poseJson, creado);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AvatarFoto &&
          other.id == this.id &&
          other.angulo == this.angulo &&
          other.fotoPath == this.fotoPath &&
          other.poseJson == this.poseJson &&
          other.creado == this.creado);
}

class AvatarFotosCompanion extends UpdateCompanion<AvatarFoto> {
  final Value<int> id;
  final Value<String> angulo;
  final Value<String> fotoPath;
  final Value<String?> poseJson;
  final Value<DateTime> creado;
  const AvatarFotosCompanion({
    this.id = const Value.absent(),
    this.angulo = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.poseJson = const Value.absent(),
    this.creado = const Value.absent(),
  });
  AvatarFotosCompanion.insert({
    this.id = const Value.absent(),
    required String angulo,
    required String fotoPath,
    this.poseJson = const Value.absent(),
    this.creado = const Value.absent(),
  }) : angulo = Value(angulo),
       fotoPath = Value(fotoPath);
  static Insertable<AvatarFoto> custom({
    Expression<int>? id,
    Expression<String>? angulo,
    Expression<String>? fotoPath,
    Expression<String>? poseJson,
    Expression<DateTime>? creado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (angulo != null) 'angulo': angulo,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (poseJson != null) 'pose_json': poseJson,
      if (creado != null) 'creado': creado,
    });
  }

  AvatarFotosCompanion copyWith({
    Value<int>? id,
    Value<String>? angulo,
    Value<String>? fotoPath,
    Value<String?>? poseJson,
    Value<DateTime>? creado,
  }) {
    return AvatarFotosCompanion(
      id: id ?? this.id,
      angulo: angulo ?? this.angulo,
      fotoPath: fotoPath ?? this.fotoPath,
      poseJson: poseJson ?? this.poseJson,
      creado: creado ?? this.creado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (angulo.present) {
      map['angulo'] = Variable<String>(angulo.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (poseJson.present) {
      map['pose_json'] = Variable<String>(poseJson.value);
    }
    if (creado.present) {
      map['creado'] = Variable<DateTime>(creado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AvatarFotosCompanion(')
          ..write('id: $id, ')
          ..write('angulo: $angulo, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('poseJson: $poseJson, ')
          ..write('creado: $creado')
          ..write(')'))
        .toString();
  }
}

class $UsuariosTable extends Usuarios with TableInfo<$UsuariosTable, Usuario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsuariosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordSaltMeta = const VerificationMeta(
    'passwordSalt',
  );
  @override
  late final GeneratedColumn<String> passwordSalt = GeneratedColumn<String>(
    'password_salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordIteracionesMeta =
      const VerificationMeta('passwordIteraciones');
  @override
  late final GeneratedColumn<int> passwordIteraciones = GeneratedColumn<int>(
    'password_iteraciones',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(120000),
  );
  static const VerificationMeta _recoveryHashMeta = const VerificationMeta(
    'recoveryHash',
  );
  @override
  late final GeneratedColumn<String> recoveryHash = GeneratedColumn<String>(
    'recovery_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoverySaltMeta = const VerificationMeta(
    'recoverySalt',
  );
  @override
  late final GeneratedColumn<String> recoverySalt = GeneratedColumn<String>(
    'recovery_salt',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailVerificadoMeta = const VerificationMeta(
    'emailVerificado',
  );
  @override
  late final GeneratedColumn<bool> emailVerificado = GeneratedColumn<bool>(
    'email_verificado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("email_verificado" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _creadoMeta = const VerificationMeta('creado');
  @override
  late final GeneratedColumn<DateTime> creado = GeneratedColumn<DateTime>(
    'creado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _actualizadoMeta = const VerificationMeta(
    'actualizado',
  );
  @override
  late final GeneratedColumn<DateTime> actualizado = GeneratedColumn<DateTime>(
    'actualizado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    username,
    email,
    passwordHash,
    passwordSalt,
    passwordIteraciones,
    recoveryHash,
    recoverySalt,
    emailVerificado,
    creado,
    actualizado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usuarios';
  @override
  VerificationContext validateIntegrity(
    Insertable<Usuario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('password_salt')) {
      context.handle(
        _passwordSaltMeta,
        passwordSalt.isAcceptableOrUnknown(
          data['password_salt']!,
          _passwordSaltMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordSaltMeta);
    }
    if (data.containsKey('password_iteraciones')) {
      context.handle(
        _passwordIteracionesMeta,
        passwordIteraciones.isAcceptableOrUnknown(
          data['password_iteraciones']!,
          _passwordIteracionesMeta,
        ),
      );
    }
    if (data.containsKey('recovery_hash')) {
      context.handle(
        _recoveryHashMeta,
        recoveryHash.isAcceptableOrUnknown(
          data['recovery_hash']!,
          _recoveryHashMeta,
        ),
      );
    }
    if (data.containsKey('recovery_salt')) {
      context.handle(
        _recoverySaltMeta,
        recoverySalt.isAcceptableOrUnknown(
          data['recovery_salt']!,
          _recoverySaltMeta,
        ),
      );
    }
    if (data.containsKey('email_verificado')) {
      context.handle(
        _emailVerificadoMeta,
        emailVerificado.isAcceptableOrUnknown(
          data['email_verificado']!,
          _emailVerificadoMeta,
        ),
      );
    }
    if (data.containsKey('creado')) {
      context.handle(
        _creadoMeta,
        creado.isAcceptableOrUnknown(data['creado']!, _creadoMeta),
      );
    }
    if (data.containsKey('actualizado')) {
      context.handle(
        _actualizadoMeta,
        actualizado.isAcceptableOrUnknown(
          data['actualizado']!,
          _actualizadoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Usuario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Usuario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      passwordSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_salt'],
      )!,
      passwordIteraciones: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}password_iteraciones'],
      )!,
      recoveryHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery_hash'],
      ),
      recoverySalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recovery_salt'],
      ),
      emailVerificado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}email_verificado'],
      )!,
      creado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado'],
      )!,
      actualizado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado'],
      )!,
    );
  }

  @override
  $UsuariosTable createAlias(String alias) {
    return $UsuariosTable(attachedDatabase, alias);
  }
}

class Usuario extends DataClass implements Insertable<Usuario> {
  final int id;
  final String username;
  final String email;
  final String passwordHash;
  final String passwordSalt;
  final int passwordIteraciones;
  final String? recoveryHash;
  final String? recoverySalt;
  final bool emailVerificado;
  final DateTime creado;
  final DateTime actualizado;
  const Usuario({
    required this.id,
    required this.username,
    required this.email,
    required this.passwordHash,
    required this.passwordSalt,
    required this.passwordIteraciones,
    this.recoveryHash,
    this.recoverySalt,
    required this.emailVerificado,
    required this.creado,
    required this.actualizado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['username'] = Variable<String>(username);
    map['email'] = Variable<String>(email);
    map['password_hash'] = Variable<String>(passwordHash);
    map['password_salt'] = Variable<String>(passwordSalt);
    map['password_iteraciones'] = Variable<int>(passwordIteraciones);
    if (!nullToAbsent || recoveryHash != null) {
      map['recovery_hash'] = Variable<String>(recoveryHash);
    }
    if (!nullToAbsent || recoverySalt != null) {
      map['recovery_salt'] = Variable<String>(recoverySalt);
    }
    map['email_verificado'] = Variable<bool>(emailVerificado);
    map['creado'] = Variable<DateTime>(creado);
    map['actualizado'] = Variable<DateTime>(actualizado);
    return map;
  }

  UsuariosCompanion toCompanion(bool nullToAbsent) {
    return UsuariosCompanion(
      id: Value(id),
      username: Value(username),
      email: Value(email),
      passwordHash: Value(passwordHash),
      passwordSalt: Value(passwordSalt),
      passwordIteraciones: Value(passwordIteraciones),
      recoveryHash: recoveryHash == null && nullToAbsent
          ? const Value.absent()
          : Value(recoveryHash),
      recoverySalt: recoverySalt == null && nullToAbsent
          ? const Value.absent()
          : Value(recoverySalt),
      emailVerificado: Value(emailVerificado),
      creado: Value(creado),
      actualizado: Value(actualizado),
    );
  }

  factory Usuario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Usuario(
      id: serializer.fromJson<int>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      email: serializer.fromJson<String>(json['email']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      passwordSalt: serializer.fromJson<String>(json['passwordSalt']),
      passwordIteraciones: serializer.fromJson<int>(
        json['passwordIteraciones'],
      ),
      recoveryHash: serializer.fromJson<String?>(json['recoveryHash']),
      recoverySalt: serializer.fromJson<String?>(json['recoverySalt']),
      emailVerificado: serializer.fromJson<bool>(json['emailVerificado']),
      creado: serializer.fromJson<DateTime>(json['creado']),
      actualizado: serializer.fromJson<DateTime>(json['actualizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'username': serializer.toJson<String>(username),
      'email': serializer.toJson<String>(email),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'passwordSalt': serializer.toJson<String>(passwordSalt),
      'passwordIteraciones': serializer.toJson<int>(passwordIteraciones),
      'recoveryHash': serializer.toJson<String?>(recoveryHash),
      'recoverySalt': serializer.toJson<String?>(recoverySalt),
      'emailVerificado': serializer.toJson<bool>(emailVerificado),
      'creado': serializer.toJson<DateTime>(creado),
      'actualizado': serializer.toJson<DateTime>(actualizado),
    };
  }

  Usuario copyWith({
    int? id,
    String? username,
    String? email,
    String? passwordHash,
    String? passwordSalt,
    int? passwordIteraciones,
    Value<String?> recoveryHash = const Value.absent(),
    Value<String?> recoverySalt = const Value.absent(),
    bool? emailVerificado,
    DateTime? creado,
    DateTime? actualizado,
  }) => Usuario(
    id: id ?? this.id,
    username: username ?? this.username,
    email: email ?? this.email,
    passwordHash: passwordHash ?? this.passwordHash,
    passwordSalt: passwordSalt ?? this.passwordSalt,
    passwordIteraciones: passwordIteraciones ?? this.passwordIteraciones,
    recoveryHash: recoveryHash.present ? recoveryHash.value : this.recoveryHash,
    recoverySalt: recoverySalt.present ? recoverySalt.value : this.recoverySalt,
    emailVerificado: emailVerificado ?? this.emailVerificado,
    creado: creado ?? this.creado,
    actualizado: actualizado ?? this.actualizado,
  );
  Usuario copyWithCompanion(UsuariosCompanion data) {
    return Usuario(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      email: data.email.present ? data.email.value : this.email,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      passwordSalt: data.passwordSalt.present
          ? data.passwordSalt.value
          : this.passwordSalt,
      passwordIteraciones: data.passwordIteraciones.present
          ? data.passwordIteraciones.value
          : this.passwordIteraciones,
      recoveryHash: data.recoveryHash.present
          ? data.recoveryHash.value
          : this.recoveryHash,
      recoverySalt: data.recoverySalt.present
          ? data.recoverySalt.value
          : this.recoverySalt,
      emailVerificado: data.emailVerificado.present
          ? data.emailVerificado.value
          : this.emailVerificado,
      creado: data.creado.present ? data.creado.value : this.creado,
      actualizado: data.actualizado.present
          ? data.actualizado.value
          : this.actualizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Usuario(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('passwordSalt: $passwordSalt, ')
          ..write('passwordIteraciones: $passwordIteraciones, ')
          ..write('recoveryHash: $recoveryHash, ')
          ..write('recoverySalt: $recoverySalt, ')
          ..write('emailVerificado: $emailVerificado, ')
          ..write('creado: $creado, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    username,
    email,
    passwordHash,
    passwordSalt,
    passwordIteraciones,
    recoveryHash,
    recoverySalt,
    emailVerificado,
    creado,
    actualizado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Usuario &&
          other.id == this.id &&
          other.username == this.username &&
          other.email == this.email &&
          other.passwordHash == this.passwordHash &&
          other.passwordSalt == this.passwordSalt &&
          other.passwordIteraciones == this.passwordIteraciones &&
          other.recoveryHash == this.recoveryHash &&
          other.recoverySalt == this.recoverySalt &&
          other.emailVerificado == this.emailVerificado &&
          other.creado == this.creado &&
          other.actualizado == this.actualizado);
}

class UsuariosCompanion extends UpdateCompanion<Usuario> {
  final Value<int> id;
  final Value<String> username;
  final Value<String> email;
  final Value<String> passwordHash;
  final Value<String> passwordSalt;
  final Value<int> passwordIteraciones;
  final Value<String?> recoveryHash;
  final Value<String?> recoverySalt;
  final Value<bool> emailVerificado;
  final Value<DateTime> creado;
  final Value<DateTime> actualizado;
  const UsuariosCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.email = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.passwordSalt = const Value.absent(),
    this.passwordIteraciones = const Value.absent(),
    this.recoveryHash = const Value.absent(),
    this.recoverySalt = const Value.absent(),
    this.emailVerificado = const Value.absent(),
    this.creado = const Value.absent(),
    this.actualizado = const Value.absent(),
  });
  UsuariosCompanion.insert({
    this.id = const Value.absent(),
    required String username,
    required String email,
    required String passwordHash,
    required String passwordSalt,
    this.passwordIteraciones = const Value.absent(),
    this.recoveryHash = const Value.absent(),
    this.recoverySalt = const Value.absent(),
    this.emailVerificado = const Value.absent(),
    this.creado = const Value.absent(),
    this.actualizado = const Value.absent(),
  }) : username = Value(username),
       email = Value(email),
       passwordHash = Value(passwordHash),
       passwordSalt = Value(passwordSalt);
  static Insertable<Usuario> custom({
    Expression<int>? id,
    Expression<String>? username,
    Expression<String>? email,
    Expression<String>? passwordHash,
    Expression<String>? passwordSalt,
    Expression<int>? passwordIteraciones,
    Expression<String>? recoveryHash,
    Expression<String>? recoverySalt,
    Expression<bool>? emailVerificado,
    Expression<DateTime>? creado,
    Expression<DateTime>? actualizado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (email != null) 'email': email,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (passwordSalt != null) 'password_salt': passwordSalt,
      if (passwordIteraciones != null)
        'password_iteraciones': passwordIteraciones,
      if (recoveryHash != null) 'recovery_hash': recoveryHash,
      if (recoverySalt != null) 'recovery_salt': recoverySalt,
      if (emailVerificado != null) 'email_verificado': emailVerificado,
      if (creado != null) 'creado': creado,
      if (actualizado != null) 'actualizado': actualizado,
    });
  }

  UsuariosCompanion copyWith({
    Value<int>? id,
    Value<String>? username,
    Value<String>? email,
    Value<String>? passwordHash,
    Value<String>? passwordSalt,
    Value<int>? passwordIteraciones,
    Value<String?>? recoveryHash,
    Value<String?>? recoverySalt,
    Value<bool>? emailVerificado,
    Value<DateTime>? creado,
    Value<DateTime>? actualizado,
  }) {
    return UsuariosCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      email: email ?? this.email,
      passwordHash: passwordHash ?? this.passwordHash,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      passwordIteraciones: passwordIteraciones ?? this.passwordIteraciones,
      recoveryHash: recoveryHash ?? this.recoveryHash,
      recoverySalt: recoverySalt ?? this.recoverySalt,
      emailVerificado: emailVerificado ?? this.emailVerificado,
      creado: creado ?? this.creado,
      actualizado: actualizado ?? this.actualizado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (passwordSalt.present) {
      map['password_salt'] = Variable<String>(passwordSalt.value);
    }
    if (passwordIteraciones.present) {
      map['password_iteraciones'] = Variable<int>(passwordIteraciones.value);
    }
    if (recoveryHash.present) {
      map['recovery_hash'] = Variable<String>(recoveryHash.value);
    }
    if (recoverySalt.present) {
      map['recovery_salt'] = Variable<String>(recoverySalt.value);
    }
    if (emailVerificado.present) {
      map['email_verificado'] = Variable<bool>(emailVerificado.value);
    }
    if (creado.present) {
      map['creado'] = Variable<DateTime>(creado.value);
    }
    if (actualizado.present) {
      map['actualizado'] = Variable<DateTime>(actualizado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsuariosCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('email: $email, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('passwordSalt: $passwordSalt, ')
          ..write('passwordIteraciones: $passwordIteraciones, ')
          ..write('recoveryHash: $recoveryHash, ')
          ..write('recoverySalt: $recoverySalt, ')
          ..write('emailVerificado: $emailVerificado, ')
          ..write('creado: $creado, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }
}

class $PerfilesTable extends Perfiles
    with TableInfo<$PerfilesTable, PerfilUsuario> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES usuarios (id)',
    ),
  );
  static const VerificationMeta _nombreMeta = const VerificationMeta('nombre');
  @override
  late final GeneratedColumn<String> nombre = GeneratedColumn<String>(
    'nombre',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _apellidosMeta = const VerificationMeta(
    'apellidos',
  );
  @override
  late final GeneratedColumn<String> apellidos = GeneratedColumn<String>(
    'apellidos',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoPathMeta = const VerificationMeta(
    'fotoPath',
  );
  @override
  late final GeneratedColumn<String> fotoPath = GeneratedColumn<String>(
    'foto_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fechaNacimientoMeta = const VerificationMeta(
    'fechaNacimiento',
  );
  @override
  late final GeneratedColumn<DateTime> fechaNacimiento =
      GeneratedColumn<DateTime>(
        'fecha_nacimiento',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _alturaCmMeta = const VerificationMeta(
    'alturaCm',
  );
  @override
  late final GeneratedColumn<double> alturaCm = GeneratedColumn<double>(
    'altura_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pechoCmMeta = const VerificationMeta(
    'pechoCm',
  );
  @override
  late final GeneratedColumn<double> pechoCm = GeneratedColumn<double>(
    'pecho_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cinturaCmMeta = const VerificationMeta(
    'cinturaCm',
  );
  @override
  late final GeneratedColumn<double> cinturaCm = GeneratedColumn<double>(
    'cintura_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caderaCmMeta = const VerificationMeta(
    'caderaCm',
  );
  @override
  late final GeneratedColumn<double> caderaCm = GeneratedColumn<double>(
    'cadera_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tallaSuperiorMeta = const VerificationMeta(
    'tallaSuperior',
  );
  @override
  late final GeneratedColumn<String> tallaSuperior = GeneratedColumn<String>(
    'talla_superior',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tallaInferiorMeta = const VerificationMeta(
    'tallaInferior',
  );
  @override
  late final GeneratedColumn<String> tallaInferior = GeneratedColumn<String>(
    'talla_inferior',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tallaCalzadoMeta = const VerificationMeta(
    'tallaCalzado',
  );
  @override
  late final GeneratedColumn<String> tallaCalzado = GeneratedColumn<String>(
    'talla_calzado',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preferenciasArmarioMeta =
      const VerificationMeta('preferenciasArmario');
  @override
  late final GeneratedColumn<String> preferenciasArmario =
      GeneratedColumn<String>(
        'preferencias_armario',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  late final GeneratedColumnWithTypeConverter<Estilo?, int> estiloPreferido =
      GeneratedColumn<int>(
        'estilo_preferido',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<Estilo?>($PerfilesTable.$converterestiloPreferidon);
  static const VerificationMeta _coloresFavoritosMeta = const VerificationMeta(
    'coloresFavoritos',
  );
  @override
  late final GeneratedColumn<String> coloresFavoritos = GeneratedColumn<String>(
    'colores_favoritos',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _coloresRechazadosMeta = const VerificationMeta(
    'coloresRechazados',
  );
  @override
  late final GeneratedColumn<String> coloresRechazados =
      GeneratedColumn<String>(
        'colores_rechazados',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(''),
      );
  static const VerificationMeta _formalidadHabitualMeta =
      const VerificationMeta('formalidadHabitual');
  @override
  late final GeneratedColumn<int> formalidadHabitual = GeneratedColumn<int>(
    'formalidad_habitual',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _privadoMeta = const VerificationMeta(
    'privado',
  );
  @override
  late final GeneratedColumn<bool> privado = GeneratedColumn<bool>(
    'privado',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("privado" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _actualizadoMeta = const VerificationMeta(
    'actualizado',
  );
  @override
  late final GeneratedColumn<DateTime> actualizado = GeneratedColumn<DateTime>(
    'actualizado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    nombre,
    apellidos,
    fotoPath,
    fechaNacimiento,
    alturaCm,
    pechoCm,
    cinturaCm,
    caderaCm,
    tallaSuperior,
    tallaInferior,
    tallaCalzado,
    preferenciasArmario,
    estiloPreferido,
    coloresFavoritos,
    coloresRechazados,
    formalidadHabitual,
    privado,
    actualizado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilUsuario> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('nombre')) {
      context.handle(
        _nombreMeta,
        nombre.isAcceptableOrUnknown(data['nombre']!, _nombreMeta),
      );
    }
    if (data.containsKey('apellidos')) {
      context.handle(
        _apellidosMeta,
        apellidos.isAcceptableOrUnknown(data['apellidos']!, _apellidosMeta),
      );
    }
    if (data.containsKey('foto_path')) {
      context.handle(
        _fotoPathMeta,
        fotoPath.isAcceptableOrUnknown(data['foto_path']!, _fotoPathMeta),
      );
    }
    if (data.containsKey('fecha_nacimiento')) {
      context.handle(
        _fechaNacimientoMeta,
        fechaNacimiento.isAcceptableOrUnknown(
          data['fecha_nacimiento']!,
          _fechaNacimientoMeta,
        ),
      );
    }
    if (data.containsKey('altura_cm')) {
      context.handle(
        _alturaCmMeta,
        alturaCm.isAcceptableOrUnknown(data['altura_cm']!, _alturaCmMeta),
      );
    }
    if (data.containsKey('pecho_cm')) {
      context.handle(
        _pechoCmMeta,
        pechoCm.isAcceptableOrUnknown(data['pecho_cm']!, _pechoCmMeta),
      );
    }
    if (data.containsKey('cintura_cm')) {
      context.handle(
        _cinturaCmMeta,
        cinturaCm.isAcceptableOrUnknown(data['cintura_cm']!, _cinturaCmMeta),
      );
    }
    if (data.containsKey('cadera_cm')) {
      context.handle(
        _caderaCmMeta,
        caderaCm.isAcceptableOrUnknown(data['cadera_cm']!, _caderaCmMeta),
      );
    }
    if (data.containsKey('talla_superior')) {
      context.handle(
        _tallaSuperiorMeta,
        tallaSuperior.isAcceptableOrUnknown(
          data['talla_superior']!,
          _tallaSuperiorMeta,
        ),
      );
    }
    if (data.containsKey('talla_inferior')) {
      context.handle(
        _tallaInferiorMeta,
        tallaInferior.isAcceptableOrUnknown(
          data['talla_inferior']!,
          _tallaInferiorMeta,
        ),
      );
    }
    if (data.containsKey('talla_calzado')) {
      context.handle(
        _tallaCalzadoMeta,
        tallaCalzado.isAcceptableOrUnknown(
          data['talla_calzado']!,
          _tallaCalzadoMeta,
        ),
      );
    }
    if (data.containsKey('preferencias_armario')) {
      context.handle(
        _preferenciasArmarioMeta,
        preferenciasArmario.isAcceptableOrUnknown(
          data['preferencias_armario']!,
          _preferenciasArmarioMeta,
        ),
      );
    }
    if (data.containsKey('colores_favoritos')) {
      context.handle(
        _coloresFavoritosMeta,
        coloresFavoritos.isAcceptableOrUnknown(
          data['colores_favoritos']!,
          _coloresFavoritosMeta,
        ),
      );
    }
    if (data.containsKey('colores_rechazados')) {
      context.handle(
        _coloresRechazadosMeta,
        coloresRechazados.isAcceptableOrUnknown(
          data['colores_rechazados']!,
          _coloresRechazadosMeta,
        ),
      );
    }
    if (data.containsKey('formalidad_habitual')) {
      context.handle(
        _formalidadHabitualMeta,
        formalidadHabitual.isAcceptableOrUnknown(
          data['formalidad_habitual']!,
          _formalidadHabitualMeta,
        ),
      );
    }
    if (data.containsKey('privado')) {
      context.handle(
        _privadoMeta,
        privado.isAcceptableOrUnknown(data['privado']!, _privadoMeta),
      );
    }
    if (data.containsKey('actualizado')) {
      context.handle(
        _actualizadoMeta,
        actualizado.isAcceptableOrUnknown(
          data['actualizado']!,
          _actualizadoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerfilUsuario map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilUsuario(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      nombre: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nombre'],
      ),
      apellidos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}apellidos'],
      ),
      fotoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto_path'],
      ),
      fechaNacimiento: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}fecha_nacimiento'],
      ),
      alturaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}altura_cm'],
      ),
      pechoCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}pecho_cm'],
      ),
      cinturaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cintura_cm'],
      ),
      caderaCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cadera_cm'],
      ),
      tallaSuperior: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}talla_superior'],
      ),
      tallaInferior: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}talla_inferior'],
      ),
      tallaCalzado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}talla_calzado'],
      ),
      preferenciasArmario: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preferencias_armario'],
      ),
      estiloPreferido: $PerfilesTable.$converterestiloPreferidon.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}estilo_preferido'],
        ),
      ),
      coloresFavoritos: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colores_favoritos'],
      )!,
      coloresRechazados: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colores_rechazados'],
      )!,
      formalidadHabitual: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}formalidad_habitual'],
      ),
      privado: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}privado'],
      )!,
      actualizado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}actualizado'],
      )!,
    );
  }

  @override
  $PerfilesTable createAlias(String alias) {
    return $PerfilesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Estilo, int, int> $converterestiloPreferido =
      const EnumIndexConverter<Estilo>(Estilo.values);
  static JsonTypeConverter2<Estilo?, int?, int?> $converterestiloPreferidon =
      JsonTypeConverter2.asNullable($converterestiloPreferido);
}

class PerfilUsuario extends DataClass implements Insertable<PerfilUsuario> {
  final int id;
  final int usuarioId;
  final String? nombre;
  final String? apellidos;
  final String? fotoPath;
  final DateTime? fechaNacimiento;
  final double? alturaCm;
  final double? pechoCm;
  final double? cinturaCm;
  final double? caderaCm;
  final String? tallaSuperior;
  final String? tallaInferior;
  final String? tallaCalzado;
  final String? preferenciasArmario;
  final Estilo? estiloPreferido;
  final String coloresFavoritos;
  final String coloresRechazados;
  final int? formalidadHabitual;
  final bool privado;
  final DateTime actualizado;
  const PerfilUsuario({
    required this.id,
    required this.usuarioId,
    this.nombre,
    this.apellidos,
    this.fotoPath,
    this.fechaNacimiento,
    this.alturaCm,
    this.pechoCm,
    this.cinturaCm,
    this.caderaCm,
    this.tallaSuperior,
    this.tallaInferior,
    this.tallaCalzado,
    this.preferenciasArmario,
    this.estiloPreferido,
    required this.coloresFavoritos,
    required this.coloresRechazados,
    this.formalidadHabitual,
    required this.privado,
    required this.actualizado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    if (!nullToAbsent || nombre != null) {
      map['nombre'] = Variable<String>(nombre);
    }
    if (!nullToAbsent || apellidos != null) {
      map['apellidos'] = Variable<String>(apellidos);
    }
    if (!nullToAbsent || fotoPath != null) {
      map['foto_path'] = Variable<String>(fotoPath);
    }
    if (!nullToAbsent || fechaNacimiento != null) {
      map['fecha_nacimiento'] = Variable<DateTime>(fechaNacimiento);
    }
    if (!nullToAbsent || alturaCm != null) {
      map['altura_cm'] = Variable<double>(alturaCm);
    }
    if (!nullToAbsent || pechoCm != null) {
      map['pecho_cm'] = Variable<double>(pechoCm);
    }
    if (!nullToAbsent || cinturaCm != null) {
      map['cintura_cm'] = Variable<double>(cinturaCm);
    }
    if (!nullToAbsent || caderaCm != null) {
      map['cadera_cm'] = Variable<double>(caderaCm);
    }
    if (!nullToAbsent || tallaSuperior != null) {
      map['talla_superior'] = Variable<String>(tallaSuperior);
    }
    if (!nullToAbsent || tallaInferior != null) {
      map['talla_inferior'] = Variable<String>(tallaInferior);
    }
    if (!nullToAbsent || tallaCalzado != null) {
      map['talla_calzado'] = Variable<String>(tallaCalzado);
    }
    if (!nullToAbsent || preferenciasArmario != null) {
      map['preferencias_armario'] = Variable<String>(preferenciasArmario);
    }
    if (!nullToAbsent || estiloPreferido != null) {
      map['estilo_preferido'] = Variable<int>(
        $PerfilesTable.$converterestiloPreferidon.toSql(estiloPreferido),
      );
    }
    map['colores_favoritos'] = Variable<String>(coloresFavoritos);
    map['colores_rechazados'] = Variable<String>(coloresRechazados);
    if (!nullToAbsent || formalidadHabitual != null) {
      map['formalidad_habitual'] = Variable<int>(formalidadHabitual);
    }
    map['privado'] = Variable<bool>(privado);
    map['actualizado'] = Variable<DateTime>(actualizado);
    return map;
  }

  PerfilesCompanion toCompanion(bool nullToAbsent) {
    return PerfilesCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      nombre: nombre == null && nullToAbsent
          ? const Value.absent()
          : Value(nombre),
      apellidos: apellidos == null && nullToAbsent
          ? const Value.absent()
          : Value(apellidos),
      fotoPath: fotoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(fotoPath),
      fechaNacimiento: fechaNacimiento == null && nullToAbsent
          ? const Value.absent()
          : Value(fechaNacimiento),
      alturaCm: alturaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(alturaCm),
      pechoCm: pechoCm == null && nullToAbsent
          ? const Value.absent()
          : Value(pechoCm),
      cinturaCm: cinturaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(cinturaCm),
      caderaCm: caderaCm == null && nullToAbsent
          ? const Value.absent()
          : Value(caderaCm),
      tallaSuperior: tallaSuperior == null && nullToAbsent
          ? const Value.absent()
          : Value(tallaSuperior),
      tallaInferior: tallaInferior == null && nullToAbsent
          ? const Value.absent()
          : Value(tallaInferior),
      tallaCalzado: tallaCalzado == null && nullToAbsent
          ? const Value.absent()
          : Value(tallaCalzado),
      preferenciasArmario: preferenciasArmario == null && nullToAbsent
          ? const Value.absent()
          : Value(preferenciasArmario),
      estiloPreferido: estiloPreferido == null && nullToAbsent
          ? const Value.absent()
          : Value(estiloPreferido),
      coloresFavoritos: Value(coloresFavoritos),
      coloresRechazados: Value(coloresRechazados),
      formalidadHabitual: formalidadHabitual == null && nullToAbsent
          ? const Value.absent()
          : Value(formalidadHabitual),
      privado: Value(privado),
      actualizado: Value(actualizado),
    );
  }

  factory PerfilUsuario.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilUsuario(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      nombre: serializer.fromJson<String?>(json['nombre']),
      apellidos: serializer.fromJson<String?>(json['apellidos']),
      fotoPath: serializer.fromJson<String?>(json['fotoPath']),
      fechaNacimiento: serializer.fromJson<DateTime?>(json['fechaNacimiento']),
      alturaCm: serializer.fromJson<double?>(json['alturaCm']),
      pechoCm: serializer.fromJson<double?>(json['pechoCm']),
      cinturaCm: serializer.fromJson<double?>(json['cinturaCm']),
      caderaCm: serializer.fromJson<double?>(json['caderaCm']),
      tallaSuperior: serializer.fromJson<String?>(json['tallaSuperior']),
      tallaInferior: serializer.fromJson<String?>(json['tallaInferior']),
      tallaCalzado: serializer.fromJson<String?>(json['tallaCalzado']),
      preferenciasArmario: serializer.fromJson<String?>(
        json['preferenciasArmario'],
      ),
      estiloPreferido: $PerfilesTable.$converterestiloPreferidon.fromJson(
        serializer.fromJson<int?>(json['estiloPreferido']),
      ),
      coloresFavoritos: serializer.fromJson<String>(json['coloresFavoritos']),
      coloresRechazados: serializer.fromJson<String>(json['coloresRechazados']),
      formalidadHabitual: serializer.fromJson<int?>(json['formalidadHabitual']),
      privado: serializer.fromJson<bool>(json['privado']),
      actualizado: serializer.fromJson<DateTime>(json['actualizado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'nombre': serializer.toJson<String?>(nombre),
      'apellidos': serializer.toJson<String?>(apellidos),
      'fotoPath': serializer.toJson<String?>(fotoPath),
      'fechaNacimiento': serializer.toJson<DateTime?>(fechaNacimiento),
      'alturaCm': serializer.toJson<double?>(alturaCm),
      'pechoCm': serializer.toJson<double?>(pechoCm),
      'cinturaCm': serializer.toJson<double?>(cinturaCm),
      'caderaCm': serializer.toJson<double?>(caderaCm),
      'tallaSuperior': serializer.toJson<String?>(tallaSuperior),
      'tallaInferior': serializer.toJson<String?>(tallaInferior),
      'tallaCalzado': serializer.toJson<String?>(tallaCalzado),
      'preferenciasArmario': serializer.toJson<String?>(preferenciasArmario),
      'estiloPreferido': serializer.toJson<int?>(
        $PerfilesTable.$converterestiloPreferidon.toJson(estiloPreferido),
      ),
      'coloresFavoritos': serializer.toJson<String>(coloresFavoritos),
      'coloresRechazados': serializer.toJson<String>(coloresRechazados),
      'formalidadHabitual': serializer.toJson<int?>(formalidadHabitual),
      'privado': serializer.toJson<bool>(privado),
      'actualizado': serializer.toJson<DateTime>(actualizado),
    };
  }

  PerfilUsuario copyWith({
    int? id,
    int? usuarioId,
    Value<String?> nombre = const Value.absent(),
    Value<String?> apellidos = const Value.absent(),
    Value<String?> fotoPath = const Value.absent(),
    Value<DateTime?> fechaNacimiento = const Value.absent(),
    Value<double?> alturaCm = const Value.absent(),
    Value<double?> pechoCm = const Value.absent(),
    Value<double?> cinturaCm = const Value.absent(),
    Value<double?> caderaCm = const Value.absent(),
    Value<String?> tallaSuperior = const Value.absent(),
    Value<String?> tallaInferior = const Value.absent(),
    Value<String?> tallaCalzado = const Value.absent(),
    Value<String?> preferenciasArmario = const Value.absent(),
    Value<Estilo?> estiloPreferido = const Value.absent(),
    String? coloresFavoritos,
    String? coloresRechazados,
    Value<int?> formalidadHabitual = const Value.absent(),
    bool? privado,
    DateTime? actualizado,
  }) => PerfilUsuario(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    nombre: nombre.present ? nombre.value : this.nombre,
    apellidos: apellidos.present ? apellidos.value : this.apellidos,
    fotoPath: fotoPath.present ? fotoPath.value : this.fotoPath,
    fechaNacimiento: fechaNacimiento.present
        ? fechaNacimiento.value
        : this.fechaNacimiento,
    alturaCm: alturaCm.present ? alturaCm.value : this.alturaCm,
    pechoCm: pechoCm.present ? pechoCm.value : this.pechoCm,
    cinturaCm: cinturaCm.present ? cinturaCm.value : this.cinturaCm,
    caderaCm: caderaCm.present ? caderaCm.value : this.caderaCm,
    tallaSuperior: tallaSuperior.present
        ? tallaSuperior.value
        : this.tallaSuperior,
    tallaInferior: tallaInferior.present
        ? tallaInferior.value
        : this.tallaInferior,
    tallaCalzado: tallaCalzado.present ? tallaCalzado.value : this.tallaCalzado,
    preferenciasArmario: preferenciasArmario.present
        ? preferenciasArmario.value
        : this.preferenciasArmario,
    estiloPreferido: estiloPreferido.present
        ? estiloPreferido.value
        : this.estiloPreferido,
    coloresFavoritos: coloresFavoritos ?? this.coloresFavoritos,
    coloresRechazados: coloresRechazados ?? this.coloresRechazados,
    formalidadHabitual: formalidadHabitual.present
        ? formalidadHabitual.value
        : this.formalidadHabitual,
    privado: privado ?? this.privado,
    actualizado: actualizado ?? this.actualizado,
  );
  PerfilUsuario copyWithCompanion(PerfilesCompanion data) {
    return PerfilUsuario(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      nombre: data.nombre.present ? data.nombre.value : this.nombre,
      apellidos: data.apellidos.present ? data.apellidos.value : this.apellidos,
      fotoPath: data.fotoPath.present ? data.fotoPath.value : this.fotoPath,
      fechaNacimiento: data.fechaNacimiento.present
          ? data.fechaNacimiento.value
          : this.fechaNacimiento,
      alturaCm: data.alturaCm.present ? data.alturaCm.value : this.alturaCm,
      pechoCm: data.pechoCm.present ? data.pechoCm.value : this.pechoCm,
      cinturaCm: data.cinturaCm.present ? data.cinturaCm.value : this.cinturaCm,
      caderaCm: data.caderaCm.present ? data.caderaCm.value : this.caderaCm,
      tallaSuperior: data.tallaSuperior.present
          ? data.tallaSuperior.value
          : this.tallaSuperior,
      tallaInferior: data.tallaInferior.present
          ? data.tallaInferior.value
          : this.tallaInferior,
      tallaCalzado: data.tallaCalzado.present
          ? data.tallaCalzado.value
          : this.tallaCalzado,
      preferenciasArmario: data.preferenciasArmario.present
          ? data.preferenciasArmario.value
          : this.preferenciasArmario,
      estiloPreferido: data.estiloPreferido.present
          ? data.estiloPreferido.value
          : this.estiloPreferido,
      coloresFavoritos: data.coloresFavoritos.present
          ? data.coloresFavoritos.value
          : this.coloresFavoritos,
      coloresRechazados: data.coloresRechazados.present
          ? data.coloresRechazados.value
          : this.coloresRechazados,
      formalidadHabitual: data.formalidadHabitual.present
          ? data.formalidadHabitual.value
          : this.formalidadHabitual,
      privado: data.privado.present ? data.privado.value : this.privado,
      actualizado: data.actualizado.present
          ? data.actualizado.value
          : this.actualizado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilUsuario(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nombre: $nombre, ')
          ..write('apellidos: $apellidos, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('alturaCm: $alturaCm, ')
          ..write('pechoCm: $pechoCm, ')
          ..write('cinturaCm: $cinturaCm, ')
          ..write('caderaCm: $caderaCm, ')
          ..write('tallaSuperior: $tallaSuperior, ')
          ..write('tallaInferior: $tallaInferior, ')
          ..write('tallaCalzado: $tallaCalzado, ')
          ..write('preferenciasArmario: $preferenciasArmario, ')
          ..write('estiloPreferido: $estiloPreferido, ')
          ..write('coloresFavoritos: $coloresFavoritos, ')
          ..write('coloresRechazados: $coloresRechazados, ')
          ..write('formalidadHabitual: $formalidadHabitual, ')
          ..write('privado: $privado, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usuarioId,
    nombre,
    apellidos,
    fotoPath,
    fechaNacimiento,
    alturaCm,
    pechoCm,
    cinturaCm,
    caderaCm,
    tallaSuperior,
    tallaInferior,
    tallaCalzado,
    preferenciasArmario,
    estiloPreferido,
    coloresFavoritos,
    coloresRechazados,
    formalidadHabitual,
    privado,
    actualizado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilUsuario &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.nombre == this.nombre &&
          other.apellidos == this.apellidos &&
          other.fotoPath == this.fotoPath &&
          other.fechaNacimiento == this.fechaNacimiento &&
          other.alturaCm == this.alturaCm &&
          other.pechoCm == this.pechoCm &&
          other.cinturaCm == this.cinturaCm &&
          other.caderaCm == this.caderaCm &&
          other.tallaSuperior == this.tallaSuperior &&
          other.tallaInferior == this.tallaInferior &&
          other.tallaCalzado == this.tallaCalzado &&
          other.preferenciasArmario == this.preferenciasArmario &&
          other.estiloPreferido == this.estiloPreferido &&
          other.coloresFavoritos == this.coloresFavoritos &&
          other.coloresRechazados == this.coloresRechazados &&
          other.formalidadHabitual == this.formalidadHabitual &&
          other.privado == this.privado &&
          other.actualizado == this.actualizado);
}

class PerfilesCompanion extends UpdateCompanion<PerfilUsuario> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<String?> nombre;
  final Value<String?> apellidos;
  final Value<String?> fotoPath;
  final Value<DateTime?> fechaNacimiento;
  final Value<double?> alturaCm;
  final Value<double?> pechoCm;
  final Value<double?> cinturaCm;
  final Value<double?> caderaCm;
  final Value<String?> tallaSuperior;
  final Value<String?> tallaInferior;
  final Value<String?> tallaCalzado;
  final Value<String?> preferenciasArmario;
  final Value<Estilo?> estiloPreferido;
  final Value<String> coloresFavoritos;
  final Value<String> coloresRechazados;
  final Value<int?> formalidadHabitual;
  final Value<bool> privado;
  final Value<DateTime> actualizado;
  const PerfilesCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.nombre = const Value.absent(),
    this.apellidos = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.alturaCm = const Value.absent(),
    this.pechoCm = const Value.absent(),
    this.cinturaCm = const Value.absent(),
    this.caderaCm = const Value.absent(),
    this.tallaSuperior = const Value.absent(),
    this.tallaInferior = const Value.absent(),
    this.tallaCalzado = const Value.absent(),
    this.preferenciasArmario = const Value.absent(),
    this.estiloPreferido = const Value.absent(),
    this.coloresFavoritos = const Value.absent(),
    this.coloresRechazados = const Value.absent(),
    this.formalidadHabitual = const Value.absent(),
    this.privado = const Value.absent(),
    this.actualizado = const Value.absent(),
  });
  PerfilesCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    this.nombre = const Value.absent(),
    this.apellidos = const Value.absent(),
    this.fotoPath = const Value.absent(),
    this.fechaNacimiento = const Value.absent(),
    this.alturaCm = const Value.absent(),
    this.pechoCm = const Value.absent(),
    this.cinturaCm = const Value.absent(),
    this.caderaCm = const Value.absent(),
    this.tallaSuperior = const Value.absent(),
    this.tallaInferior = const Value.absent(),
    this.tallaCalzado = const Value.absent(),
    this.preferenciasArmario = const Value.absent(),
    this.estiloPreferido = const Value.absent(),
    this.coloresFavoritos = const Value.absent(),
    this.coloresRechazados = const Value.absent(),
    this.formalidadHabitual = const Value.absent(),
    this.privado = const Value.absent(),
    this.actualizado = const Value.absent(),
  }) : usuarioId = Value(usuarioId);
  static Insertable<PerfilUsuario> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<String>? nombre,
    Expression<String>? apellidos,
    Expression<String>? fotoPath,
    Expression<DateTime>? fechaNacimiento,
    Expression<double>? alturaCm,
    Expression<double>? pechoCm,
    Expression<double>? cinturaCm,
    Expression<double>? caderaCm,
    Expression<String>? tallaSuperior,
    Expression<String>? tallaInferior,
    Expression<String>? tallaCalzado,
    Expression<String>? preferenciasArmario,
    Expression<int>? estiloPreferido,
    Expression<String>? coloresFavoritos,
    Expression<String>? coloresRechazados,
    Expression<int>? formalidadHabitual,
    Expression<bool>? privado,
    Expression<DateTime>? actualizado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (nombre != null) 'nombre': nombre,
      if (apellidos != null) 'apellidos': apellidos,
      if (fotoPath != null) 'foto_path': fotoPath,
      if (fechaNacimiento != null) 'fecha_nacimiento': fechaNacimiento,
      if (alturaCm != null) 'altura_cm': alturaCm,
      if (pechoCm != null) 'pecho_cm': pechoCm,
      if (cinturaCm != null) 'cintura_cm': cinturaCm,
      if (caderaCm != null) 'cadera_cm': caderaCm,
      if (tallaSuperior != null) 'talla_superior': tallaSuperior,
      if (tallaInferior != null) 'talla_inferior': tallaInferior,
      if (tallaCalzado != null) 'talla_calzado': tallaCalzado,
      if (preferenciasArmario != null)
        'preferencias_armario': preferenciasArmario,
      if (estiloPreferido != null) 'estilo_preferido': estiloPreferido,
      if (coloresFavoritos != null) 'colores_favoritos': coloresFavoritos,
      if (coloresRechazados != null) 'colores_rechazados': coloresRechazados,
      if (formalidadHabitual != null) 'formalidad_habitual': formalidadHabitual,
      if (privado != null) 'privado': privado,
      if (actualizado != null) 'actualizado': actualizado,
    });
  }

  PerfilesCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<String?>? nombre,
    Value<String?>? apellidos,
    Value<String?>? fotoPath,
    Value<DateTime?>? fechaNacimiento,
    Value<double?>? alturaCm,
    Value<double?>? pechoCm,
    Value<double?>? cinturaCm,
    Value<double?>? caderaCm,
    Value<String?>? tallaSuperior,
    Value<String?>? tallaInferior,
    Value<String?>? tallaCalzado,
    Value<String?>? preferenciasArmario,
    Value<Estilo?>? estiloPreferido,
    Value<String>? coloresFavoritos,
    Value<String>? coloresRechazados,
    Value<int?>? formalidadHabitual,
    Value<bool>? privado,
    Value<DateTime>? actualizado,
  }) {
    return PerfilesCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      nombre: nombre ?? this.nombre,
      apellidos: apellidos ?? this.apellidos,
      fotoPath: fotoPath ?? this.fotoPath,
      fechaNacimiento: fechaNacimiento ?? this.fechaNacimiento,
      alturaCm: alturaCm ?? this.alturaCm,
      pechoCm: pechoCm ?? this.pechoCm,
      cinturaCm: cinturaCm ?? this.cinturaCm,
      caderaCm: caderaCm ?? this.caderaCm,
      tallaSuperior: tallaSuperior ?? this.tallaSuperior,
      tallaInferior: tallaInferior ?? this.tallaInferior,
      tallaCalzado: tallaCalzado ?? this.tallaCalzado,
      preferenciasArmario: preferenciasArmario ?? this.preferenciasArmario,
      estiloPreferido: estiloPreferido ?? this.estiloPreferido,
      coloresFavoritos: coloresFavoritos ?? this.coloresFavoritos,
      coloresRechazados: coloresRechazados ?? this.coloresRechazados,
      formalidadHabitual: formalidadHabitual ?? this.formalidadHabitual,
      privado: privado ?? this.privado,
      actualizado: actualizado ?? this.actualizado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (nombre.present) {
      map['nombre'] = Variable<String>(nombre.value);
    }
    if (apellidos.present) {
      map['apellidos'] = Variable<String>(apellidos.value);
    }
    if (fotoPath.present) {
      map['foto_path'] = Variable<String>(fotoPath.value);
    }
    if (fechaNacimiento.present) {
      map['fecha_nacimiento'] = Variable<DateTime>(fechaNacimiento.value);
    }
    if (alturaCm.present) {
      map['altura_cm'] = Variable<double>(alturaCm.value);
    }
    if (pechoCm.present) {
      map['pecho_cm'] = Variable<double>(pechoCm.value);
    }
    if (cinturaCm.present) {
      map['cintura_cm'] = Variable<double>(cinturaCm.value);
    }
    if (caderaCm.present) {
      map['cadera_cm'] = Variable<double>(caderaCm.value);
    }
    if (tallaSuperior.present) {
      map['talla_superior'] = Variable<String>(tallaSuperior.value);
    }
    if (tallaInferior.present) {
      map['talla_inferior'] = Variable<String>(tallaInferior.value);
    }
    if (tallaCalzado.present) {
      map['talla_calzado'] = Variable<String>(tallaCalzado.value);
    }
    if (preferenciasArmario.present) {
      map['preferencias_armario'] = Variable<String>(preferenciasArmario.value);
    }
    if (estiloPreferido.present) {
      map['estilo_preferido'] = Variable<int>(
        $PerfilesTable.$converterestiloPreferidon.toSql(estiloPreferido.value),
      );
    }
    if (coloresFavoritos.present) {
      map['colores_favoritos'] = Variable<String>(coloresFavoritos.value);
    }
    if (coloresRechazados.present) {
      map['colores_rechazados'] = Variable<String>(coloresRechazados.value);
    }
    if (formalidadHabitual.present) {
      map['formalidad_habitual'] = Variable<int>(formalidadHabitual.value);
    }
    if (privado.present) {
      map['privado'] = Variable<bool>(privado.value);
    }
    if (actualizado.present) {
      map['actualizado'] = Variable<DateTime>(actualizado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfilesCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('nombre: $nombre, ')
          ..write('apellidos: $apellidos, ')
          ..write('fotoPath: $fotoPath, ')
          ..write('fechaNacimiento: $fechaNacimiento, ')
          ..write('alturaCm: $alturaCm, ')
          ..write('pechoCm: $pechoCm, ')
          ..write('cinturaCm: $cinturaCm, ')
          ..write('caderaCm: $caderaCm, ')
          ..write('tallaSuperior: $tallaSuperior, ')
          ..write('tallaInferior: $tallaInferior, ')
          ..write('tallaCalzado: $tallaCalzado, ')
          ..write('preferenciasArmario: $preferenciasArmario, ')
          ..write('estiloPreferido: $estiloPreferido, ')
          ..write('coloresFavoritos: $coloresFavoritos, ')
          ..write('coloresRechazados: $coloresRechazados, ')
          ..write('formalidadHabitual: $formalidadHabitual, ')
          ..write('privado: $privado, ')
          ..write('actualizado: $actualizado')
          ..write(')'))
        .toString();
  }
}

class $SesionesTable extends Sesiones with TableInfo<$SesionesTable, Sesion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SesionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES usuarios (id)',
    ),
  );
  static const VerificationMeta _tokenHashMeta = const VerificationMeta(
    'tokenHash',
  );
  @override
  late final GeneratedColumn<String> tokenHash = GeneratedColumn<String>(
    'token_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _creadoMeta = const VerificationMeta('creado');
  @override
  late final GeneratedColumn<DateTime> creado = GeneratedColumn<DateTime>(
    'creado',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiraMeta = const VerificationMeta('expira');
  @override
  late final GeneratedColumn<DateTime> expira = GeneratedColumn<DateTime>(
    'expira',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activaMeta = const VerificationMeta('activa');
  @override
  late final GeneratedColumn<bool> activa = GeneratedColumn<bool>(
    'activa',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("activa" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    tokenHash,
    creado,
    expira,
    activa,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sesiones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Sesion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    } else if (isInserting) {
      context.missing(_usuarioIdMeta);
    }
    if (data.containsKey('token_hash')) {
      context.handle(
        _tokenHashMeta,
        tokenHash.isAcceptableOrUnknown(data['token_hash']!, _tokenHashMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenHashMeta);
    }
    if (data.containsKey('creado')) {
      context.handle(
        _creadoMeta,
        creado.isAcceptableOrUnknown(data['creado']!, _creadoMeta),
      );
    } else if (isInserting) {
      context.missing(_creadoMeta);
    }
    if (data.containsKey('expira')) {
      context.handle(
        _expiraMeta,
        expira.isAcceptableOrUnknown(data['expira']!, _expiraMeta),
      );
    } else if (isInserting) {
      context.missing(_expiraMeta);
    }
    if (data.containsKey('activa')) {
      context.handle(
        _activaMeta,
        activa.isAcceptableOrUnknown(data['activa']!, _activaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Sesion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Sesion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      )!,
      tokenHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_hash'],
      )!,
      creado: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}creado'],
      )!,
      expira: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expira'],
      )!,
      activa: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}activa'],
      )!,
    );
  }

  @override
  $SesionesTable createAlias(String alias) {
    return $SesionesTable(attachedDatabase, alias);
  }
}

class Sesion extends DataClass implements Insertable<Sesion> {
  final int id;
  final int usuarioId;
  final String tokenHash;
  final DateTime creado;
  final DateTime expira;
  final bool activa;
  const Sesion({
    required this.id,
    required this.usuarioId,
    required this.tokenHash,
    required this.creado,
    required this.expira,
    required this.activa,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['usuario_id'] = Variable<int>(usuarioId);
    map['token_hash'] = Variable<String>(tokenHash);
    map['creado'] = Variable<DateTime>(creado);
    map['expira'] = Variable<DateTime>(expira);
    map['activa'] = Variable<bool>(activa);
    return map;
  }

  SesionesCompanion toCompanion(bool nullToAbsent) {
    return SesionesCompanion(
      id: Value(id),
      usuarioId: Value(usuarioId),
      tokenHash: Value(tokenHash),
      creado: Value(creado),
      expira: Value(expira),
      activa: Value(activa),
    );
  }

  factory Sesion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Sesion(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int>(json['usuarioId']),
      tokenHash: serializer.fromJson<String>(json['tokenHash']),
      creado: serializer.fromJson<DateTime>(json['creado']),
      expira: serializer.fromJson<DateTime>(json['expira']),
      activa: serializer.fromJson<bool>(json['activa']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int>(usuarioId),
      'tokenHash': serializer.toJson<String>(tokenHash),
      'creado': serializer.toJson<DateTime>(creado),
      'expira': serializer.toJson<DateTime>(expira),
      'activa': serializer.toJson<bool>(activa),
    };
  }

  Sesion copyWith({
    int? id,
    int? usuarioId,
    String? tokenHash,
    DateTime? creado,
    DateTime? expira,
    bool? activa,
  }) => Sesion(
    id: id ?? this.id,
    usuarioId: usuarioId ?? this.usuarioId,
    tokenHash: tokenHash ?? this.tokenHash,
    creado: creado ?? this.creado,
    expira: expira ?? this.expira,
    activa: activa ?? this.activa,
  );
  Sesion copyWithCompanion(SesionesCompanion data) {
    return Sesion(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      tokenHash: data.tokenHash.present ? data.tokenHash.value : this.tokenHash,
      creado: data.creado.present ? data.creado.value : this.creado,
      expira: data.expira.present ? data.expira.value : this.expira,
      activa: data.activa.present ? data.activa.value : this.activa,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Sesion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('creado: $creado, ')
          ..write('expira: $expira, ')
          ..write('activa: $activa')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, usuarioId, tokenHash, creado, expira, activa);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Sesion &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.tokenHash == this.tokenHash &&
          other.creado == this.creado &&
          other.expira == this.expira &&
          other.activa == this.activa);
}

class SesionesCompanion extends UpdateCompanion<Sesion> {
  final Value<int> id;
  final Value<int> usuarioId;
  final Value<String> tokenHash;
  final Value<DateTime> creado;
  final Value<DateTime> expira;
  final Value<bool> activa;
  const SesionesCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.tokenHash = const Value.absent(),
    this.creado = const Value.absent(),
    this.expira = const Value.absent(),
    this.activa = const Value.absent(),
  });
  SesionesCompanion.insert({
    this.id = const Value.absent(),
    required int usuarioId,
    required String tokenHash,
    required DateTime creado,
    required DateTime expira,
    this.activa = const Value.absent(),
  }) : usuarioId = Value(usuarioId),
       tokenHash = Value(tokenHash),
       creado = Value(creado),
       expira = Value(expira);
  static Insertable<Sesion> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<String>? tokenHash,
    Expression<DateTime>? creado,
    Expression<DateTime>? expira,
    Expression<bool>? activa,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (tokenHash != null) 'token_hash': tokenHash,
      if (creado != null) 'creado': creado,
      if (expira != null) 'expira': expira,
      if (activa != null) 'activa': activa,
    });
  }

  SesionesCompanion copyWith({
    Value<int>? id,
    Value<int>? usuarioId,
    Value<String>? tokenHash,
    Value<DateTime>? creado,
    Value<DateTime>? expira,
    Value<bool>? activa,
  }) {
    return SesionesCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      tokenHash: tokenHash ?? this.tokenHash,
      creado: creado ?? this.creado,
      expira: expira ?? this.expira,
      activa: activa ?? this.activa,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (tokenHash.present) {
      map['token_hash'] = Variable<String>(tokenHash.value);
    }
    if (creado.present) {
      map['creado'] = Variable<DateTime>(creado.value);
    }
    if (expira.present) {
      map['expira'] = Variable<DateTime>(expira.value);
    }
    if (activa.present) {
      map['activa'] = Variable<bool>(activa.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SesionesCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('tokenHash: $tokenHash, ')
          ..write('creado: $creado, ')
          ..write('expira: $expira, ')
          ..write('activa: $activa')
          ..write(')'))
        .toString();
  }
}

class $SincronizacionesTable extends Sincronizaciones
    with TableInfo<$SincronizacionesTable, RegistroSincronizacion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SincronizacionesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _usuarioIdMeta = const VerificationMeta(
    'usuarioId',
  );
  @override
  late final GeneratedColumn<int> usuarioId = GeneratedColumn<int>(
    'usuario_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dispositivoIdMeta = const VerificationMeta(
    'dispositivoId',
  );
  @override
  late final GeneratedColumn<String> dispositivoId = GeneratedColumn<String>(
    'dispositivo_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ultimaVersionMeta = const VerificationMeta(
    'ultimaVersion',
  );
  @override
  late final GeneratedColumn<String> ultimaVersion = GeneratedColumn<String>(
    'ultima_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultimaSyncMeta = const VerificationMeta(
    'ultimaSync',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaSync = GeneratedColumn<DateTime>(
    'ultima_sync',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _estadoMeta = const VerificationMeta('estado');
  @override
  late final GeneratedColumn<String> estado = GeneratedColumn<String>(
    'estado',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('local'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    usuarioId,
    dispositivoId,
    ultimaVersion,
    ultimaSync,
    estado,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sincronizaciones';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistroSincronizacion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('usuario_id')) {
      context.handle(
        _usuarioIdMeta,
        usuarioId.isAcceptableOrUnknown(data['usuario_id']!, _usuarioIdMeta),
      );
    }
    if (data.containsKey('dispositivo_id')) {
      context.handle(
        _dispositivoIdMeta,
        dispositivoId.isAcceptableOrUnknown(
          data['dispositivo_id']!,
          _dispositivoIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dispositivoIdMeta);
    }
    if (data.containsKey('ultima_version')) {
      context.handle(
        _ultimaVersionMeta,
        ultimaVersion.isAcceptableOrUnknown(
          data['ultima_version']!,
          _ultimaVersionMeta,
        ),
      );
    }
    if (data.containsKey('ultima_sync')) {
      context.handle(
        _ultimaSyncMeta,
        ultimaSync.isAcceptableOrUnknown(data['ultima_sync']!, _ultimaSyncMeta),
      );
    }
    if (data.containsKey('estado')) {
      context.handle(
        _estadoMeta,
        estado.isAcceptableOrUnknown(data['estado']!, _estadoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegistroSincronizacion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistroSincronizacion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      usuarioId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}usuario_id'],
      ),
      dispositivoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dispositivo_id'],
      )!,
      ultimaVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ultima_version'],
      ),
      ultimaSync: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_sync'],
      ),
      estado: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}estado'],
      )!,
    );
  }

  @override
  $SincronizacionesTable createAlias(String alias) {
    return $SincronizacionesTable(attachedDatabase, alias);
  }
}

class RegistroSincronizacion extends DataClass
    implements Insertable<RegistroSincronizacion> {
  final int id;
  final int? usuarioId;
  final String dispositivoId;
  final String? ultimaVersion;
  final DateTime? ultimaSync;
  final String estado;
  const RegistroSincronizacion({
    required this.id,
    this.usuarioId,
    required this.dispositivoId,
    this.ultimaVersion,
    this.ultimaSync,
    required this.estado,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || usuarioId != null) {
      map['usuario_id'] = Variable<int>(usuarioId);
    }
    map['dispositivo_id'] = Variable<String>(dispositivoId);
    if (!nullToAbsent || ultimaVersion != null) {
      map['ultima_version'] = Variable<String>(ultimaVersion);
    }
    if (!nullToAbsent || ultimaSync != null) {
      map['ultima_sync'] = Variable<DateTime>(ultimaSync);
    }
    map['estado'] = Variable<String>(estado);
    return map;
  }

  SincronizacionesCompanion toCompanion(bool nullToAbsent) {
    return SincronizacionesCompanion(
      id: Value(id),
      usuarioId: usuarioId == null && nullToAbsent
          ? const Value.absent()
          : Value(usuarioId),
      dispositivoId: Value(dispositivoId),
      ultimaVersion: ultimaVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaVersion),
      ultimaSync: ultimaSync == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaSync),
      estado: Value(estado),
    );
  }

  factory RegistroSincronizacion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistroSincronizacion(
      id: serializer.fromJson<int>(json['id']),
      usuarioId: serializer.fromJson<int?>(json['usuarioId']),
      dispositivoId: serializer.fromJson<String>(json['dispositivoId']),
      ultimaVersion: serializer.fromJson<String?>(json['ultimaVersion']),
      ultimaSync: serializer.fromJson<DateTime?>(json['ultimaSync']),
      estado: serializer.fromJson<String>(json['estado']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'usuarioId': serializer.toJson<int?>(usuarioId),
      'dispositivoId': serializer.toJson<String>(dispositivoId),
      'ultimaVersion': serializer.toJson<String?>(ultimaVersion),
      'ultimaSync': serializer.toJson<DateTime?>(ultimaSync),
      'estado': serializer.toJson<String>(estado),
    };
  }

  RegistroSincronizacion copyWith({
    int? id,
    Value<int?> usuarioId = const Value.absent(),
    String? dispositivoId,
    Value<String?> ultimaVersion = const Value.absent(),
    Value<DateTime?> ultimaSync = const Value.absent(),
    String? estado,
  }) => RegistroSincronizacion(
    id: id ?? this.id,
    usuarioId: usuarioId.present ? usuarioId.value : this.usuarioId,
    dispositivoId: dispositivoId ?? this.dispositivoId,
    ultimaVersion: ultimaVersion.present
        ? ultimaVersion.value
        : this.ultimaVersion,
    ultimaSync: ultimaSync.present ? ultimaSync.value : this.ultimaSync,
    estado: estado ?? this.estado,
  );
  RegistroSincronizacion copyWithCompanion(SincronizacionesCompanion data) {
    return RegistroSincronizacion(
      id: data.id.present ? data.id.value : this.id,
      usuarioId: data.usuarioId.present ? data.usuarioId.value : this.usuarioId,
      dispositivoId: data.dispositivoId.present
          ? data.dispositivoId.value
          : this.dispositivoId,
      ultimaVersion: data.ultimaVersion.present
          ? data.ultimaVersion.value
          : this.ultimaVersion,
      ultimaSync: data.ultimaSync.present
          ? data.ultimaSync.value
          : this.ultimaSync,
      estado: data.estado.present ? data.estado.value : this.estado,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistroSincronizacion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('ultimaVersion: $ultimaVersion, ')
          ..write('ultimaSync: $ultimaSync, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    usuarioId,
    dispositivoId,
    ultimaVersion,
    ultimaSync,
    estado,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistroSincronizacion &&
          other.id == this.id &&
          other.usuarioId == this.usuarioId &&
          other.dispositivoId == this.dispositivoId &&
          other.ultimaVersion == this.ultimaVersion &&
          other.ultimaSync == this.ultimaSync &&
          other.estado == this.estado);
}

class SincronizacionesCompanion
    extends UpdateCompanion<RegistroSincronizacion> {
  final Value<int> id;
  final Value<int?> usuarioId;
  final Value<String> dispositivoId;
  final Value<String?> ultimaVersion;
  final Value<DateTime?> ultimaSync;
  final Value<String> estado;
  const SincronizacionesCompanion({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    this.dispositivoId = const Value.absent(),
    this.ultimaVersion = const Value.absent(),
    this.ultimaSync = const Value.absent(),
    this.estado = const Value.absent(),
  });
  SincronizacionesCompanion.insert({
    this.id = const Value.absent(),
    this.usuarioId = const Value.absent(),
    required String dispositivoId,
    this.ultimaVersion = const Value.absent(),
    this.ultimaSync = const Value.absent(),
    this.estado = const Value.absent(),
  }) : dispositivoId = Value(dispositivoId);
  static Insertable<RegistroSincronizacion> custom({
    Expression<int>? id,
    Expression<int>? usuarioId,
    Expression<String>? dispositivoId,
    Expression<String>? ultimaVersion,
    Expression<DateTime>? ultimaSync,
    Expression<String>? estado,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (usuarioId != null) 'usuario_id': usuarioId,
      if (dispositivoId != null) 'dispositivo_id': dispositivoId,
      if (ultimaVersion != null) 'ultima_version': ultimaVersion,
      if (ultimaSync != null) 'ultima_sync': ultimaSync,
      if (estado != null) 'estado': estado,
    });
  }

  SincronizacionesCompanion copyWith({
    Value<int>? id,
    Value<int?>? usuarioId,
    Value<String>? dispositivoId,
    Value<String?>? ultimaVersion,
    Value<DateTime?>? ultimaSync,
    Value<String>? estado,
  }) {
    return SincronizacionesCompanion(
      id: id ?? this.id,
      usuarioId: usuarioId ?? this.usuarioId,
      dispositivoId: dispositivoId ?? this.dispositivoId,
      ultimaVersion: ultimaVersion ?? this.ultimaVersion,
      ultimaSync: ultimaSync ?? this.ultimaSync,
      estado: estado ?? this.estado,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (usuarioId.present) {
      map['usuario_id'] = Variable<int>(usuarioId.value);
    }
    if (dispositivoId.present) {
      map['dispositivo_id'] = Variable<String>(dispositivoId.value);
    }
    if (ultimaVersion.present) {
      map['ultima_version'] = Variable<String>(ultimaVersion.value);
    }
    if (ultimaSync.present) {
      map['ultima_sync'] = Variable<DateTime>(ultimaSync.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(estado.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SincronizacionesCompanion(')
          ..write('id: $id, ')
          ..write('usuarioId: $usuarioId, ')
          ..write('dispositivoId: $dispositivoId, ')
          ..write('ultimaVersion: $ultimaVersion, ')
          ..write('ultimaSync: $ultimaSync, ')
          ..write('estado: $estado')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemsTable items = $ItemsTable(this);
  late final $OutfitsTable outfits = $OutfitsTable(this);
  late final $OutfitItemsTable outfitItems = $OutfitItemsTable(this);
  late final $AjustesTable ajustes = $AjustesTable(this);
  late final $MeteoCacheTable meteoCache = $MeteoCacheTable(this);
  late final $ValoracionesTable valoraciones = $ValoracionesTable(this);
  late final $AvataresTable avatares = $AvataresTable(this);
  late final $AvatarFotosTable avatarFotos = $AvatarFotosTable(this);
  late final $UsuariosTable usuarios = $UsuariosTable(this);
  late final $PerfilesTable perfiles = $PerfilesTable(this);
  late final $SesionesTable sesiones = $SesionesTable(this);
  late final $SincronizacionesTable sincronizaciones = $SincronizacionesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    items,
    outfits,
    outfitItems,
    ajustes,
    meteoCache,
    valoraciones,
    avatares,
    avatarFotos,
    usuarios,
    perfiles,
    sesiones,
    sincronizaciones,
  ];
}

typedef $$ItemsTableCreateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  required String nombre,
  required Categoria categoria,
  Value<String> subcategoria,
  required String colorPrincipal,
  Value<String> coloresSecundarios,
  Value<Set<Estacion>> estaciones,
  Value<double?> tempMin,
  Value<double?> tempMax,
  Value<Estilo> estilo,
  Value<int> formalidad,
  Value<String?> material,
  Value<Disponibilidad> disponibilidad,
  Value<String?> fotoPath,
  Value<String?> thumbPath,
  Value<DateTime> fechaAlta,
  Value<int> vecesUsado,
  Value<DateTime?> ultimoUso,
  Value<String?> manga,
  Value<String?> cuello,
  Value<String?> corte,
  Value<String?> ajuste,
  Value<String?> longitud,
  Value<String?> cierre,
  Value<String?> estampado,
  Value<String?> textura,
  Value<String?> detalles,
  Value<String?> usos,
  Value<double?> confianzaIA,
  Value<bool> favorita,
  Value<bool> enDescarte,
  Value<int?> propietarioId,
  Value<int?> nivelCapa,
  Value<String?> rolEstructural,
  Value<String?> estructura,
  Value<int?> aislamiento,
  Value<String?> solapa,
  Value<String?> modoUso,
  Value<String?> compatibilidadCapas,
  Value<String?> origenAtributos,
  Value<String?> confianzaAtributos,
});
typedef $$ItemsTableUpdateCompanionBuilder = ItemsCompanion Function({
  Value<int> id,
  Value<String> nombre,
  Value<Categoria> categoria,
  Value<String> subcategoria,
  Value<String> colorPrincipal,
  Value<String> coloresSecundarios,
  Value<Set<Estacion>> estaciones,
  Value<double?> tempMin,
  Value<double?> tempMax,
  Value<Estilo> estilo,
  Value<int> formalidad,
  Value<String?> material,
  Value<Disponibilidad> disponibilidad,
  Value<String?> fotoPath,
  Value<String?> thumbPath,
  Value<DateTime> fechaAlta,
  Value<int> vecesUsado,
  Value<DateTime?> ultimoUso,
  Value<String?> manga,
  Value<String?> cuello,
  Value<String?> corte,
  Value<String?> ajuste,
  Value<String?> longitud,
  Value<String?> cierre,
  Value<String?> estampado,
  Value<String?> textura,
  Value<String?> detalles,
  Value<String?> usos,
  Value<double?> confianzaIA,
  Value<bool> favorita,
  Value<bool> enDescarte,
  Value<int?> propietarioId,
  Value<int?> nivelCapa,
  Value<String?> rolEstructural,
  Value<String?> estructura,
  Value<int?> aislamiento,
  Value<String?> solapa,
  Value<String?> modoUso,
  Value<String?> compatibilidadCapas,
  Value<String?> origenAtributos,
  Value<String?> confianzaAtributos,
});

final class $$ItemsTableReferences
    extends BaseReferences<_$AppDatabase, $ItemsTable, Prenda> {
  $$ItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutfitItemsTable, List<ItemDeConjunto>>
  _outfitItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitItems,
    aliasName: 'items__id__outfit_items__prenda_id',
  );

  $$OutfitItemsTableProcessedTableManager get outfitItemsRefs {
    final manager = $$OutfitItemsTableTableManager(
      $_db,
      $_db.outfitItems,
    ).filter((f) => f.prendaId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ItemsTableFilterComposer extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Categoria, Categoria, int> get categoria =>
      $composableBuilder(
        column: $table.categoria,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get subcategoria => $composableBuilder(
    column: $table.subcategoria,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorPrincipal => $composableBuilder(
    column: $table.colorPrincipal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coloresSecundarios => $composableBuilder(
    column: $table.coloresSecundarios,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Set<Estacion>, Set<Estacion>, int>
  get estaciones => $composableBuilder(
    column: $table.estaciones,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get tempMin => $composableBuilder(
    column: $table.tempMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tempMax => $composableBuilder(
    column: $table.tempMax,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Estilo, Estilo, int> get estilo =>
      $composableBuilder(
        column: $table.estilo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get formalidad => $composableBuilder(
    column: $table.formalidad,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Disponibilidad, Disponibilidad, int>
  get disponibilidad => $composableBuilder(
    column: $table.disponibilidad,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaAlta => $composableBuilder(
    column: $table.fechaAlta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get vecesUsado => $composableBuilder(
    column: $table.vecesUsado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimoUso => $composableBuilder(
    column: $table.ultimoUso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get manga => $composableBuilder(
    column: $table.manga,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cuello => $composableBuilder(
    column: $table.cuello,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corte => $composableBuilder(
    column: $table.corte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ajuste => $composableBuilder(
    column: $table.ajuste,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cierre => $composableBuilder(
    column: $table.cierre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estampado => $composableBuilder(
    column: $table.estampado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get textura => $composableBuilder(
    column: $table.textura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get detalles => $composableBuilder(
    column: $table.detalles,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get usos => $composableBuilder(
    column: $table.usos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confianzaIA => $composableBuilder(
    column: $table.confianzaIA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get favorita => $composableBuilder(
    column: $table.favorita,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enDescarte => $composableBuilder(
    column: $table.enDescarte,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nivelCapa => $composableBuilder(
    column: $table.nivelCapa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rolEstructural => $composableBuilder(
    column: $table.rolEstructural,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estructura => $composableBuilder(
    column: $table.estructura,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get aislamiento => $composableBuilder(
    column: $table.aislamiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get solapa => $composableBuilder(
    column: $table.solapa,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modoUso => $composableBuilder(
    column: $table.modoUso,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get compatibilidadCapas => $composableBuilder(
    column: $table.compatibilidadCapas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origenAtributos => $composableBuilder(
    column: $table.origenAtributos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get confianzaAtributos => $composableBuilder(
    column: $table.confianzaAtributos,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitItemsRefs(
    Expression<bool> Function($$OutfitItemsTableFilterComposer f) f,
  ) {
    final $$OutfitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.prendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get categoria => $composableBuilder(
    column: $table.categoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategoria => $composableBuilder(
    column: $table.subcategoria,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorPrincipal => $composableBuilder(
    column: $table.colorPrincipal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coloresSecundarios => $composableBuilder(
    column: $table.coloresSecundarios,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estaciones => $composableBuilder(
    column: $table.estaciones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempMin => $composableBuilder(
    column: $table.tempMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempMax => $composableBuilder(
    column: $table.tempMax,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estilo => $composableBuilder(
    column: $table.estilo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formalidad => $composableBuilder(
    column: $table.formalidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get material => $composableBuilder(
    column: $table.material,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get disponibilidad => $composableBuilder(
    column: $table.disponibilidad,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbPath => $composableBuilder(
    column: $table.thumbPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaAlta => $composableBuilder(
    column: $table.fechaAlta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get vecesUsado => $composableBuilder(
    column: $table.vecesUsado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimoUso => $composableBuilder(
    column: $table.ultimoUso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get manga => $composableBuilder(
    column: $table.manga,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cuello => $composableBuilder(
    column: $table.cuello,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corte => $composableBuilder(
    column: $table.corte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ajuste => $composableBuilder(
    column: $table.ajuste,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cierre => $composableBuilder(
    column: $table.cierre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estampado => $composableBuilder(
    column: $table.estampado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get textura => $composableBuilder(
    column: $table.textura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get detalles => $composableBuilder(
    column: $table.detalles,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get usos => $composableBuilder(
    column: $table.usos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confianzaIA => $composableBuilder(
    column: $table.confianzaIA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get favorita => $composableBuilder(
    column: $table.favorita,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enDescarte => $composableBuilder(
    column: $table.enDescarte,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nivelCapa => $composableBuilder(
    column: $table.nivelCapa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rolEstructural => $composableBuilder(
    column: $table.rolEstructural,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estructura => $composableBuilder(
    column: $table.estructura,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get aislamiento => $composableBuilder(
    column: $table.aislamiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get solapa => $composableBuilder(
    column: $table.solapa,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modoUso => $composableBuilder(
    column: $table.modoUso,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get compatibilidadCapas => $composableBuilder(
    column: $table.compatibilidadCapas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origenAtributos => $composableBuilder(
    column: $table.origenAtributos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get confianzaAtributos => $composableBuilder(
    column: $table.confianzaAtributos,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemsTable> {
  $$ItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Categoria, int> get categoria =>
      $composableBuilder(column: $table.categoria, builder: (column) => column);

  GeneratedColumn<String> get subcategoria => $composableBuilder(
    column: $table.subcategoria,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorPrincipal => $composableBuilder(
    column: $table.colorPrincipal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coloresSecundarios => $composableBuilder(
    column: $table.coloresSecundarios,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Set<Estacion>, int> get estaciones =>
      $composableBuilder(
        column: $table.estaciones,
        builder: (column) => column,
      );

  GeneratedColumn<double> get tempMin =>
      $composableBuilder(column: $table.tempMin, builder: (column) => column);

  GeneratedColumn<double> get tempMax =>
      $composableBuilder(column: $table.tempMax, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Estilo, int> get estilo =>
      $composableBuilder(column: $table.estilo, builder: (column) => column);

  GeneratedColumn<int> get formalidad => $composableBuilder(
    column: $table.formalidad,
    builder: (column) => column,
  );

  GeneratedColumn<String> get material =>
      $composableBuilder(column: $table.material, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Disponibilidad, int> get disponibilidad =>
      $composableBuilder(
        column: $table.disponibilidad,
        builder: (column) => column,
      );

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<String> get thumbPath =>
      $composableBuilder(column: $table.thumbPath, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaAlta =>
      $composableBuilder(column: $table.fechaAlta, builder: (column) => column);

  GeneratedColumn<int> get vecesUsado => $composableBuilder(
    column: $table.vecesUsado,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimoUso =>
      $composableBuilder(column: $table.ultimoUso, builder: (column) => column);

  GeneratedColumn<String> get manga =>
      $composableBuilder(column: $table.manga, builder: (column) => column);

  GeneratedColumn<String> get cuello =>
      $composableBuilder(column: $table.cuello, builder: (column) => column);

  GeneratedColumn<String> get corte =>
      $composableBuilder(column: $table.corte, builder: (column) => column);

  GeneratedColumn<String> get ajuste =>
      $composableBuilder(column: $table.ajuste, builder: (column) => column);

  GeneratedColumn<String> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<String> get cierre =>
      $composableBuilder(column: $table.cierre, builder: (column) => column);

  GeneratedColumn<String> get estampado =>
      $composableBuilder(column: $table.estampado, builder: (column) => column);

  GeneratedColumn<String> get textura =>
      $composableBuilder(column: $table.textura, builder: (column) => column);

  GeneratedColumn<String> get detalles =>
      $composableBuilder(column: $table.detalles, builder: (column) => column);

  GeneratedColumn<String> get usos =>
      $composableBuilder(column: $table.usos, builder: (column) => column);

  GeneratedColumn<double> get confianzaIA => $composableBuilder(
    column: $table.confianzaIA,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get favorita =>
      $composableBuilder(column: $table.favorita, builder: (column) => column);

  GeneratedColumn<bool> get enDescarte => $composableBuilder(
    column: $table.enDescarte,
    builder: (column) => column,
  );

  GeneratedColumn<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nivelCapa =>
      $composableBuilder(column: $table.nivelCapa, builder: (column) => column);

  GeneratedColumn<String> get rolEstructural => $composableBuilder(
    column: $table.rolEstructural,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estructura => $composableBuilder(
    column: $table.estructura,
    builder: (column) => column,
  );

  GeneratedColumn<int> get aislamiento => $composableBuilder(
    column: $table.aislamiento,
    builder: (column) => column,
  );

  GeneratedColumn<String> get solapa =>
      $composableBuilder(column: $table.solapa, builder: (column) => column);

  GeneratedColumn<String> get modoUso =>
      $composableBuilder(column: $table.modoUso, builder: (column) => column);

  GeneratedColumn<String> get compatibilidadCapas => $composableBuilder(
    column: $table.compatibilidadCapas,
    builder: (column) => column,
  );

  GeneratedColumn<String> get origenAtributos => $composableBuilder(
    column: $table.origenAtributos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get confianzaAtributos => $composableBuilder(
    column: $table.confianzaAtributos,
    builder: (column) => column,
  );

  Expression<T> outfitItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.prendaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemsTable,
          Prenda,
          $$ItemsTableFilterComposer,
          $$ItemsTableOrderingComposer,
          $$ItemsTableAnnotationComposer,
          $$ItemsTableCreateCompanionBuilder,
          $$ItemsTableUpdateCompanionBuilder,
          (Prenda, $$ItemsTableReferences),
          Prenda,
          PrefetchHooks Function({bool outfitItemsRefs})
        > {
  $$ItemsTableTableManager(_$AppDatabase db, $ItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> nombre = const Value.absent(),
                Value<Categoria> categoria = const Value.absent(),
                Value<String> subcategoria = const Value.absent(),
                Value<String> colorPrincipal = const Value.absent(),
                Value<String> coloresSecundarios = const Value.absent(),
                Value<Set<Estacion>> estaciones = const Value.absent(),
                Value<double?> tempMin = const Value.absent(),
                Value<double?> tempMax = const Value.absent(),
                Value<Estilo> estilo = const Value.absent(),
                Value<int> formalidad = const Value.absent(),
                Value<String?> material = const Value.absent(),
                Value<Disponibilidad> disponibilidad = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<String?> thumbPath = const Value.absent(),
                Value<DateTime> fechaAlta = const Value.absent(),
                Value<int> vecesUsado = const Value.absent(),
                Value<DateTime?> ultimoUso = const Value.absent(),
                Value<String?> manga = const Value.absent(),
                Value<String?> cuello = const Value.absent(),
                Value<String?> corte = const Value.absent(),
                Value<String?> ajuste = const Value.absent(),
                Value<String?> longitud = const Value.absent(),
                Value<String?> cierre = const Value.absent(),
                Value<String?> estampado = const Value.absent(),
                Value<String?> textura = const Value.absent(),
                Value<String?> detalles = const Value.absent(),
                Value<String?> usos = const Value.absent(),
                Value<double?> confianzaIA = const Value.absent(),
                Value<bool> favorita = const Value.absent(),
                Value<bool> enDescarte = const Value.absent(),
                Value<int?> propietarioId = const Value.absent(),
                Value<int?> nivelCapa = const Value.absent(),
                Value<String?> rolEstructural = const Value.absent(),
                Value<String?> estructura = const Value.absent(),
                Value<int?> aislamiento = const Value.absent(),
                Value<String?> solapa = const Value.absent(),
                Value<String?> modoUso = const Value.absent(),
                Value<String?> compatibilidadCapas = const Value.absent(),
                Value<String?> origenAtributos = const Value.absent(),
                Value<String?> confianzaAtributos = const Value.absent(),
              }) => ItemsCompanion(
                id: id,
                nombre: nombre,
                categoria: categoria,
                subcategoria: subcategoria,
                colorPrincipal: colorPrincipal,
                coloresSecundarios: coloresSecundarios,
                estaciones: estaciones,
                tempMin: tempMin,
                tempMax: tempMax,
                estilo: estilo,
                formalidad: formalidad,
                material: material,
                disponibilidad: disponibilidad,
                fotoPath: fotoPath,
                thumbPath: thumbPath,
                fechaAlta: fechaAlta,
                vecesUsado: vecesUsado,
                ultimoUso: ultimoUso,
                manga: manga,
                cuello: cuello,
                corte: corte,
                ajuste: ajuste,
                longitud: longitud,
                cierre: cierre,
                estampado: estampado,
                textura: textura,
                detalles: detalles,
                usos: usos,
                confianzaIA: confianzaIA,
                favorita: favorita,
                enDescarte: enDescarte,
                propietarioId: propietarioId,
                nivelCapa: nivelCapa,
                rolEstructural: rolEstructural,
                estructura: estructura,
                aislamiento: aislamiento,
                solapa: solapa,
                modoUso: modoUso,
                compatibilidadCapas: compatibilidadCapas,
                origenAtributos: origenAtributos,
                confianzaAtributos: confianzaAtributos,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String nombre,
                required Categoria categoria,
                Value<String> subcategoria = const Value.absent(),
                required String colorPrincipal,
                Value<String> coloresSecundarios = const Value.absent(),
                Value<Set<Estacion>> estaciones = const Value.absent(),
                Value<double?> tempMin = const Value.absent(),
                Value<double?> tempMax = const Value.absent(),
                Value<Estilo> estilo = const Value.absent(),
                Value<int> formalidad = const Value.absent(),
                Value<String?> material = const Value.absent(),
                Value<Disponibilidad> disponibilidad = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<String?> thumbPath = const Value.absent(),
                Value<DateTime> fechaAlta = const Value.absent(),
                Value<int> vecesUsado = const Value.absent(),
                Value<DateTime?> ultimoUso = const Value.absent(),
                Value<String?> manga = const Value.absent(),
                Value<String?> cuello = const Value.absent(),
                Value<String?> corte = const Value.absent(),
                Value<String?> ajuste = const Value.absent(),
                Value<String?> longitud = const Value.absent(),
                Value<String?> cierre = const Value.absent(),
                Value<String?> estampado = const Value.absent(),
                Value<String?> textura = const Value.absent(),
                Value<String?> detalles = const Value.absent(),
                Value<String?> usos = const Value.absent(),
                Value<double?> confianzaIA = const Value.absent(),
                Value<bool> favorita = const Value.absent(),
                Value<bool> enDescarte = const Value.absent(),
                Value<int?> propietarioId = const Value.absent(),
                Value<int?> nivelCapa = const Value.absent(),
                Value<String?> rolEstructural = const Value.absent(),
                Value<String?> estructura = const Value.absent(),
                Value<int?> aislamiento = const Value.absent(),
                Value<String?> solapa = const Value.absent(),
                Value<String?> modoUso = const Value.absent(),
                Value<String?> compatibilidadCapas = const Value.absent(),
                Value<String?> origenAtributos = const Value.absent(),
                Value<String?> confianzaAtributos = const Value.absent(),
              }) => ItemsCompanion.insert(
                id: id,
                nombre: nombre,
                categoria: categoria,
                subcategoria: subcategoria,
                colorPrincipal: colorPrincipal,
                coloresSecundarios: coloresSecundarios,
                estaciones: estaciones,
                tempMin: tempMin,
                tempMax: tempMax,
                estilo: estilo,
                formalidad: formalidad,
                material: material,
                disponibilidad: disponibilidad,
                fotoPath: fotoPath,
                thumbPath: thumbPath,
                fechaAlta: fechaAlta,
                vecesUsado: vecesUsado,
                ultimoUso: ultimoUso,
                manga: manga,
                cuello: cuello,
                corte: corte,
                ajuste: ajuste,
                longitud: longitud,
                cierre: cierre,
                estampado: estampado,
                textura: textura,
                detalles: detalles,
                usos: usos,
                confianzaIA: confianzaIA,
                favorita: favorita,
                enDescarte: enDescarte,
                propietarioId: propietarioId,
                nivelCapa: nivelCapa,
                rolEstructural: rolEstructural,
                estructura: estructura,
                aislamiento: aislamiento,
                solapa: solapa,
                modoUso: modoUso,
                compatibilidadCapas: compatibilidadCapas,
                origenAtributos: origenAtributos,
                confianzaAtributos: confianzaAtributos,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemsTable, Prenda>(table),
                  $$ItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (outfitItemsRefs) db.outfitItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (outfitItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Prenda,
                      $ItemsTable,
                      ItemDeConjunto,
                      $OutfitItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$ItemsTableReferences
                          ._outfitItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ItemsTableReferences(db, table, p0).outfitItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'prenda_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemsTable,
      Prenda,
      $$ItemsTableFilterComposer,
      $$ItemsTableOrderingComposer,
      $$ItemsTableAnnotationComposer,
      $$ItemsTableCreateCompanionBuilder,
      $$ItemsTableUpdateCompanionBuilder,
      (Prenda, $$ItemsTableReferences),
      Prenda,
      PrefetchHooks Function({bool outfitItemsRefs})
    >;
typedef $$OutfitsTableCreateCompanionBuilder = OutfitsCompanion Function({
  Value<int> id,
  required DateTime fecha,
  Value<int?> propietarioId,
  Value<bool> aceptado,
  Value<bool> planificado,
  Value<Ocasion> ocasion,
  Value<double?> tempReal,
  Value<double?> sensacion,
  Value<String> condicion,
  Value<String> nota,
});
typedef $$OutfitsTableUpdateCompanionBuilder = OutfitsCompanion Function({
  Value<int> id,
  Value<DateTime> fecha,
  Value<int?> propietarioId,
  Value<bool> aceptado,
  Value<bool> planificado,
  Value<Ocasion> ocasion,
  Value<double?> tempReal,
  Value<double?> sensacion,
  Value<String> condicion,
  Value<String> nota,
});

final class $$OutfitsTableReferences
    extends BaseReferences<_$AppDatabase, $OutfitsTable, Conjunto> {
  $$OutfitsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$OutfitItemsTable, List<ItemDeConjunto>>
  _outfitItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.outfitItems,
    aliasName: 'outfits__id__outfit_items__conjunto_id',
  );

  $$OutfitItemsTableProcessedTableManager get outfitItemsRefs {
    final manager = $$OutfitItemsTableTableManager(
      $_db,
      $_db.outfitItems,
    ).filter((f) => f.conjuntoId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_outfitItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$OutfitsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get aceptado => $composableBuilder(
    column: $table.aceptado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get planificado => $composableBuilder(
    column: $table.planificado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Ocasion, Ocasion, int> get ocasion =>
      $composableBuilder(
        column: $table.ocasion,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<double> get tempReal => $composableBuilder(
    column: $table.tempReal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sensacion => $composableBuilder(
    column: $table.sensacion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get condicion => $composableBuilder(
    column: $table.condicion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> outfitItemsRefs(
    Expression<bool> Function($$OutfitItemsTableFilterComposer f) f,
  ) {
    final $$OutfitItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.conjuntoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableFilterComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get aceptado => $composableBuilder(
    column: $table.aceptado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get planificado => $composableBuilder(
    column: $table.planificado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ocasion => $composableBuilder(
    column: $table.ocasion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempReal => $composableBuilder(
    column: $table.tempReal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sensacion => $composableBuilder(
    column: $table.sensacion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get condicion => $composableBuilder(
    column: $table.condicion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nota => $composableBuilder(
    column: $table.nota,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutfitsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitsTable> {
  $$OutfitsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get aceptado =>
      $composableBuilder(column: $table.aceptado, builder: (column) => column);

  GeneratedColumn<bool> get planificado => $composableBuilder(
    column: $table.planificado,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Ocasion, int> get ocasion =>
      $composableBuilder(column: $table.ocasion, builder: (column) => column);

  GeneratedColumn<double> get tempReal =>
      $composableBuilder(column: $table.tempReal, builder: (column) => column);

  GeneratedColumn<double> get sensacion =>
      $composableBuilder(column: $table.sensacion, builder: (column) => column);

  GeneratedColumn<String> get condicion =>
      $composableBuilder(column: $table.condicion, builder: (column) => column);

  GeneratedColumn<String> get nota =>
      $composableBuilder(column: $table.nota, builder: (column) => column);

  Expression<T> outfitItemsRefs<T extends Object>(
    Expression<T> Function($$OutfitItemsTableAnnotationComposer a) f,
  ) {
    final $$OutfitItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.outfitItems,
      getReferencedColumn: (t) => t.conjuntoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfitItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$OutfitsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutfitsTable,
          Conjunto,
          $$OutfitsTableFilterComposer,
          $$OutfitsTableOrderingComposer,
          $$OutfitsTableAnnotationComposer,
          $$OutfitsTableCreateCompanionBuilder,
          $$OutfitsTableUpdateCompanionBuilder,
          (Conjunto, $$OutfitsTableReferences),
          Conjunto,
          PrefetchHooks Function({bool outfitItemsRefs})
        > {
  $$OutfitsTableTableManager(_$AppDatabase db, $OutfitsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<int?> propietarioId = const Value.absent(),
                Value<bool> aceptado = const Value.absent(),
                Value<bool> planificado = const Value.absent(),
                Value<Ocasion> ocasion = const Value.absent(),
                Value<double?> tempReal = const Value.absent(),
                Value<double?> sensacion = const Value.absent(),
                Value<String> condicion = const Value.absent(),
                Value<String> nota = const Value.absent(),
              }) => OutfitsCompanion(
                id: id,
                fecha: fecha,
                propietarioId: propietarioId,
                aceptado: aceptado,
                planificado: planificado,
                ocasion: ocasion,
                tempReal: tempReal,
                sensacion: sensacion,
                condicion: condicion,
                nota: nota,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime fecha,
                Value<int?> propietarioId = const Value.absent(),
                Value<bool> aceptado = const Value.absent(),
                Value<bool> planificado = const Value.absent(),
                Value<Ocasion> ocasion = const Value.absent(),
                Value<double?> tempReal = const Value.absent(),
                Value<double?> sensacion = const Value.absent(),
                Value<String> condicion = const Value.absent(),
                Value<String> nota = const Value.absent(),
              }) => OutfitsCompanion.insert(
                id: id,
                fecha: fecha,
                propietarioId: propietarioId,
                aceptado: aceptado,
                planificado: planificado,
                ocasion: ocasion,
                tempReal: tempReal,
                sensacion: sensacion,
                condicion: condicion,
                nota: nota,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitsTable, Conjunto>(table),
                  $$OutfitsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({outfitItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (outfitItemsRefs) db.outfitItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (outfitItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Conjunto,
                      $OutfitsTable,
                      ItemDeConjunto,
                      $OutfitItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$OutfitsTableReferences
                          ._outfitItemsRefsTable(db),
                      managerFromTypedResult: (p0) => $$OutfitsTableReferences(
                        db,
                        table,
                        p0,
                      ).outfitItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'conjunto_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$OutfitsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutfitsTable,
      Conjunto,
      $$OutfitsTableFilterComposer,
      $$OutfitsTableOrderingComposer,
      $$OutfitsTableAnnotationComposer,
      $$OutfitsTableCreateCompanionBuilder,
      $$OutfitsTableUpdateCompanionBuilder,
      (Conjunto, $$OutfitsTableReferences),
      Conjunto,
      PrefetchHooks Function({bool outfitItemsRefs})
    >;
typedef $$OutfitItemsTableCreateCompanionBuilder =
    OutfitItemsCompanion Function({
      Value<int> id,
      required int conjuntoId,
      required int prendaId,
      required Rol rol,
    });
typedef $$OutfitItemsTableUpdateCompanionBuilder =
    OutfitItemsCompanion Function({
      Value<int> id,
      Value<int> conjuntoId,
      Value<int> prendaId,
      Value<Rol> rol,
    });

final class $$OutfitItemsTableReferences
    extends BaseReferences<_$AppDatabase, $OutfitItemsTable, ItemDeConjunto> {
  $$OutfitItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $OutfitsTable _conjuntoIdTable(_$AppDatabase db) =>
      db.outfits.createAlias('outfit_items__conjunto_id__outfits__id');

  $$OutfitsTableProcessedTableManager get conjuntoId {
    final $_column = $_itemColumn<int>('conjunto_id')!;

    final manager = $$OutfitsTableTableManager(
      $_db,
      $_db.outfits,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_conjuntoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ItemsTable _prendaIdTable(_$AppDatabase db) =>
      db.items.createAlias('outfit_items__prenda_id__items__id');

  $$ItemsTableProcessedTableManager get prendaId {
    final $_column = $_itemColumn<int>('prenda_id')!;

    final manager = $$ItemsTableTableManager(
      $_db,
      $_db.items,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_prendaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$OutfitItemsTableFilterComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Rol, Rol, int> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$OutfitsTableFilterComposer get conjuntoId {
    final $$OutfitsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conjuntoId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableFilterComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableFilterComposer get prendaId {
    final $$ItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prendaId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableFilterComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rol => $composableBuilder(
    column: $table.rol,
    builder: (column) => ColumnOrderings(column),
  );

  $$OutfitsTableOrderingComposer get conjuntoId {
    final $$OutfitsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conjuntoId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableOrderingComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableOrderingComposer get prendaId {
    final $$ItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prendaId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableOrderingComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutfitItemsTable> {
  $$OutfitItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Rol, int> get rol =>
      $composableBuilder(column: $table.rol, builder: (column) => column);

  $$OutfitsTableAnnotationComposer get conjuntoId {
    final $$OutfitsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.conjuntoId,
      referencedTable: $db.outfits,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$OutfitsTableAnnotationComposer(
            $db: $db,
            $table: $db.outfits,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ItemsTableAnnotationComposer get prendaId {
    final $$ItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.prendaId,
      referencedTable: $db.items,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.items,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$OutfitItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OutfitItemsTable,
          ItemDeConjunto,
          $$OutfitItemsTableFilterComposer,
          $$OutfitItemsTableOrderingComposer,
          $$OutfitItemsTableAnnotationComposer,
          $$OutfitItemsTableCreateCompanionBuilder,
          $$OutfitItemsTableUpdateCompanionBuilder,
          (ItemDeConjunto, $$OutfitItemsTableReferences),
          ItemDeConjunto,
          PrefetchHooks Function({bool conjuntoId, bool prendaId})
        > {
  $$OutfitItemsTableTableManager(_$AppDatabase db, $OutfitItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutfitItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutfitItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutfitItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> conjuntoId = const Value.absent(),
                Value<int> prendaId = const Value.absent(),
                Value<Rol> rol = const Value.absent(),
              }) => OutfitItemsCompanion(
                id: id,
                conjuntoId: conjuntoId,
                prendaId: prendaId,
                rol: rol,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int conjuntoId,
                required int prendaId,
                required Rol rol,
              }) => OutfitItemsCompanion.insert(
                id: id,
                conjuntoId: conjuntoId,
                prendaId: prendaId,
                rol: rol,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutfitItemsTable, ItemDeConjunto>(table),
                  $$OutfitItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({conjuntoId = false, prendaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (conjuntoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.conjuntoId,
                        referencedTable: $$OutfitItemsTableReferences
                            ._conjuntoIdTable(db),
                        referencedColumn: $$OutfitItemsTableReferences
                            ._conjuntoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (prendaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.prendaId,
                        referencedTable: $$OutfitItemsTableReferences
                            ._prendaIdTable(db),
                        referencedColumn: $$OutfitItemsTableReferences
                            ._prendaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$OutfitItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OutfitItemsTable,
      ItemDeConjunto,
      $$OutfitItemsTableFilterComposer,
      $$OutfitItemsTableOrderingComposer,
      $$OutfitItemsTableAnnotationComposer,
      $$OutfitItemsTableCreateCompanionBuilder,
      $$OutfitItemsTableUpdateCompanionBuilder,
      (ItemDeConjunto, $$OutfitItemsTableReferences),
      ItemDeConjunto,
      PrefetchHooks Function({bool conjuntoId, bool prendaId})
    >;
typedef $$AjustesTableCreateCompanionBuilder = AjustesCompanion Function({
  required String clave,
  required String valor,
  Value<int> rowid,
});
typedef $$AjustesTableUpdateCompanionBuilder = AjustesCompanion Function({
  Value<String> clave,
  Value<String> valor,
  Value<int> rowid,
});

class $$AjustesTableFilterComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesTableOrderingComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valor => $composableBuilder(
    column: $table.valor,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesTableAnnotationComposer
    extends Composer<_$AppDatabase, $AjustesTable> {
  $$AjustesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get valor =>
      $composableBuilder(column: $table.valor, builder: (column) => column);
}

class $$AjustesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AjustesTable,
          Ajuste,
          $$AjustesTableFilterComposer,
          $$AjustesTableOrderingComposer,
          $$AjustesTableAnnotationComposer,
          $$AjustesTableCreateCompanionBuilder,
          $$AjustesTableUpdateCompanionBuilder,
          (Ajuste, BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>),
          Ajuste,
          PrefetchHooks Function()
        > {
  $$AjustesTableTableManager(_$AppDatabase db, $AjustesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> clave = const Value.absent(),
            Value<String> valor = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => AjustesCompanion(clave: clave, valor: valor, rowid: rowid),
          createCompanionCallback:
              ({
                required String clave,
                required String valor,
                Value<int> rowid = const Value.absent(),
              }) => AjustesCompanion.insert(
                clave: clave,
                valor: valor,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AjustesTable, Ajuste>(table),
                  BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AjustesTable,
      Ajuste,
      $$AjustesTableFilterComposer,
      $$AjustesTableOrderingComposer,
      $$AjustesTableAnnotationComposer,
      $$AjustesTableCreateCompanionBuilder,
      $$AjustesTableUpdateCompanionBuilder,
      (Ajuste, BaseReferences<_$AppDatabase, $AjustesTable, Ajuste>),
      Ajuste,
      PrefetchHooks Function()
    >;
typedef $$MeteoCacheTableCreateCompanionBuilder = MeteoCacheCompanion Function({
  required String clave,
  required String datos,
  required DateTime actualizado,
  required double latitud,
  required double longitud,
  required String lugar,
  Value<int> rowid,
});
typedef $$MeteoCacheTableUpdateCompanionBuilder = MeteoCacheCompanion Function({
  Value<String> clave,
  Value<String> datos,
  Value<DateTime> actualizado,
  Value<double> latitud,
  Value<double> longitud,
  Value<String> lugar,
  Value<int> rowid,
});

class $$MeteoCacheTableFilterComposer
    extends Composer<_$AppDatabase, $MeteoCacheTable> {
  $$MeteoCacheTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lugar => $composableBuilder(
    column: $table.lugar,
    builder: (column) => ColumnFilters(column),
  );
}

class $$MeteoCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $MeteoCacheTable> {
  $$MeteoCacheTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get clave => $composableBuilder(
    column: $table.clave,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get datos => $composableBuilder(
    column: $table.datos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitud => $composableBuilder(
    column: $table.latitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitud => $composableBuilder(
    column: $table.longitud,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lugar => $composableBuilder(
    column: $table.lugar,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MeteoCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeteoCacheTable> {
  $$MeteoCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get clave =>
      $composableBuilder(column: $table.clave, builder: (column) => column);

  GeneratedColumn<String> get datos =>
      $composableBuilder(column: $table.datos, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitud =>
      $composableBuilder(column: $table.latitud, builder: (column) => column);

  GeneratedColumn<double> get longitud =>
      $composableBuilder(column: $table.longitud, builder: (column) => column);

  GeneratedColumn<String> get lugar =>
      $composableBuilder(column: $table.lugar, builder: (column) => column);
}

class $$MeteoCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeteoCacheTable,
          RegistroMeteo,
          $$MeteoCacheTableFilterComposer,
          $$MeteoCacheTableOrderingComposer,
          $$MeteoCacheTableAnnotationComposer,
          $$MeteoCacheTableCreateCompanionBuilder,
          $$MeteoCacheTableUpdateCompanionBuilder,
          (
            RegistroMeteo,
            BaseReferences<_$AppDatabase, $MeteoCacheTable, RegistroMeteo>,
          ),
          RegistroMeteo,
          PrefetchHooks Function()
        > {
  $$MeteoCacheTableTableManager(_$AppDatabase db, $MeteoCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeteoCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeteoCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeteoCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> clave = const Value.absent(),
                Value<String> datos = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
                Value<double> latitud = const Value.absent(),
                Value<double> longitud = const Value.absent(),
                Value<String> lugar = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeteoCacheCompanion(
                clave: clave,
                datos: datos,
                actualizado: actualizado,
                latitud: latitud,
                longitud: longitud,
                lugar: lugar,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String clave,
                required String datos,
                required DateTime actualizado,
                required double latitud,
                required double longitud,
                required String lugar,
                Value<int> rowid = const Value.absent(),
              }) => MeteoCacheCompanion.insert(
                clave: clave,
                datos: datos,
                actualizado: actualizado,
                latitud: latitud,
                longitud: longitud,
                lugar: lugar,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeteoCacheTable, RegistroMeteo>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MeteoCacheTable,
                    RegistroMeteo
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MeteoCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeteoCacheTable,
      RegistroMeteo,
      $$MeteoCacheTableFilterComposer,
      $$MeteoCacheTableOrderingComposer,
      $$MeteoCacheTableAnnotationComposer,
      $$MeteoCacheTableCreateCompanionBuilder,
      $$MeteoCacheTableUpdateCompanionBuilder,
      (
        RegistroMeteo,
        BaseReferences<_$AppDatabase, $MeteoCacheTable, RegistroMeteo>,
      ),
      RegistroMeteo,
      PrefetchHooks Function()
    >;
typedef $$ValoracionesTableCreateCompanionBuilder =
    ValoracionesCompanion Function({
      Value<int> id,
      Value<int?> propietarioId,
      required DateTime fecha,
      required String idsPrendas,
      required ValoracionOutfit valoracion,
    });
typedef $$ValoracionesTableUpdateCompanionBuilder =
    ValoracionesCompanion Function({
      Value<int> id,
      Value<int?> propietarioId,
      Value<DateTime> fecha,
      Value<String> idsPrendas,
      Value<ValoracionOutfit> valoracion,
    });

class $$ValoracionesTableFilterComposer
    extends Composer<_$AppDatabase, $ValoracionesTable> {
  $$ValoracionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get idsPrendas => $composableBuilder(
    column: $table.idsPrendas,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ValoracionOutfit, ValoracionOutfit, int>
  get valoracion => $composableBuilder(
    column: $table.valoracion,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$ValoracionesTableOrderingComposer
    extends Composer<_$AppDatabase, $ValoracionesTable> {
  $$ValoracionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fecha => $composableBuilder(
    column: $table.fecha,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get idsPrendas => $composableBuilder(
    column: $table.idsPrendas,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get valoracion => $composableBuilder(
    column: $table.valoracion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ValoracionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ValoracionesTable> {
  $$ValoracionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get propietarioId => $composableBuilder(
    column: $table.propietarioId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get fecha =>
      $composableBuilder(column: $table.fecha, builder: (column) => column);

  GeneratedColumn<String> get idsPrendas => $composableBuilder(
    column: $table.idsPrendas,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<ValoracionOutfit, int> get valoracion =>
      $composableBuilder(
        column: $table.valoracion,
        builder: (column) => column,
      );
}

class $$ValoracionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ValoracionesTable,
          Valoracion,
          $$ValoracionesTableFilterComposer,
          $$ValoracionesTableOrderingComposer,
          $$ValoracionesTableAnnotationComposer,
          $$ValoracionesTableCreateCompanionBuilder,
          $$ValoracionesTableUpdateCompanionBuilder,
          (
            Valoracion,
            BaseReferences<_$AppDatabase, $ValoracionesTable, Valoracion>,
          ),
          Valoracion,
          PrefetchHooks Function()
        > {
  $$ValoracionesTableTableManager(_$AppDatabase db, $ValoracionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ValoracionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ValoracionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ValoracionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> propietarioId = const Value.absent(),
                Value<DateTime> fecha = const Value.absent(),
                Value<String> idsPrendas = const Value.absent(),
                Value<ValoracionOutfit> valoracion = const Value.absent(),
              }) => ValoracionesCompanion(
                id: id,
                propietarioId: propietarioId,
                fecha: fecha,
                idsPrendas: idsPrendas,
                valoracion: valoracion,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> propietarioId = const Value.absent(),
                required DateTime fecha,
                required String idsPrendas,
                required ValoracionOutfit valoracion,
              }) => ValoracionesCompanion.insert(
                id: id,
                propietarioId: propietarioId,
                fecha: fecha,
                idsPrendas: idsPrendas,
                valoracion: valoracion,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ValoracionesTable, Valoracion>(table),
                  BaseReferences<_$AppDatabase, $ValoracionesTable, Valoracion>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ValoracionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ValoracionesTable,
      Valoracion,
      $$ValoracionesTableFilterComposer,
      $$ValoracionesTableOrderingComposer,
      $$ValoracionesTableAnnotationComposer,
      $$ValoracionesTableCreateCompanionBuilder,
      $$ValoracionesTableUpdateCompanionBuilder,
      (
        Valoracion,
        BaseReferences<_$AppDatabase, $ValoracionesTable, Valoracion>,
      ),
      Valoracion,
      PrefetchHooks Function()
    >;
typedef $$AvataresTableCreateCompanionBuilder = AvataresCompanion Function({
  Value<int> id,
  required double alturaCm,
  Value<double?> pechoCm,
  Value<double?> cinturaCm,
  Value<double?> caderaCm,
  Value<double?> hombrosCm,
  Value<double?> mangaCm,
  Value<double?> piernaCm,
  Value<String> origenes,
  Value<bool> consentimiento,
  Value<DateTime> creado,
  Value<DateTime> actualizado,
});
typedef $$AvataresTableUpdateCompanionBuilder = AvataresCompanion Function({
  Value<int> id,
  Value<double> alturaCm,
  Value<double?> pechoCm,
  Value<double?> cinturaCm,
  Value<double?> caderaCm,
  Value<double?> hombrosCm,
  Value<double?> mangaCm,
  Value<double?> piernaCm,
  Value<String> origenes,
  Value<bool> consentimiento,
  Value<DateTime> creado,
  Value<DateTime> actualizado,
});

class $$AvataresTableFilterComposer
    extends Composer<_$AppDatabase, $AvataresTable> {
  $$AvataresTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alturaCm => $composableBuilder(
    column: $table.alturaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pechoCm => $composableBuilder(
    column: $table.pechoCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cinturaCm => $composableBuilder(
    column: $table.cinturaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caderaCm => $composableBuilder(
    column: $table.caderaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get hombrosCm => $composableBuilder(
    column: $table.hombrosCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get mangaCm => $composableBuilder(
    column: $table.mangaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get piernaCm => $composableBuilder(
    column: $table.piernaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get origenes => $composableBuilder(
    column: $table.origenes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get consentimiento => $composableBuilder(
    column: $table.consentimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AvataresTableOrderingComposer
    extends Composer<_$AppDatabase, $AvataresTable> {
  $$AvataresTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alturaCm => $composableBuilder(
    column: $table.alturaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pechoCm => $composableBuilder(
    column: $table.pechoCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cinturaCm => $composableBuilder(
    column: $table.cinturaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caderaCm => $composableBuilder(
    column: $table.caderaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get hombrosCm => $composableBuilder(
    column: $table.hombrosCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get mangaCm => $composableBuilder(
    column: $table.mangaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get piernaCm => $composableBuilder(
    column: $table.piernaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get origenes => $composableBuilder(
    column: $table.origenes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get consentimiento => $composableBuilder(
    column: $table.consentimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AvataresTableAnnotationComposer
    extends Composer<_$AppDatabase, $AvataresTable> {
  $$AvataresTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get alturaCm =>
      $composableBuilder(column: $table.alturaCm, builder: (column) => column);

  GeneratedColumn<double> get pechoCm =>
      $composableBuilder(column: $table.pechoCm, builder: (column) => column);

  GeneratedColumn<double> get cinturaCm =>
      $composableBuilder(column: $table.cinturaCm, builder: (column) => column);

  GeneratedColumn<double> get caderaCm =>
      $composableBuilder(column: $table.caderaCm, builder: (column) => column);

  GeneratedColumn<double> get hombrosCm =>
      $composableBuilder(column: $table.hombrosCm, builder: (column) => column);

  GeneratedColumn<double> get mangaCm =>
      $composableBuilder(column: $table.mangaCm, builder: (column) => column);

  GeneratedColumn<double> get piernaCm =>
      $composableBuilder(column: $table.piernaCm, builder: (column) => column);

  GeneratedColumn<String> get origenes =>
      $composableBuilder(column: $table.origenes, builder: (column) => column);

  GeneratedColumn<bool> get consentimiento => $composableBuilder(
    column: $table.consentimiento,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creado =>
      $composableBuilder(column: $table.creado, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => column,
  );
}

class $$AvataresTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AvataresTable,
          Avatar,
          $$AvataresTableFilterComposer,
          $$AvataresTableOrderingComposer,
          $$AvataresTableAnnotationComposer,
          $$AvataresTableCreateCompanionBuilder,
          $$AvataresTableUpdateCompanionBuilder,
          (Avatar, BaseReferences<_$AppDatabase, $AvataresTable, Avatar>),
          Avatar,
          PrefetchHooks Function()
        > {
  $$AvataresTableTableManager(_$AppDatabase db, $AvataresTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvataresTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AvataresTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AvataresTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> alturaCm = const Value.absent(),
                Value<double?> pechoCm = const Value.absent(),
                Value<double?> cinturaCm = const Value.absent(),
                Value<double?> caderaCm = const Value.absent(),
                Value<double?> hombrosCm = const Value.absent(),
                Value<double?> mangaCm = const Value.absent(),
                Value<double?> piernaCm = const Value.absent(),
                Value<String> origenes = const Value.absent(),
                Value<bool> consentimiento = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
              }) => AvataresCompanion(
                id: id,
                alturaCm: alturaCm,
                pechoCm: pechoCm,
                cinturaCm: cinturaCm,
                caderaCm: caderaCm,
                hombrosCm: hombrosCm,
                mangaCm: mangaCm,
                piernaCm: piernaCm,
                origenes: origenes,
                consentimiento: consentimiento,
                creado: creado,
                actualizado: actualizado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double alturaCm,
                Value<double?> pechoCm = const Value.absent(),
                Value<double?> cinturaCm = const Value.absent(),
                Value<double?> caderaCm = const Value.absent(),
                Value<double?> hombrosCm = const Value.absent(),
                Value<double?> mangaCm = const Value.absent(),
                Value<double?> piernaCm = const Value.absent(),
                Value<String> origenes = const Value.absent(),
                Value<bool> consentimiento = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
              }) => AvataresCompanion.insert(
                id: id,
                alturaCm: alturaCm,
                pechoCm: pechoCm,
                cinturaCm: cinturaCm,
                caderaCm: caderaCm,
                hombrosCm: hombrosCm,
                mangaCm: mangaCm,
                piernaCm: piernaCm,
                origenes: origenes,
                consentimiento: consentimiento,
                creado: creado,
                actualizado: actualizado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AvataresTable, Avatar>(table),
                  BaseReferences<_$AppDatabase, $AvataresTable, Avatar>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AvataresTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AvataresTable,
      Avatar,
      $$AvataresTableFilterComposer,
      $$AvataresTableOrderingComposer,
      $$AvataresTableAnnotationComposer,
      $$AvataresTableCreateCompanionBuilder,
      $$AvataresTableUpdateCompanionBuilder,
      (Avatar, BaseReferences<_$AppDatabase, $AvataresTable, Avatar>),
      Avatar,
      PrefetchHooks Function()
    >;
typedef $$AvatarFotosTableCreateCompanionBuilder =
    AvatarFotosCompanion Function({
      Value<int> id,
      required String angulo,
      required String fotoPath,
      Value<String?> poseJson,
      Value<DateTime> creado,
    });
typedef $$AvatarFotosTableUpdateCompanionBuilder =
    AvatarFotosCompanion Function({
      Value<int> id,
      Value<String> angulo,
      Value<String> fotoPath,
      Value<String?> poseJson,
      Value<DateTime> creado,
    });

class $$AvatarFotosTableFilterComposer
    extends Composer<_$AppDatabase, $AvatarFotosTable> {
  $$AvatarFotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get angulo => $composableBuilder(
    column: $table.angulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get poseJson => $composableBuilder(
    column: $table.poseJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AvatarFotosTableOrderingComposer
    extends Composer<_$AppDatabase, $AvatarFotosTable> {
  $$AvatarFotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get angulo => $composableBuilder(
    column: $table.angulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get poseJson => $composableBuilder(
    column: $table.poseJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AvatarFotosTableAnnotationComposer
    extends Composer<_$AppDatabase, $AvatarFotosTable> {
  $$AvatarFotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get angulo =>
      $composableBuilder(column: $table.angulo, builder: (column) => column);

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<String> get poseJson =>
      $composableBuilder(column: $table.poseJson, builder: (column) => column);

  GeneratedColumn<DateTime> get creado =>
      $composableBuilder(column: $table.creado, builder: (column) => column);
}

class $$AvatarFotosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AvatarFotosTable,
          AvatarFoto,
          $$AvatarFotosTableFilterComposer,
          $$AvatarFotosTableOrderingComposer,
          $$AvatarFotosTableAnnotationComposer,
          $$AvatarFotosTableCreateCompanionBuilder,
          $$AvatarFotosTableUpdateCompanionBuilder,
          (
            AvatarFoto,
            BaseReferences<_$AppDatabase, $AvatarFotosTable, AvatarFoto>,
          ),
          AvatarFoto,
          PrefetchHooks Function()
        > {
  $$AvatarFotosTableTableManager(_$AppDatabase db, $AvatarFotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AvatarFotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AvatarFotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AvatarFotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> angulo = const Value.absent(),
                Value<String> fotoPath = const Value.absent(),
                Value<String?> poseJson = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
              }) => AvatarFotosCompanion(
                id: id,
                angulo: angulo,
                fotoPath: fotoPath,
                poseJson: poseJson,
                creado: creado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String angulo,
                required String fotoPath,
                Value<String?> poseJson = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
              }) => AvatarFotosCompanion.insert(
                id: id,
                angulo: angulo,
                fotoPath: fotoPath,
                poseJson: poseJson,
                creado: creado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AvatarFotosTable, AvatarFoto>(table),
                  BaseReferences<_$AppDatabase, $AvatarFotosTable, AvatarFoto>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AvatarFotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AvatarFotosTable,
      AvatarFoto,
      $$AvatarFotosTableFilterComposer,
      $$AvatarFotosTableOrderingComposer,
      $$AvatarFotosTableAnnotationComposer,
      $$AvatarFotosTableCreateCompanionBuilder,
      $$AvatarFotosTableUpdateCompanionBuilder,
      (
        AvatarFoto,
        BaseReferences<_$AppDatabase, $AvatarFotosTable, AvatarFoto>,
      ),
      AvatarFoto,
      PrefetchHooks Function()
    >;
typedef $$UsuariosTableCreateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  required String username,
  required String email,
  required String passwordHash,
  required String passwordSalt,
  Value<int> passwordIteraciones,
  Value<String?> recoveryHash,
  Value<String?> recoverySalt,
  Value<bool> emailVerificado,
  Value<DateTime> creado,
  Value<DateTime> actualizado,
});
typedef $$UsuariosTableUpdateCompanionBuilder = UsuariosCompanion Function({
  Value<int> id,
  Value<String> username,
  Value<String> email,
  Value<String> passwordHash,
  Value<String> passwordSalt,
  Value<int> passwordIteraciones,
  Value<String?> recoveryHash,
  Value<String?> recoverySalt,
  Value<bool> emailVerificado,
  Value<DateTime> creado,
  Value<DateTime> actualizado,
});

final class $$UsuariosTableReferences
    extends BaseReferences<_$AppDatabase, $UsuariosTable, Usuario> {
  $$UsuariosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PerfilesTable, List<PerfilUsuario>>
  _perfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.perfiles,
    aliasName: 'usuarios__id__perfiles__usuario_id',
  );

  $$PerfilesTableProcessedTableManager get perfilesRefs {
    final manager = $$PerfilesTableTableManager(
      $_db,
      $_db.perfiles,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_perfilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SesionesTable, List<Sesion>> _sesionesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sesiones,
    aliasName: 'usuarios__id__sesiones__usuario_id',
  );

  $$SesionesTableProcessedTableManager get sesionesRefs {
    final manager = $$SesionesTableTableManager(
      $_db,
      $_db.sesiones,
    ).filter((f) => f.usuarioId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_sesionesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsuariosTableFilterComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordSalt => $composableBuilder(
    column: $table.passwordSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passwordIteraciones => $composableBuilder(
    column: $table.passwordIteraciones,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recoveryHash => $composableBuilder(
    column: $table.recoveryHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recoverySalt => $composableBuilder(
    column: $table.recoverySalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get emailVerificado => $composableBuilder(
    column: $table.emailVerificado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> perfilesRefs(
    Expression<bool> Function($$PerfilesTableFilterComposer f) f,
  ) {
    final $$PerfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilesTableFilterComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> sesionesRefs(
    Expression<bool> Function($$SesionesTableFilterComposer f) f,
  ) {
    final $$SesionesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sesiones,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SesionesTableFilterComposer(
            $db: $db,
            $table: $db.sesiones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableOrderingComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordSalt => $composableBuilder(
    column: $table.passwordSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passwordIteraciones => $composableBuilder(
    column: $table.passwordIteraciones,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recoveryHash => $composableBuilder(
    column: $table.recoveryHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recoverySalt => $composableBuilder(
    column: $table.recoverySalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get emailVerificado => $composableBuilder(
    column: $table.emailVerificado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsuariosTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsuariosTable> {
  $$UsuariosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get passwordSalt => $composableBuilder(
    column: $table.passwordSalt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get passwordIteraciones => $composableBuilder(
    column: $table.passwordIteraciones,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recoveryHash => $composableBuilder(
    column: $table.recoveryHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recoverySalt => $composableBuilder(
    column: $table.recoverySalt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get emailVerificado => $composableBuilder(
    column: $table.emailVerificado,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get creado =>
      $composableBuilder(column: $table.creado, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => column,
  );

  Expression<T> perfilesRefs<T extends Object>(
    Expression<T> Function($$PerfilesTableAnnotationComposer a) f,
  ) {
    final $$PerfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.perfiles,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.perfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> sesionesRefs<T extends Object>(
    Expression<T> Function($$SesionesTableAnnotationComposer a) f,
  ) {
    final $$SesionesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sesiones,
      getReferencedColumn: (t) => t.usuarioId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SesionesTableAnnotationComposer(
            $db: $db,
            $table: $db.sesiones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsuariosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsuariosTable,
          Usuario,
          $$UsuariosTableFilterComposer,
          $$UsuariosTableOrderingComposer,
          $$UsuariosTableAnnotationComposer,
          $$UsuariosTableCreateCompanionBuilder,
          $$UsuariosTableUpdateCompanionBuilder,
          (Usuario, $$UsuariosTableReferences),
          Usuario,
          PrefetchHooks Function({bool perfilesRefs, bool sesionesRefs})
        > {
  $$UsuariosTableTableManager(_$AppDatabase db, $UsuariosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsuariosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsuariosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsuariosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<String> passwordSalt = const Value.absent(),
                Value<int> passwordIteraciones = const Value.absent(),
                Value<String?> recoveryHash = const Value.absent(),
                Value<String?> recoverySalt = const Value.absent(),
                Value<bool> emailVerificado = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
              }) => UsuariosCompanion(
                id: id,
                username: username,
                email: email,
                passwordHash: passwordHash,
                passwordSalt: passwordSalt,
                passwordIteraciones: passwordIteraciones,
                recoveryHash: recoveryHash,
                recoverySalt: recoverySalt,
                emailVerificado: emailVerificado,
                creado: creado,
                actualizado: actualizado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String username,
                required String email,
                required String passwordHash,
                required String passwordSalt,
                Value<int> passwordIteraciones = const Value.absent(),
                Value<String?> recoveryHash = const Value.absent(),
                Value<String?> recoverySalt = const Value.absent(),
                Value<bool> emailVerificado = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
              }) => UsuariosCompanion.insert(
                id: id,
                username: username,
                email: email,
                passwordHash: passwordHash,
                passwordSalt: passwordSalt,
                passwordIteraciones: passwordIteraciones,
                recoveryHash: recoveryHash,
                recoverySalt: recoverySalt,
                emailVerificado: emailVerificado,
                creado: creado,
                actualizado: actualizado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsuariosTable, Usuario>(table),
                  $$UsuariosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({perfilesRefs = false, sesionesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (perfilesRefs) db.perfiles,
                    if (sesionesRefs) db.sesiones,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (perfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          Usuario,
                          $UsuariosTable,
                          PerfilUsuario,
                          $PerfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._perfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).perfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                      if (sesionesRefs)
                        await $_getPrefetchedDataByColumns<
                          Usuario,
                          $UsuariosTable,
                          Sesion,
                          $SesionesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsuariosTableReferences
                              ._sesionesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsuariosTableReferences(
                                db,
                                table,
                                p0,
                              ).sesionesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'usuario_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsuariosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsuariosTable,
      Usuario,
      $$UsuariosTableFilterComposer,
      $$UsuariosTableOrderingComposer,
      $$UsuariosTableAnnotationComposer,
      $$UsuariosTableCreateCompanionBuilder,
      $$UsuariosTableUpdateCompanionBuilder,
      (Usuario, $$UsuariosTableReferences),
      Usuario,
      PrefetchHooks Function({bool perfilesRefs, bool sesionesRefs})
    >;
typedef $$PerfilesTableCreateCompanionBuilder = PerfilesCompanion Function({
  Value<int> id,
  required int usuarioId,
  Value<String?> nombre,
  Value<String?> apellidos,
  Value<String?> fotoPath,
  Value<DateTime?> fechaNacimiento,
  Value<double?> alturaCm,
  Value<double?> pechoCm,
  Value<double?> cinturaCm,
  Value<double?> caderaCm,
  Value<String?> tallaSuperior,
  Value<String?> tallaInferior,
  Value<String?> tallaCalzado,
  Value<String?> preferenciasArmario,
  Value<Estilo?> estiloPreferido,
  Value<String> coloresFavoritos,
  Value<String> coloresRechazados,
  Value<int?> formalidadHabitual,
  Value<bool> privado,
  Value<DateTime> actualizado,
});
typedef $$PerfilesTableUpdateCompanionBuilder = PerfilesCompanion Function({
  Value<int> id,
  Value<int> usuarioId,
  Value<String?> nombre,
  Value<String?> apellidos,
  Value<String?> fotoPath,
  Value<DateTime?> fechaNacimiento,
  Value<double?> alturaCm,
  Value<double?> pechoCm,
  Value<double?> cinturaCm,
  Value<double?> caderaCm,
  Value<String?> tallaSuperior,
  Value<String?> tallaInferior,
  Value<String?> tallaCalzado,
  Value<String?> preferenciasArmario,
  Value<Estilo?> estiloPreferido,
  Value<String> coloresFavoritos,
  Value<String> coloresRechazados,
  Value<int?> formalidadHabitual,
  Value<bool> privado,
  Value<DateTime> actualizado,
});

final class $$PerfilesTableReferences
    extends BaseReferences<_$AppDatabase, $PerfilesTable, PerfilUsuario> {
  $$PerfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('perfiles__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PerfilesTableFilterComposer
    extends Composer<_$AppDatabase, $PerfilesTable> {
  $$PerfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get apellidos => $composableBuilder(
    column: $table.apellidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get alturaCm => $composableBuilder(
    column: $table.alturaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get pechoCm => $composableBuilder(
    column: $table.pechoCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cinturaCm => $composableBuilder(
    column: $table.cinturaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get caderaCm => $composableBuilder(
    column: $table.caderaCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tallaSuperior => $composableBuilder(
    column: $table.tallaSuperior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tallaInferior => $composableBuilder(
    column: $table.tallaInferior,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tallaCalzado => $composableBuilder(
    column: $table.tallaCalzado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get preferenciasArmario => $composableBuilder(
    column: $table.preferenciasArmario,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Estilo?, Estilo, int> get estiloPreferido =>
      $composableBuilder(
        column: $table.estiloPreferido,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get coloresFavoritos => $composableBuilder(
    column: $table.coloresFavoritos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get coloresRechazados => $composableBuilder(
    column: $table.coloresRechazados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get formalidadHabitual => $composableBuilder(
    column: $table.formalidadHabitual,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privado => $composableBuilder(
    column: $table.privado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $PerfilesTable> {
  $$PerfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nombre => $composableBuilder(
    column: $table.nombre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get apellidos => $composableBuilder(
    column: $table.apellidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fotoPath => $composableBuilder(
    column: $table.fotoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get alturaCm => $composableBuilder(
    column: $table.alturaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get pechoCm => $composableBuilder(
    column: $table.pechoCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cinturaCm => $composableBuilder(
    column: $table.cinturaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get caderaCm => $composableBuilder(
    column: $table.caderaCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tallaSuperior => $composableBuilder(
    column: $table.tallaSuperior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tallaInferior => $composableBuilder(
    column: $table.tallaInferior,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tallaCalzado => $composableBuilder(
    column: $table.tallaCalzado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get preferenciasArmario => $composableBuilder(
    column: $table.preferenciasArmario,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get estiloPreferido => $composableBuilder(
    column: $table.estiloPreferido,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coloresFavoritos => $composableBuilder(
    column: $table.coloresFavoritos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get coloresRechazados => $composableBuilder(
    column: $table.coloresRechazados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get formalidadHabitual => $composableBuilder(
    column: $table.formalidadHabitual,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privado => $composableBuilder(
    column: $table.privado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PerfilesTable> {
  $$PerfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get nombre =>
      $composableBuilder(column: $table.nombre, builder: (column) => column);

  GeneratedColumn<String> get apellidos =>
      $composableBuilder(column: $table.apellidos, builder: (column) => column);

  GeneratedColumn<String> get fotoPath =>
      $composableBuilder(column: $table.fotoPath, builder: (column) => column);

  GeneratedColumn<DateTime> get fechaNacimiento => $composableBuilder(
    column: $table.fechaNacimiento,
    builder: (column) => column,
  );

  GeneratedColumn<double> get alturaCm =>
      $composableBuilder(column: $table.alturaCm, builder: (column) => column);

  GeneratedColumn<double> get pechoCm =>
      $composableBuilder(column: $table.pechoCm, builder: (column) => column);

  GeneratedColumn<double> get cinturaCm =>
      $composableBuilder(column: $table.cinturaCm, builder: (column) => column);

  GeneratedColumn<double> get caderaCm =>
      $composableBuilder(column: $table.caderaCm, builder: (column) => column);

  GeneratedColumn<String> get tallaSuperior => $composableBuilder(
    column: $table.tallaSuperior,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tallaInferior => $composableBuilder(
    column: $table.tallaInferior,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tallaCalzado => $composableBuilder(
    column: $table.tallaCalzado,
    builder: (column) => column,
  );

  GeneratedColumn<String> get preferenciasArmario => $composableBuilder(
    column: $table.preferenciasArmario,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Estilo?, int> get estiloPreferido =>
      $composableBuilder(
        column: $table.estiloPreferido,
        builder: (column) => column,
      );

  GeneratedColumn<String> get coloresFavoritos => $composableBuilder(
    column: $table.coloresFavoritos,
    builder: (column) => column,
  );

  GeneratedColumn<String> get coloresRechazados => $composableBuilder(
    column: $table.coloresRechazados,
    builder: (column) => column,
  );

  GeneratedColumn<int> get formalidadHabitual => $composableBuilder(
    column: $table.formalidadHabitual,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get privado =>
      $composableBuilder(column: $table.privado, builder: (column) => column);

  GeneratedColumn<DateTime> get actualizado => $composableBuilder(
    column: $table.actualizado,
    builder: (column) => column,
  );

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PerfilesTable,
          PerfilUsuario,
          $$PerfilesTableFilterComposer,
          $$PerfilesTableOrderingComposer,
          $$PerfilesTableAnnotationComposer,
          $$PerfilesTableCreateCompanionBuilder,
          $$PerfilesTableUpdateCompanionBuilder,
          (PerfilUsuario, $$PerfilesTableReferences),
          PerfilUsuario,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$PerfilesTableTableManager(_$AppDatabase db, $PerfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<String?> nombre = const Value.absent(),
                Value<String?> apellidos = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<DateTime?> fechaNacimiento = const Value.absent(),
                Value<double?> alturaCm = const Value.absent(),
                Value<double?> pechoCm = const Value.absent(),
                Value<double?> cinturaCm = const Value.absent(),
                Value<double?> caderaCm = const Value.absent(),
                Value<String?> tallaSuperior = const Value.absent(),
                Value<String?> tallaInferior = const Value.absent(),
                Value<String?> tallaCalzado = const Value.absent(),
                Value<String?> preferenciasArmario = const Value.absent(),
                Value<Estilo?> estiloPreferido = const Value.absent(),
                Value<String> coloresFavoritos = const Value.absent(),
                Value<String> coloresRechazados = const Value.absent(),
                Value<int?> formalidadHabitual = const Value.absent(),
                Value<bool> privado = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
              }) => PerfilesCompanion(
                id: id,
                usuarioId: usuarioId,
                nombre: nombre,
                apellidos: apellidos,
                fotoPath: fotoPath,
                fechaNacimiento: fechaNacimiento,
                alturaCm: alturaCm,
                pechoCm: pechoCm,
                cinturaCm: cinturaCm,
                caderaCm: caderaCm,
                tallaSuperior: tallaSuperior,
                tallaInferior: tallaInferior,
                tallaCalzado: tallaCalzado,
                preferenciasArmario: preferenciasArmario,
                estiloPreferido: estiloPreferido,
                coloresFavoritos: coloresFavoritos,
                coloresRechazados: coloresRechazados,
                formalidadHabitual: formalidadHabitual,
                privado: privado,
                actualizado: actualizado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                Value<String?> nombre = const Value.absent(),
                Value<String?> apellidos = const Value.absent(),
                Value<String?> fotoPath = const Value.absent(),
                Value<DateTime?> fechaNacimiento = const Value.absent(),
                Value<double?> alturaCm = const Value.absent(),
                Value<double?> pechoCm = const Value.absent(),
                Value<double?> cinturaCm = const Value.absent(),
                Value<double?> caderaCm = const Value.absent(),
                Value<String?> tallaSuperior = const Value.absent(),
                Value<String?> tallaInferior = const Value.absent(),
                Value<String?> tallaCalzado = const Value.absent(),
                Value<String?> preferenciasArmario = const Value.absent(),
                Value<Estilo?> estiloPreferido = const Value.absent(),
                Value<String> coloresFavoritos = const Value.absent(),
                Value<String> coloresRechazados = const Value.absent(),
                Value<int?> formalidadHabitual = const Value.absent(),
                Value<bool> privado = const Value.absent(),
                Value<DateTime> actualizado = const Value.absent(),
              }) => PerfilesCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                nombre: nombre,
                apellidos: apellidos,
                fotoPath: fotoPath,
                fechaNacimiento: fechaNacimiento,
                alturaCm: alturaCm,
                pechoCm: pechoCm,
                cinturaCm: cinturaCm,
                caderaCm: caderaCm,
                tallaSuperior: tallaSuperior,
                tallaInferior: tallaInferior,
                tallaCalzado: tallaCalzado,
                preferenciasArmario: preferenciasArmario,
                estiloPreferido: estiloPreferido,
                coloresFavoritos: coloresFavoritos,
                coloresRechazados: coloresRechazados,
                formalidadHabitual: formalidadHabitual,
                privado: privado,
                actualizado: actualizado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PerfilesTable, PerfilUsuario>(table),
                  $$PerfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$PerfilesTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$PerfilesTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PerfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PerfilesTable,
      PerfilUsuario,
      $$PerfilesTableFilterComposer,
      $$PerfilesTableOrderingComposer,
      $$PerfilesTableAnnotationComposer,
      $$PerfilesTableCreateCompanionBuilder,
      $$PerfilesTableUpdateCompanionBuilder,
      (PerfilUsuario, $$PerfilesTableReferences),
      PerfilUsuario,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$SesionesTableCreateCompanionBuilder = SesionesCompanion Function({
  Value<int> id,
  required int usuarioId,
  required String tokenHash,
  required DateTime creado,
  required DateTime expira,
  Value<bool> activa,
});
typedef $$SesionesTableUpdateCompanionBuilder = SesionesCompanion Function({
  Value<int> id,
  Value<int> usuarioId,
  Value<String> tokenHash,
  Value<DateTime> creado,
  Value<DateTime> expira,
  Value<bool> activa,
});

final class $$SesionesTableReferences
    extends BaseReferences<_$AppDatabase, $SesionesTable, Sesion> {
  $$SesionesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsuariosTable _usuarioIdTable(_$AppDatabase db) =>
      db.usuarios.createAlias('sesiones__usuario_id__usuarios__id');

  $$UsuariosTableProcessedTableManager get usuarioId {
    final $_column = $_itemColumn<int>('usuario_id')!;

    final manager = $$UsuariosTableTableManager(
      $_db,
      $_db.usuarios,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_usuarioIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SesionesTableFilterComposer
    extends Composer<_$AppDatabase, $SesionesTable> {
  $$SesionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expira => $composableBuilder(
    column: $table.expira,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnFilters(column),
  );

  $$UsuariosTableFilterComposer get usuarioId {
    final $$UsuariosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableFilterComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SesionesTableOrderingComposer
    extends Composer<_$AppDatabase, $SesionesTable> {
  $$SesionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenHash => $composableBuilder(
    column: $table.tokenHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get creado => $composableBuilder(
    column: $table.creado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expira => $composableBuilder(
    column: $table.expira,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get activa => $composableBuilder(
    column: $table.activa,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsuariosTableOrderingComposer get usuarioId {
    final $$UsuariosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableOrderingComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SesionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SesionesTable> {
  $$SesionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get tokenHash =>
      $composableBuilder(column: $table.tokenHash, builder: (column) => column);

  GeneratedColumn<DateTime> get creado =>
      $composableBuilder(column: $table.creado, builder: (column) => column);

  GeneratedColumn<DateTime> get expira =>
      $composableBuilder(column: $table.expira, builder: (column) => column);

  GeneratedColumn<bool> get activa =>
      $composableBuilder(column: $table.activa, builder: (column) => column);

  $$UsuariosTableAnnotationComposer get usuarioId {
    final $$UsuariosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.usuarioId,
      referencedTable: $db.usuarios,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsuariosTableAnnotationComposer(
            $db: $db,
            $table: $db.usuarios,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SesionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SesionesTable,
          Sesion,
          $$SesionesTableFilterComposer,
          $$SesionesTableOrderingComposer,
          $$SesionesTableAnnotationComposer,
          $$SesionesTableCreateCompanionBuilder,
          $$SesionesTableUpdateCompanionBuilder,
          (Sesion, $$SesionesTableReferences),
          Sesion,
          PrefetchHooks Function({bool usuarioId})
        > {
  $$SesionesTableTableManager(_$AppDatabase db, $SesionesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SesionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SesionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SesionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> usuarioId = const Value.absent(),
                Value<String> tokenHash = const Value.absent(),
                Value<DateTime> creado = const Value.absent(),
                Value<DateTime> expira = const Value.absent(),
                Value<bool> activa = const Value.absent(),
              }) => SesionesCompanion(
                id: id,
                usuarioId: usuarioId,
                tokenHash: tokenHash,
                creado: creado,
                expira: expira,
                activa: activa,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int usuarioId,
                required String tokenHash,
                required DateTime creado,
                required DateTime expira,
                Value<bool> activa = const Value.absent(),
              }) => SesionesCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                tokenHash: tokenHash,
                creado: creado,
                expira: expira,
                activa: activa,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SesionesTable, Sesion>(table),
                  $$SesionesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({usuarioId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (usuarioId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.usuarioId,
                        referencedTable: $$SesionesTableReferences
                            ._usuarioIdTable(db),
                        referencedColumn: $$SesionesTableReferences
                            ._usuarioIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SesionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SesionesTable,
      Sesion,
      $$SesionesTableFilterComposer,
      $$SesionesTableOrderingComposer,
      $$SesionesTableAnnotationComposer,
      $$SesionesTableCreateCompanionBuilder,
      $$SesionesTableUpdateCompanionBuilder,
      (Sesion, $$SesionesTableReferences),
      Sesion,
      PrefetchHooks Function({bool usuarioId})
    >;
typedef $$SincronizacionesTableCreateCompanionBuilder =
    SincronizacionesCompanion Function({
      Value<int> id,
      Value<int?> usuarioId,
      required String dispositivoId,
      Value<String?> ultimaVersion,
      Value<DateTime?> ultimaSync,
      Value<String> estado,
    });
typedef $$SincronizacionesTableUpdateCompanionBuilder =
    SincronizacionesCompanion Function({
      Value<int> id,
      Value<int?> usuarioId,
      Value<String> dispositivoId,
      Value<String?> ultimaVersion,
      Value<DateTime?> ultimaSync,
      Value<String> estado,
    });

class $$SincronizacionesTableFilterComposer
    extends Composer<_$AppDatabase, $SincronizacionesTable> {
  $$SincronizacionesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ultimaVersion => $composableBuilder(
    column: $table.ultimaVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaSync => $composableBuilder(
    column: $table.ultimaSync,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SincronizacionesTableOrderingComposer
    extends Composer<_$AppDatabase, $SincronizacionesTable> {
  $$SincronizacionesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usuarioId => $composableBuilder(
    column: $table.usuarioId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ultimaVersion => $composableBuilder(
    column: $table.ultimaVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaSync => $composableBuilder(
    column: $table.ultimaSync,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SincronizacionesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SincronizacionesTable> {
  $$SincronizacionesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get usuarioId =>
      $composableBuilder(column: $table.usuarioId, builder: (column) => column);

  GeneratedColumn<String> get dispositivoId => $composableBuilder(
    column: $table.dispositivoId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ultimaVersion => $composableBuilder(
    column: $table.ultimaVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimaSync => $composableBuilder(
    column: $table.ultimaSync,
    builder: (column) => column,
  );

  GeneratedColumn<String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);
}

class $$SincronizacionesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SincronizacionesTable,
          RegistroSincronizacion,
          $$SincronizacionesTableFilterComposer,
          $$SincronizacionesTableOrderingComposer,
          $$SincronizacionesTableAnnotationComposer,
          $$SincronizacionesTableCreateCompanionBuilder,
          $$SincronizacionesTableUpdateCompanionBuilder,
          (
            RegistroSincronizacion,
            BaseReferences<
              _$AppDatabase,
              $SincronizacionesTable,
              RegistroSincronizacion
            >,
          ),
          RegistroSincronizacion,
          PrefetchHooks Function()
        > {
  $$SincronizacionesTableTableManager(
    _$AppDatabase db,
    $SincronizacionesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SincronizacionesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SincronizacionesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SincronizacionesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> usuarioId = const Value.absent(),
                Value<String> dispositivoId = const Value.absent(),
                Value<String?> ultimaVersion = const Value.absent(),
                Value<DateTime?> ultimaSync = const Value.absent(),
                Value<String> estado = const Value.absent(),
              }) => SincronizacionesCompanion(
                id: id,
                usuarioId: usuarioId,
                dispositivoId: dispositivoId,
                ultimaVersion: ultimaVersion,
                ultimaSync: ultimaSync,
                estado: estado,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> usuarioId = const Value.absent(),
                required String dispositivoId,
                Value<String?> ultimaVersion = const Value.absent(),
                Value<DateTime?> ultimaSync = const Value.absent(),
                Value<String> estado = const Value.absent(),
              }) => SincronizacionesCompanion.insert(
                id: id,
                usuarioId: usuarioId,
                dispositivoId: dispositivoId,
                ultimaVersion: ultimaVersion,
                ultimaSync: ultimaSync,
                estado: estado,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SincronizacionesTable, RegistroSincronizacion>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $SincronizacionesTable,
                    RegistroSincronizacion
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SincronizacionesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SincronizacionesTable,
      RegistroSincronizacion,
      $$SincronizacionesTableFilterComposer,
      $$SincronizacionesTableOrderingComposer,
      $$SincronizacionesTableAnnotationComposer,
      $$SincronizacionesTableCreateCompanionBuilder,
      $$SincronizacionesTableUpdateCompanionBuilder,
      (
        RegistroSincronizacion,
        BaseReferences<
          _$AppDatabase,
          $SincronizacionesTable,
          RegistroSincronizacion
        >,
      ),
      RegistroSincronizacion,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemsTableTableManager get items =>
      $$ItemsTableTableManager(_db, _db.items);
  $$OutfitsTableTableManager get outfits =>
      $$OutfitsTableTableManager(_db, _db.outfits);
  $$OutfitItemsTableTableManager get outfitItems =>
      $$OutfitItemsTableTableManager(_db, _db.outfitItems);
  $$AjustesTableTableManager get ajustes =>
      $$AjustesTableTableManager(_db, _db.ajustes);
  $$MeteoCacheTableTableManager get meteoCache =>
      $$MeteoCacheTableTableManager(_db, _db.meteoCache);
  $$ValoracionesTableTableManager get valoraciones =>
      $$ValoracionesTableTableManager(_db, _db.valoraciones);
  $$AvataresTableTableManager get avatares =>
      $$AvataresTableTableManager(_db, _db.avatares);
  $$AvatarFotosTableTableManager get avatarFotos =>
      $$AvatarFotosTableTableManager(_db, _db.avatarFotos);
  $$UsuariosTableTableManager get usuarios =>
      $$UsuariosTableTableManager(_db, _db.usuarios);
  $$PerfilesTableTableManager get perfiles =>
      $$PerfilesTableTableManager(_db, _db.perfiles);
  $$SesionesTableTableManager get sesiones =>
      $$SesionesTableTableManager(_db, _db.sesiones);
  $$SincronizacionesTableTableManager get sincronizaciones =>
      $$SincronizacionesTableTableManager(_db, _db.sincronizaciones);
}
