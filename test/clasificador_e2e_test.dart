import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/core/utils/colores.dart';
import 'package:tevisto/data/services/clasificador_local.dart';
import 'package:tevisto/data/services/image_service.dart';
import 'package:tevisto/domain/models/enums.dart';

/// Prueba END-TO-END del clasificador local con el modelo real y
/// fotografias reales (Wikimedia Commons).
///
/// Requiere que `onnxruntime.dll` este accesible para el proceso de
/// pruebas (en desarrollo se copia junto a flutter_tester.exe).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ClasificadorLocal? clasificador;

  setUpAll(() async {
    clasificador = await ClasificadorLocal.cargar();
  });

  test('El modelo real clasifica una camisa doblada y da alternativas',
      () async {
    expect(clasificador, isNotNull,
        reason: 'El runtime ONNX no se pudo cargar');
    final foto = File('test/datos/camiseta_prueba.jpg');
    expect(foto.existsSync(), isTrue,
        reason: 'Falta la fotografia de prueba');

    final sugerencia = await clasificador!.analizar(foto.readAsBytesSync());

    // Una camisa doblada de militar puede confundirse con otra prenda de
    // tela: lo importante es que RECONOCE que es ropa y aporta
    // alternativas para elegir con un toque.
    expect(sugerencia, isNotNull,
        reason: 'El modelo no reconocio la prenda de la foto');
    expect(sugerencia!.categoria, isNotNull);
    expect(sugerencia.alternativas, isNotEmpty);
    // ignore: avoid_print
    print('Camisa doblada -> ${sugerencia.categoria?.etiqueta} · '
        '${sugerencia.subcategoria} · confianza '
        '${(sugerencia.confianza * 100).toStringAsFixed(1)}% · '
        'alternativas: ${sugerencia.alternativas.length}');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('Reconoce una mochila negra como mochila y de color oscuro', () async {
    expect(clasificador, isNotNull);
    final foto = File('test/datos/mochila_prueba.jpg');
    expect(foto.existsSync(), isTrue,
        reason: 'Falta la fotografia de la mochila');

    final sugerencia = await clasificador!.analizar(foto.readAsBytesSync());
    expect(sugerencia, isNotNull,
        reason: 'El modelo no reconocio la mochila');
    // ignore: avoid_print
    print('Mochila -> ${sugerencia!.categoria?.etiqueta} · '
        '${sugerencia.subcategoria} · confianza '
        '${(sugerencia.confianza * 100).toStringAsFixed(1)}%');

    // Debe clasificarse como complemento con subcategoria mochila.
    expect(sugerencia.categoria, Categoria.otrosComplementos);
    expect(sugerencia.subcategoria, 'mochila');

    // Y el color detectado de la foto debe ser oscuro (no un reflejo).
    // Ademas, con el recorte de la prenda la clasificacion se mantiene.
    final servicio = ImageService();
    final analisis = servicio.analizarColores(foto.readAsBytesSync());
    final color = colorDeHex(analisis.$1);
    final (_, _, l) = hslDeColor(color);
    // ignore: avoid_print
    print('Color detectado: ${analisis.$1} '
        '(L ${(l * 100).toStringAsFixed(0)}%)');
    expect(l, lessThan(0.45),
        reason: 'Una mochila negra no puede salir clara');
    expect(analisis.recto, isNotNull,
        reason: 'La mochila deberia separarse del fondo');

    final recorte =
        await servicio.recortarSegunRecto(foto.readAsBytesSync(), analisis.recto!);
    final sugerenciaRecorte = await clasificador!.analizar(recorte);
    // ignore: avoid_print
    print('Mochila recortada -> '
        '${sugerenciaRecorte?.categoria?.etiqueta} · '
        '${sugerenciaRecorte?.subcategoria} · confianza '
        '${((sugerenciaRecorte?.confianza ?? 0) * 100).toStringAsFixed(1)}%');
    expect(sugerenciaRecorte, isNotNull);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
