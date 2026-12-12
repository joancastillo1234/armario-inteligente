import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../../domain/models/enums.dart';

// ---------------------------------------------------------------------------
// Configuración de la IA
// ---------------------------------------------------------------------------

/// Presets de proveedores compatibles con la API de Chat Completions.
///
/// Todos hablan el mismo formato de mensajes; solo cambian el endpoint y
/// si exigen clave API.
class PresetProveedor {
  const PresetProveedor(this.nombre, this.endpoint, this.modelo, this.claveObligatoria);

  final String nombre;
  final String endpoint;
  final String modelo;

  /// Verdadero si el proveedor no funciona sin clave API.
  final bool claveObligatoria;
}

/// Proveedores preconfigurados mostrados en Ajustes.
const presetsProveedores = <PresetProveedor>[
  PresetProveedor('OpenAI', 'https://api.openai.com/v1/chat/completions',
      'gpt-4o-mini', true),
  PresetProveedor(
      'Azure OpenAI',
      'https://TU-RECURSO.openai.azure.com/openai/deployments/TU-DEPLOYMENT/chat/completions?api-version=2024-06-01',
      '', true),
  PresetProveedor('Ollama (local)', 'http://localhost:11434/v1/chat/completions',
      'llava', false),
  PresetProveedor('LM Studio (local)',
      'http://localhost:1234/v1/chat/completions', '', false),
];

/// Configuración del servicio de reconocimiento con IA.
///
/// La clave API NUNCA se persiste en la base de datos: vive en el
/// almacenamiento seguro del sistema (Keystore en Android, DPAPI en
/// Windows) y solo se mantiene aquí en memoria durante la sesión.
class ConfigIA {
  const ConfigIA({
    this.activado = false,
    this.endpoint = '',
    this.modelo = '',
    this.clave = '',
  });

  final bool activado;
  final String endpoint;
  final String modelo;

  /// Clave API solo en memoria. Cadena vacía = sin clave (servicios
  /// locales como Ollama no la necesitan).
  final String clave;

  /// Verdadero si el endpoint configurado es de la propia máquina o de la
  /// red local: no debería exigir credencial.
  ///
  /// En Android, "localhost" se refiere al propio dispositivo, no al PC
  /// de desarrollo. Para acceder a un servidor local del PC desde el
  /// emulador Android se debe usar 10.0.2.2.
  bool get esLocal {
    final uri = Uri.tryParse(endpoint);
    if (uri == null || uri.host.isEmpty) return false;
    final host = uri.host.toLowerCase();
    if (host == 'localhost' || host == '127.0.0.1' || host == '::1') return true;
    if (host.endsWith('.local')) return true;
    // Emulador Android: 10.0.2.2 apunta al host (PC de desarrollo).
    if (host == '10.0.2.2') return true;
    // Rangos privados IPv4.
    final partes = host.split('.');
    if (partes.length == 4 && partes.every((p) => int.tryParse(p) != null)) {
      final a = int.parse(partes[0]);
      final b = int.parse(partes[1]);
      if (a == 10 || a == 192 && b == 168 || a == 172 && b >= 16 && b <= 31) {
        return true;
      }
    }
    return false;
  }

  /// ¿El proveedor exige una clave para funcionar? Servicios en la nube
  /// sí; instalaciones locales como Ollama no.
  bool get necesitaClave {
    if (esLocal) return false;
    final host = Uri.tryParse(endpoint)?.host.toLowerCase() ?? '';
    // Presets conocidos que exigen clave aunque el endpoint sea editable.
    return !host.startsWith('localhost') && host.isNotEmpty;
  }

  /// La configuración es válida si está activada, apunta a un endpoint
  /// http(s), tiene modelo y, cuando el proveedor exige credencial, la
  /// tiene. Un Ollama local funciona sin clave.
  bool get valida =>
      activado &&
      (endpoint.startsWith('https://') ||
          (endpoint.startsWith('http://') && esLocal)) &&
      modelo.trim().isNotEmpty &&
      (!necesitaClave || clave.trim().isNotEmpty);

  ConfigIA copyWith({
    bool? activado,
    String? endpoint,
    String? modelo,
    String? clave,
  }) =>
      ConfigIA(
        activado: activado ?? this.activado,
        endpoint: endpoint ?? this.endpoint,
        modelo: modelo ?? this.modelo,
        clave: clave ?? this.clave,
      );

