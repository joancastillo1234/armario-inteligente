import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tevisto/data/services/prenda_online_service.dart';

void main() {
  test('Lee og:title y og:image, resolviendo una URL relativa', () async {
    final cliente = MockClient((req) async {
      if (req.url.path == '/producto') {
        return http.Response(
          '<html><head>'
          '<meta property="og:title" content="Chaqueta de moto &amp; cuero">'
          '<meta property="og:image" content="/img/chaqueta.jpg">'
          '</head></html>',
          200,
          headers: {'content-type': 'text/html; charset=utf-8'},
        );
      }
      return http.Response.bytes(Uint8List.fromList([1, 2, 3, 4]), 200);
    });
    final servicio = PrendaOnlineService(cliente: cliente);
    final prenda = await servicio.cargar('https://tienda.example/producto');

    expect(prenda.titulo, 'Chaqueta de moto & cuero');
    expect(prenda.imagenUrl, '/img/chaqueta.jpg');
    expect(prenda.imagenBytes, [1, 2, 3, 4]);
    servicio.liberar();
  });

  test('Acepta meta con content antes de property y twitter:image', () async {
    final cliente = MockClient((req) async {
      if (req.url.path == '/p') {
        return http.Response(
          '<meta content="Camiseta" property="og:title">'
          '<meta name="twitter:image" content="https://cdn.example/c.png">',
          200,
        );
      }
      return http.Response.bytes(Uint8List.fromList([9, 9]), 200);
    });
    final servicio = PrendaOnlineService(cliente: cliente);
    final prenda = await servicio.cargar('https://tienda.example/p');
    expect(prenda.titulo, 'Camiseta');
    expect(prenda.imagenUrl, 'https://cdn.example/c.png');
    expect(prenda.imagenBytes, [9, 9]);
    servicio.liberar();
  });

  test('Sin og:image usa el <title> de la página y lo indica con null',
      () async {
    final servicio = PrendaOnlineService(
      cliente: MockClient((req) async => http.Response(
            '<html><head><title>Sudadera roja</title></head></html>',
            200,
          )),
    );
    final prenda = await servicio.cargar('https://tienda.example/sudadera');
    expect(prenda.titulo, 'Sudadera roja');
    expect(prenda.imagenUrl, isNull);
    expect(prenda.imagenBytes, isNull);
    servicio.liberar();
  });

  test('Un enlace inválido se rechaza con un mensaje claro', () async {
    final servicio = PrendaOnlineService(
      cliente: MockClient((req) async => http.Response('', 200)),
    );
    await expectLater(
      servicio.cargar('no es un enlace'),
      throwsA(isA<FormatException>().having(
        (e) => e.message,
        'mensaje',
        contains('enlace'),
      )),
    );
    servicio.liberar();
  });

  test('Una respuesta de error de la tienda se explica sin romper', () async {
    final servicio = PrendaOnlineService(
      cliente: MockClient((req) async => http.Response('no', 404)),
    );
    await expectLater(
      servicio.cargar('https://tienda.example/no-existe'),
      throwsA(isA<FormatException>().having(
        (e) => e.message,
        'mensaje',
        contains('404'),
      )),
    );
    servicio.liberar();
  });
}
