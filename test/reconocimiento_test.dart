import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tevisto/data/services/reconocimiento_service.dart';
import 'package:tevisto/domain/models/enums.dart';

void main() {
  final jsonValido = '''
  {
    "nombre": "Camisa blanca de vestir",
    "categoria": "Camisas",
    "subcategoria": "manga larga",
    "color_principal": {"nombre": "azul marino", "hex": "#1A2A5E", "confianza": 0.9},
    "colores_secundarios": [{"nombre": "blanco", "hex": "#FAFAFA"}],
    "estampado": "liso",
    "textura": "lisa",
    "material_aparente": "algodón",
    "manga": "manga larga",
    "cuello": "cuello camisa",
    "corte": "recto",
    "ajuste": "regular",
    "longitud": "a la cadera",
    "cierre": "botones",
    "detalles": "puños con botón",
    "estilo": "Formal",
    "formalidad": 4,
    "estaciones": ["Primavera", "Otono"],
    "usos": ["oficina", "reuniones"],
    "temp_min": 10,
    "temp_max": 28,
    "confianza": 0.9
  }
  ''';

  String respuestaDe(String contenido) => jsonEncode({
        'choices': [
          {
            'message': {'content': contenido},
          }
        ],
      });

  ReconocimientoIA servicioCon(String cuerpo) => ReconocimientoIA(
        cliente: MockClient((request) async =>
            http.Response(cuerpo, 200, headers: {
              'content-type': 'application/json',
            })),
      );

  test('Interpreta una respuesta JSON completa', () {
    final s = servicioCon(respuestaDe(jsonValido))
        .interpretarRespuesta(jsonValido);

    expect(s, isNotNull);
    expect(s!.nombre, 'Camisa blanca de vestir');
    expect(s.categoria, Categoria.camisas);
    expect(s.subcategoria, 'manga larga');
    expect(s.colorPrincipal?.hex, '#1A2A5E');
    expect(s.colorPrincipal?.nombre, 'azul marino');
    expect(s.coloresSecundarios.single.hex, '#FAFAFA');
    expect(s.estilo, Estilo.formal);
    expect(s.formalidad, 4);
    expect(s.estaciones, {Estacion.primavera, Estacion.otono});
    expect(s.tempMin, 10);
    expect(s.tempMax, 28);
    expect(s.material, 'algodón');
    expect(s.manga, 'manga larga');
    expect(s.cuello, 'cuello camisa');
    expect(s.cierre, 'botones');
    expect(s.usos, ['oficina', 'reuniones']);
    expect(s.confianza, 0.9);
  });

  test('Acepta JSON dentro de cercas de código markdown', () {
    final conCercas = '```json\n$jsonValido\n```';
    final s = servicioCon(respuestaDe(conCercas))
        .interpretarRespuesta(conCercas);
    expect(s, isNotNull);
    expect(s!.categoria, Categoria.camisas);
  });

  test('Acepta respuestas PARCIALES: baja confianza no invalida el resto', () {
    final parcial = '''
    {
      "categoria": "Pantalones",
      "color_principal": {"hex": "#336699"},
      "confianza": 0.4
    }
    ''';
    final s = servicioCon(respuestaDe(parcial)).interpretarRespuesta(parcial);
    expect(s, isNotNull);
    expect(s!.categoria, Categoria.pantalones);
    expect(s.colorPrincipal?.hex, '#336699');
    expect(s.material, isNull);
    expect(s.estilo, isNull);
  });

  test('Los HEX inválidos se descartan y los válidos se normalizan', () {
    final j = '''
    {
      "color_principal": {"hex": "rojo"},
      "colores_secundarios": [{"hex": "abc"}, {"hex": "#ff00ff"}]
    }
    ''';
    final s = servicioCon(respuestaDe(j)).interpretarRespuesta(j);
    expect(s, isNotNull);
    expect(s!.colorPrincipal?.hex, isNull);
    // «abc» es HEX abreviado válido (#AABBCC), se expande y normaliza.
    expect(s.coloresSecundarios.first.hex, '#AABBCC');
    expect(s.coloresSecundarios.last.hex, '#FF00FF');
  });

  test('Formalidad fuera de rango se acota a 1-5', () {
    final j = '{"formalidad": 9, "categoria": "Camisetas"}';
    final s = servicioCon(respuestaDe(j)).interpretarRespuesta(j);
    expect(s!.formalidad, 5);
  });

  test('Temperaturas invertidas se intercambian', () {
    final j = '{"temp_min": 30, "temp_max": 5, "categoria": "Camisetas"}';
    final s = servicioCon(respuestaDe(j)).interpretarRespuesta(j);
    expect(s!.tempMin, 5);
    expect(s.tempMax, 30);
  });

  test('Categorías desconocidas no rompen la sugerencia', () {
    final j = '{"categoria": "nave espacial", "estilo": "Casual"}';
    final s = servicioCon(respuestaDe(j)).interpretarRespuesta(j);
    expect(s, isNotNull);
    expect(s!.categoria, isNull);
    expect(s.estilo, Estilo.casual);
  });

  test('Sinónimos frecuentes de categoría se reconocen', () {
    final j = '{"categoria": "zapatillas de deporte"}';
    final s = servicioCon(respuestaDe(j)).interpretarRespuesta(j);
    expect(s!.categoria, Categoria.calzado);
  });

  test('Rechaza texto sin JSON válido', () {
    final s = servicioCon(respuestaDe('Lo siento, no lo sé'))
        .interpretarRespuesta('Lo siento, no lo sé');
    expect(s, isNull);
  });

  test('analizar lanza ErrorIA de configuración si no hay ficha válida',
      () async {
    final servicio = ReconocimientoIA(
      cliente: MockClient((request) async => http.Response('', 200)),
    );
    expect(
      () => servicio.analizar(
        rutaFoto: 'x.jpg',
        config: const ConfigIA(activado: false),
      ),
      throwsA(isA<ErrorIA>()),
    );
  });

  test('analizar lanza ErrorIA de configuración si falta el archivo',
      () async {
    final servicio = ReconocimientoIA(
      cliente: MockClient((request) async => http.Response('', 200)),
    );
    try {
      await servicio.analizar(
        rutaFoto: 'no_existe_seguramente.jpg',
        config: const ConfigIA(
          activado: true,
          endpoint: 'https://api.ejemplo.test/v1/chat/completions',
          modelo: 'prueba',
          clave: 'clave',
        ),
      );
      fail('Debía lanzar ErrorIA');
    } on ErrorIA catch (e) {
      expect(e.tipo, TipoErrorIA.configuracion);
    }
  });

  test('Error 401 se traduce a error de autenticación', () async {
    final temporal = Directory.systemTemp.createTempSync('tevisto_ia');
    addTearDown(() => temporal.deleteSync(recursive: true));
    final foto = File('${temporal.path}${Platform.pathSeparator}f.jpg');
    await foto.writeAsBytes([1, 2, 3]);

    final servicio = ReconocimientoIA(
      cliente: MockClient((request) async => http.Response('No', 401)),
    );
    try {
      await servicio.analizar(
        rutaFoto: foto.path,
        config: const ConfigIA(
          activado: true,
          endpoint: 'https://api.ejemplo.test/v1/chat/completions',
          modelo: 'prueba',
          clave: 'clave',
        ),
      );
      fail('Debía lanzar ErrorIA');
    } on ErrorIA catch (e) {
      expect(e.tipo, TipoErrorIA.autenticacion);
      expect(e.mensaje.contains('clave'), isTrue);
    }
  });

  test('Un 400 (sin visión) se traduce a modelo incompatible', () async {
    final temporal = Directory.systemTemp.createTempSync('tevisto_ia');
    addTearDown(() => temporal.deleteSync(recursive: true));
    final foto = File('${temporal.path}${Platform.pathSeparator}f.jpg');
    await foto.writeAsBytes([1, 2, 3]);

    final servicio = ReconocimientoIA(
      cliente: MockClient((request) async => http.Response('{"error":'
          '{"message":"model does not support images"}}', 400)),
    );
    try {
      await servicio.analizar(
        rutaFoto: foto.path,
        config: const ConfigIA(
          activado: true,
          endpoint: 'https://api.ejemplo.test/v1/chat/completions',
          modelo: 'texto',
          clave: 'clave',
        ),
      );
      fail('Debía lanzar ErrorIA');
    } on ErrorIA catch (e) {
      expect(e.tipo, TipoErrorIA.modeloIncompatible);
    }
  });

  test('ConfigIA.valida: Ollama local funciona SIN clave', () {
    const ollama = ConfigIA(
      activado: true,
      endpoint: 'http://localhost:11434/v1/chat/completions',
      modelo: 'llava',
      clave: '',
    );
    expect(ollama.valida, isTrue);
    expect(ollama.necesitaClave, isFalse);
    expect(ollama.esLocal, isTrue);
  });

  test('ConfigIA.valida: la nube exige clave y https', () {
    const nubeSinClave = ConfigIA(
      activado: true,
      endpoint: 'https://api.openai.com/v1/chat/completions',
      modelo: 'gpt-4o-mini',
      clave: '',
    );
    expect(nubeSinClave.valida, isFalse);

    const nubeConClave = ConfigIA(
      activado: true,
      endpoint: 'https://api.openai.com/v1/chat/completions',
      modelo: 'gpt-4o-mini',
      clave: 'sk-prueba',
    );
    expect(nubeConClave.valida, isTrue);

    const httpRemoto = ConfigIA(
      activado: true,
      endpoint: 'http://api.openai.com/v1/chat/completions',
      modelo: 'gpt-4o-mini',
      clave: 'sk-prueba',
    );
    expect(httpRemoto.valida, isFalse);
  });

  test('aJson nunca serializa la clave API', () {
    const config = ConfigIA(
      activado: true,
      endpoint: 'https://api.openai.com/v1/chat/completions',
      modelo: 'gpt-4o-mini',
      clave: 'secreto',
    );
    final json = config.aJson();
    expect(json.containsKey('clave'), isFalse);
    expect(jsonEncode(json).contains('secreto'), isFalse);
  });

  test('deJson descarta claves heredadas de versiones antiguas', () {
    final config = ConfigIA.deJson({
      'activado': true,
      'endpoint': 'https://api.openai.com/v1/chat/completions',
      'modelo': 'gpt-4o-mini',
      'clave': 'antigua',
    });
    expect(config.clave, isEmpty);
  });
}