  /// JSON para la base de datos: SIN la clave, que vive en el almacén
  /// seguro. Aunque [clave] llegue rellena, jamás se serializa.
  Map<String, dynamic> aJson() => {
        'activado': activado,
        'endpoint': endpoint,
        'modelo': modelo,
      };

  /// Reconstruye la configuración desde la base de datos. Si un respaldo
  /// antiguo todavía contiene una clave, se descarta: no se importa jamás.
  factory ConfigIA.deJson(Map<String, dynamic> j) => ConfigIA(
        activado: j['activado'] == true,
        endpoint: (j['endpoint'] as String?) ?? '',
        modelo: (j['modelo'] as String?) ?? '',
        clave: '',
      );
}

// ---------------------------------------------------------------------------
// Errores diferenciados
// ---------------------------------------------------------------------------

/// Tipos de fallo del reconocimiento, para dar al usuario un mensaje claro.
enum TipoErrorIA {
  configuracion,
  conexion,
  timeout,
  autenticacion,
  cuota,
  servidor,
  modeloIncompatible,
  respuestaInvalida,
  desconocido,
}

/// Error del reconocimiento con un mensaje pensado para mostrarse tal cual.
///
/// Nunca incluye material sensible (claves) ni volcados de respuesta.
class ErrorIA implements Exception {
  const ErrorIA(this.tipo, this.mensaje);

  final TipoErrorIA tipo;
  final String mensaje;

  @override
  String toString() => mensaje;

  String get titulo => switch (tipo) {
        TipoErrorIA.configuracion => 'IA no configurada',
        TipoErrorIA.conexion => 'Sin conexión',
        TipoErrorIA.timeout => 'Tiempo agotado',
        TipoErrorIA.autenticacion => 'Clave API rechazada',
        TipoErrorIA.cuota => 'Cuota agotada',
        TipoErrorIA.servidor => 'Error del proveedor',
        TipoErrorIA.modeloIncompatible => 'Modelo no compatible',
        TipoErrorIA.respuestaInvalida => 'Respuesta inválida',
        TipoErrorIA.desconocido => 'Error inesperado',
      };
}

// ---------------------------------------------------------------------------
// Resultado estructurado
// ---------------------------------------------------------------------------

/// Un color identificado en la prenda: nombre en español, HEX estimado y
/// confianza (0-1) si el modelo la aportó. El HEX se conserva tal cual
/// (sin forzarlo a una paleta).
class ColorDetectado {
  const ColorDetectado({this.nombre, this.hex, this.confianza});

  final String? nombre;
  final String? hex; // '#RRGGBB' normalizado
  final double? confianza;
}

/// Una hipótesis alternativa de tipo de prenda (para el clasificador
/// local): categoría, subcategoría y probabilidad.
class HipotesisPrenda {
  const HipotesisPrenda(this.categoria, this.subcategoria, this.probabilidad);

  final Categoria categoria;
  final String subcategoria;
  final double probabilidad;
}

/// Sugerencia de clasificación para una fotografía.
///
/// Cada atributo es independiente: la respuesta puede ser parcial y se
/// acepta igual; lo que el modelo no identificó queda a null y el usuario
/// lo revisa o rellena a mano.
class SugerenciaReconocimiento {
  /// Verdadero cuando la sugerencia viene del clasificador LOCAL (modelo
  /// integrado, sin conexión); falso cuando viene de la IA del usuario.
  bool esLocal = false;

  /// Hipótesis alternativas del clasificador local (hasta 3), para que el
  /// usuario elija la correcta con un toque si la principal falla.
  List<HipotesisPrenda> alternativas = const [];

  String? nombre;
  Categoria? categoria;
  String? subcategoria;
  ColorDetectado? colorPrincipal;
  List<ColorDetectado> coloresSecundarios = const [];
  String? estampado;
  String? textura;
  String? material; // aparente: estimación visual, nunca dato comprobado
  String? manga;
  String? cuello;
  String? corte;
  String? ajuste;
  String? longitud;
  String? cierre;
  String? detalles;
  Estilo? estilo;
  int? formalidad;
  Set<Estacion> estaciones = const {};
  List<String> usos = const [];
  double? tempMin;
  double? tempMax;
  double confianza = 0;

  bool get vacia =>
      categoria == null &&
      subcategoria == null &&
      colorPrincipal == null &&
      coloresSecundarios.isEmpty &&
      estilo == null &&
      formalidad == null &&
      estaciones.isEmpty &&
      material == null &&
      nombre == null;
}

// ---------------------------------------------------------------------------
// Servicio
// ---------------------------------------------------------------------------

/// Servicio de reconocimiento de prendas mediante un modelo de visión
/// compatible con la API de chat (OpenAI, Azure, Ollama local y similares).
class ReconocimientoIA {
  ReconocimientoIA({http.Client? cliente})
      : _cliente = cliente ?? http.Client();

  final http.Client _cliente;

  static const _timeout = Duration(seconds: 60);

  /// Analiza una fotografía y devuelve una sugerencia estructurada.
  ///
  /// Lanza [ErrorIA] con el tipo concreto de fallo; nunca se traga el
  /// error devolviendo null silenciosamente.
  Future<SugerenciaReconocimiento> analizar({
    required String rutaFoto,
    required ConfigIA config,
    String? nombrePista,
  }) async {
    if (!config.valida) {
      throw const ErrorIA(
        TipoErrorIA.configuracion,
        'La identificación con IA no está bien configurada. Revísala en '
        'Ajustes (endpoint, modelo y clave si el proveedor la exige).',
      );
    }

    final archivo = File(rutaFoto);
    if (!archivo.existsSync()) {
      throw const ErrorIA(TipoErrorIA.configuracion,
          'No se encuentra la fotografía que se quería analizar.');
    }
    final bytes = await archivo.length() > 8 * 1024 * 1024
        ? await archivo.readAsBytes() // ya optimizada a 1024 px: nunca enorme
        : await archivo.readAsBytes();
    final base64 = base64Encode(bytes);

    final cuerpo = <String, dynamic>{
      'model': config.modelo,
      'temperature': 0.1,
      'max_tokens': 900,
      'messages': [
        {'role': 'system', 'content': _promptSistema},
        {
          'role': 'user',
          'content': [
            {
              'type': 'text',
              'text':
                  'Identifica esta prenda del armario personal.'
                  '${nombrePista != null && nombrePista.trim().isNotEmpty ? ' Pista de nombre: ${nombrePista.trim()}.' : ''}'
                  ' Responde solo con el JSON pedido.',
            },
            {
              'type': 'image_url',
              'image_url': {'url': 'data:image/jpeg;base64,$base64'},
            },
          ],
        },
      ],
    };

    final uri = Uri.parse(config.endpoint);
    final cabeceras = <String, String>{
      'Content-Type': 'application/json',
    };
    // Solo se envía la credencial al proveedor configurado, y solo si el
    // usuario definió una. Proveedores locales no reciben cabecera de auth.
    if (config.clave.trim().isNotEmpty) {
      if (uri.host.toLowerCase().endsWith('openai.azure.com')) {
        // Azure acepta la clave en su cabecera dedicada.
        cabeceras['api-key'] = config.clave.trim();
      }
      cabeceras['Authorization'] = 'Bearer ${config.clave.trim()}';
    }

    final http.Response respuesta;
    try {
      respuesta = await _cliente
          .post(uri, headers: cabeceras, body: jsonEncode(cuerpo))
          .timeout(_timeout);
    } on TimeoutException {
      throw const ErrorIA(TipoErrorIA.timeout,
          'El proveedor tardó demasiado en responder. Inténtalo de nuevo.');
    } on SocketException {
      throw const ErrorIA(TipoErrorIA.conexion,
          'No hay conexión con el proveedor. Comprueba tu Internet o que el '
          'servicio local esté encendido.');
    } on http.ClientException {
      throw const ErrorIA(TipoErrorIA.conexion,
          'No se pudo contactar con el proveedor. Revisa el endpoint y tu '
          'conexión.');
    }

    if (respuesta.statusCode != 200) {
      throw _errorDeEstado(respuesta.statusCode, respuesta.body);
    }

    String? contenido;
    try {
      final datos = jsonDecode(utf8.decode(respuesta.bodyBytes))
          as Map<String, dynamic>;
      contenido = _contenidoDeRespuesta(datos);
    } catch (_) {
      throw const ErrorIA(TipoErrorIA.respuestaInvalida,
          'El proveedor devolvió una respuesta que no se pudo leer.');
    }
    if (contenido == null || contenido.trim().isEmpty) {
      throw const ErrorIA(
          TipoErrorIA.respuestaInvalida,
          'El modelo no devolvió contenido de análisis. Comprueba que el '
          'modelo elegido admite imágenes (visión).');
    }

    final sugerencia = interpretarRespuesta(contenido);
    if (sugerencia == null) {
      throw const ErrorIA(
          TipoErrorIA.respuestaInvalida,
          'El modelo respondió algo que no se pudo interpretar como '
          'clasificación. Prueba otra vez o cambia de modelo.');
    }
    return sugerencia;
  }

  /// Extrae el texto de respuesta soportando formatos de varios
  /// proveedores: choices[].message.content (estándar y Ollama) y
  /// choices[].delta.content (algunos proxys en modo no streaming).
  String? _contenidoDeRespuesta(Map<String, dynamic> datos) {
    final choices = datos['choices'];
    if (choices is! List || choices.isEmpty) return null;
    final primero = choices.first;
    if (primero is! Map<String, dynamic>) return null;
    final mensaje = primero['message'];
    if (mensaje is Map<String, dynamic>) {
      final contenido = mensaje['content'];
      if (contenido is String && contenido.isNotEmpty) return contenido;
      // Algunos backends devuelven una lista de partes.
      if (contenido is List) {
        final partes = contenido
            .whereType<Map<String, dynamic>>()
            .map((m) => m['text'])
            .whereType<String>()
            .join('\n')
            .trim();
        if (partes.isNotEmpty) return partes;
      }
    }
    final delta = primero['delta'];
    if (delta is Map<String, dynamic> && delta['content'] is String) {
      return delta['content'] as String;
    }
    final texto = primero['text'];
    if (texto is String && texto.isNotEmpty) return texto;
    return null;
  }

  ErrorIA _errorDeEstado(int codigo, String cuerpo) {
    // Mensaje de la API si existe, filtrado para no exponer secretos.
    String detalleApi = '';
    try {
      final j = jsonDecode(cuerpo) as Map<String, dynamic>;
      final error = j['error'];
      if (error is Map<String, dynamic>) {
        final msg = error['message'];
        if (msg is String) detalleApi = msg;
      } else if (error is String) {
        detalleApi = error;
      }
    } catch (_) {}

    String limpio(String texto) {
      var t = texto.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (t.length > 160) t = '${t.substring(0, 160)}…';
      // Nunca propagar cadenas que parezcan claves.
      t = t.replaceAll(RegExp(r'sk-[A-Za-z0-9_\-]+'), '***');
      return t;
    }

    return switch (codigo) {
      401 || 403 => ErrorIA(
          TipoErrorIA.autenticacion,
          'El proveedor rechazó la credencial. Revisa la clave API en '
          'Ajustes${detalleApi.isEmpty ? '' : ': ${limpio(detalleApi)}'}.'),
      402 => const ErrorIA(TipoErrorIA.cuota,
          'Se agotó el saldo o la cuota del proveedor de IA.'),
      429 => ErrorIA(
          TipoErrorIA.cuota,
          'El proveedor está saturado o agotaste tu cuota. Espera un momento '
          'y reintenta${detalleApi.isEmpty ? '' : ': ${limpio(detalleApi)}'}.'),
      404 => ErrorIA(
          TipoErrorIA.modeloIncompatible,
          'No se encontró el modelo o el endpoint. Comprueba el nombre del '
          'modelo y el punto de acceso'
          '${detalleApi.isEmpty ? '' : ': ${limpio(detalleApi)}'}.'),
      400 => ErrorIA(
          TipoErrorIA.modeloIncompatible,
          'El proveedor rechazó la petición: probablemente el modelo elegido '
          'no admite imágenes'
          '${detalleApi.isEmpty ? '' : ': ${limpio(detalleApi)}'}.'),
      _ => ErrorIA(
          TipoErrorIA.servidor,
          'El proveedor devolvió el error $codigo. Reintenta más tarde'
          '${detalleApi.isEmpty ? '' : ': ${limpio(detalleApi)}'}.'),
    };
  }

  /// Interpreta la respuesta del modelo: extrae el JSON (aunque venga con
  /// cercas de código) y lo convierte en una sugerencia validada.
  ///
  /// Devuelve null solo si no hay JSON útil; los campos dudosos quedan a
  /// null dentro de la sugerencia en lugar de invalidar el conjunto.
  SugerenciaReconocimiento? interpretarRespuesta(String contenido) {
    var texto = contenido.trim();
    // Quitar cercas de código ```json ... ```
    final cercaInicio = texto.indexOf('```');
    if (cercaInicio >= 0) {
      final salto = texto.indexOf('\n', cercaInicio);
      if (salto > 0) texto = texto.substring(salto + 1);
      final cercaFin = texto.lastIndexOf('```');
      if (cercaFin > 0) texto = texto.substring(0, cercaFin);
    }
    final inicio = texto.indexOf('{');
    final fin = texto.lastIndexOf('}');
    if (inicio < 0 || fin <= inicio) return null;
    texto = texto.substring(inicio, fin + 1);

    final Map<String, dynamic> j;
    try {
      j = jsonDecode(texto) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }

    final s = SugerenciaReconocimiento()
      ..nombre = _texto(j['nombre'])
      ..categoria = _categoriaDe(j['categoria'] ?? j['tipo'])
      ..subcategoria = _texto(j['subcategoria'])
      ..colorPrincipal = _colorDe(j['color_principal'])
      ..coloresSecundarios = _coloresDe(j['colores_secundarios'])
      ..estampado = _texto(j['estampado'] ?? j['patron'])
      ..textura = _texto(j['textura'])
      ..material = _texto(j['material_aparente'] ?? j['material'])
      ..manga = _texto(j['manga'])
      ..cuello = _texto(j['cuello'])
      ..corte = _texto(j['corte'])
      ..ajuste = _texto(j['ajuste'])
      ..longitud = _texto(j['longitud'])
      ..cierre = _texto(j['cierre'])
      ..detalles = _texto(j['detalles'])
      ..estilo = _estiloDe(j['estilo'])
      ..formalidad = _formalidadDe(j['formalidad'])
      ..estaciones = _estacionesDe(j['estaciones'])
      ..usos = _listaTextos(j['usos'] ?? j['ocasiones'])
      ..confianza = _confianzaDe(j['confianza']);

    // Temperaturas: sugerencia inicial, siempre editables.
    var tMin = _numero(j['temp_min'], -30, 55);
    var tMax = _numero(j['temp_max'], -30, 55);
    if (tMin != null && tMax != null && tMin > tMax) {
      final aux = tMin;
      tMin = tMax;
      tMax = aux;
    }
    s.tempMin = tMin;
    s.tempMax = tMax;

    return s.vacia ? null : s;
  }

  // --------------------------- Validadores --------------------------------

  String? _texto(Object? v) {
    if (v is! String) return null;
    final t = v.trim();
    return t.isEmpty || t.toLowerCase() == 'null' || t == '-' ? null : t;
  }

  List<String> _listaTextos(Object? v) {
    if (v is! List) return const [];
    return v.map(_texto).whereType<String>().take(8).toList(growable: false);
  }

  double? _numero(Object? v, double min, double max) {
    double? n = switch (v) {
      num x => x.toDouble(),
      String s => double.tryParse(s.replaceAll(',', '.')),
      _ => null,
    };
    if (n == null || n.isNaN || n.isInfinite) return null;
    n = math.max(min, math.min(max, n));
    return n;
  }

  double _confianzaDe(Object? v) =>
      (_numero(v, 0, 1) ?? (v is num && v > 1 ? _numero(v, 0, 100) : null))
          ?.clamp(0, 1)
          .toDouble() ??
      (v is num && v > 1 ? ((v / 100).clamp(0, 1)).toDouble() : 0);

  /// Valida un HEX (#RRGGBB, con o sin almohadilla, 3 o 6 dígitos) y lo
  /// normaliza a '#RRGGBB'. Devuelve null si es inválido: no se aceptan
  /// colores imposibles.
  String? _hexValido(Object? v) {
    if (v is! String) return null;
    var t = v.trim().replaceAll('#', '');
    if (t.length == 3) {
      t = t.split('').map((c) => '$c$c').join();
    }
    if (t.length != 6) return null;
    if (int.tryParse(t, radix: 16) == null) return null;
    return '#${t.toUpperCase()}';
  }

  ColorDetectado? _colorDe(Object? v) {
    // Formato objeto {"nombre": ..., "hex": ..., "confianza": ...}
    if (v is Map<String, dynamic>) {
      final hex = _hexValido(v['hex'] ?? v['codigo']);
      final nombre = _texto(v['nombre']);
      if (hex == null && nombre == null) return null;
      return ColorDetectado(
        nombre: nombre,
        hex: hex,
        confianza: _numero(v['confianza'], 0, 1),
      );
    }
    // Formato texto simple: "azul marino (#1A2A5E)" o solo el nombre.
    if (v is String) {
      final limpio = v.trim();
      if (limpio.isEmpty || limpio.toLowerCase() == 'null') return null;
      final m = RegExp(r'#([0-9A-Fa-f]{6}|[0-9A-Fa-f]{3})').firstMatch(limpio);
      final hex = m == null ? null : _hexValido(m.group(0));
      final nombre =
          limpio.replaceAll(RegExp(r'\(.*?\)'), '').replaceAll('#', '').trim();
      if (hex == null && nombre.isEmpty) return null;
      return ColorDetectado(
        nombre: nombre.isEmpty ? null : nombre,
        hex: hex,
      );
    }
    return null;
  }

  List<ColorDetectado> _coloresDe(Object? v) {
    if (v is! List) return const [];
    final resultado = <ColorDetectado>[];
    for (final item in v) {
      final c = _colorDe(item);
      if (c != null) resultado.add(c);
      if (resultado.length >= 5) break;
    }
    return resultado;
  }

  int? _formalidadDe(Object? v) {
    final n = _numero(v, 1, 5);
    return n?.round();
  }

  Categoria? _categoriaDe(String? nombre) {
    final limpio = _normalizar(nombre);
    if (limpio.isEmpty) return null;
    // Coincidencia exacta con etiquetas y sinónimos frecuentes.
    const sinonimos = <Categoria, List<String>>{
      Categoria.camisetas: ['camiseta', 't-shirt', 'tshirt', 'top'],
      Categoria.camisas: ['camisa', 'blusa'],
      Categoria.polos: ['polo'],
      Categoria.jerseys: ['jersey', 'sueter', 'suéter', 'pullover', 'cardigan'],
      Categoria.sudaderas: ['sudadera', 'hoodie', 'buso'],
      Categoria.chaquetas: ['chaqueta', 'bomber', 'blazer', 'cazadora'],
      Categoria.abrigos: ['abrigo', 'gabardina', 'parka', 'tapado'],
      Categoria.pantalones: ['pantalon', 'jean', 'vaquero', 'chino'],
      Categoria.bermudas: ['bermuda', 'short', 'pantalon corto'],
      Categoria.ropaDeportiva: ['deportiva', 'deportivo', 'training'],
      Categoria.calzado: ['calzado', 'zapato', 'zapatilla', 'bota', 'sandalia'],
      Categoria.relojes: ['reloj', 'watch'],
      Categoria.cinturones: ['cinturon', 'belt'],
      Categoria.gorras: ['gorra', 'sombrero', 'pamuella', 'beanie'],
      Categoria.bufandas: ['bufanda', 'panuela', 'scarf'],
      Categoria.guantes: ['guante'],
      Categoria.gafas: ['gafa', 'gafas', 'lentes', 'sunglasses'],
      Categoria.otrosComplementos: ['complemento', 'accesorio', 'otro'],
    };
    for (final c in Categoria.values) {
      if (limpio == _normalizar(c.etiqueta)) return c;
    }
    for (final entrada in sinonimos.entries) {
      for (final sin in entrada.value) {
        if (limpio == sin || limpio.contains(sin)) return entrada.key;
      }
    }
    return null;
  }

  Estilo? _estiloDe(String? nombre) {
    final limpio = _normalizar(nombre);
    if (limpio.isEmpty) return null;
    const sinonimos = <Estilo, List<String>>{
      Estilo.casual: ['casual', 'diario'],
      Estilo.formal: ['formal', 'traje', 'elegante'],
      Estilo.deportivo: ['deportivo', 'deporte', 'athleisure', 'sport'],
      Estilo.callejero: ['callejero', 'streetwear', 'urbano'],
      Estilo.clasico: ['clasico', 'clásico', 'tradicional'],
    };
    for (final e in Estilo.values) {
      if (limpio == _normalizar(e.etiqueta)) return e;
    }
    for (final entrada in sinonimos.entries) {
      for (final sin in entrada.value) {
        if (limpio == sin || limpio.contains(sin)) return entrada.key;
      }
    }
    return null;
  }

  Set<Estacion> _estacionesDe(Object? v) {
    if (v is! List) return const {};
    final resultado = <Estacion>{};
    for (final item in v) {
      if (item is! String) continue;
      final limpio = _normalizar(item);
      if (limpio.isEmpty) continue;
      for (final e in Estacion.values) {
        final etiqueta = _normalizar(e.etiqueta);
        if (etiqueta == limpio || limpio.contains(etiqueta)) resultado.add(e);
      }
      // Todo el año explícito.
      if (limpio.contains('todo el ano') || limpio.contains('todas')) {
        resultado.addAll(Estacion.values);
      }
    }
    return resultado;
  }

  /// Quita acentos y la eñe para comparar nombres sin distinción.
  String _normalizar(String? s) {
    if (s == null) return '';
    return s
        .trim()
        .toLowerCase()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ü', 'u')
        .replaceAll('ñ', 'n');
  }

  // ------------------------------ Prompt ----------------------------------

  static const String _promptSistema =
      'Eres un asistente experto en moda que cataloga fotografías de '
      'prendas de un armario personal. Analiza la imagen y responde '
      'ÚNICAMENTE con un objeto JSON válido, sin texto adicional, con esta '
      'estructura exacta:\n'
      '{\n'
      ' "nombre": "nombre descriptivo breve en español, ej: Camisa azul de '
      'cuadros",\n'
      ' "categoria": "una de: Camisetas, Camisas, Polos, Jerseys, '
      'Sudaderas, Chaquetas, Abrigos, Pantalones, Bermudas, Ropa deportiva, '
      'Calzado, Relojes, Cinturones, Gorras, Bufandas, Guantes, Gafas, '
      'Otros complementos",\n'
      ' "subcategoria": "descripción breve en español, ej: manga larga",\n'
      ' "color_principal": {"nombre": "nombre del color en español", "hex": '
      '"#RRGGBB", "confianza": 0.0-1.0},\n'
      ' "colores_secundarios": [{"nombre": "color", "hex": "#RRGGBB", '
      '"confianza": 0.0-1.0}],\n'
      ' "estampado": "tipo de patrón o null, ej: cuadros, rayas, liso",\n'
      ' "textura": "textura aparente o null, ej: punto grueso, liso",\n'
      ' "material_aparente": "material que PARECE por la imagen o null; no '
      'inventes composiciones que no se pueden ver",\n'
      ' "manga": "tipo de manga o null, ej: manga corta, manga larga, sin '
      'mangas",\n'
      ' "cuello": "tipo de cuello o null, ej: redondo, cuello camisa, capucha",\n'
      ' "corte": "corte o null, ej: recto, slim, oversized",\n'
      ' "ajuste": "ajuste aparente o null, ej: ajustado, holgado",\n'
      ' "longitud": "longitud o null, ej: a la cadera, al tobillo",\n'
      ' "cierre": "tipo de cierre o null, ej: botones, cremallera, sin '
      'cierre",\n'
      ' "detalles": "detalles visibles breves o null",\n'
      ' "estilo": "uno de: Casual, Formal, Deportivo, Callejero, Clásico",\n'
      ' "formalidad": número de 1 a 5,\n'
      ' "estaciones": ["Primavera","Verano","Otono","Invierno"],\n'
      ' "usos": ["ocasiones adecuadas en español, ej: oficina, paseo"],\n'
      ' "temp_min": número en °C, temperatura mínima cómoda de uso,\n'
      ' "temp_max": número en °C, temperatura máxima cómoda de uso,\n'
      ' "confianza": número entre 0 y 1 de confianza global\n'
      '}\n'
      'Reglas:\n'
      '- Usa null (o lista vacía) para cualquier atributo que no puedas '
      'identificar con razonable seguridad. Nunca inventes datos.\n'
      '- El HEX del color debe ser el que ves en pantalla, sin ajustarlo a '
      'una paleta.\n'
      '- material_aparente es solo una estimación visual: si no se distingue '
      'el tejido, pon null.\n'
      '- temp_min y temp_max deben ser coherentes con la categoría (un abrigo '
      'no es para 35 °C) y con el grosor aparente de la prenda.';
}
