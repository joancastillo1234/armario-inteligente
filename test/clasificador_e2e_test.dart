import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/core/utils/colores.dart';
import 'package:tevisto/data/services/clasificador_local.dart';
import 'package:tevisto/data/services/image_service.dart';
import 'package:tevisto/domain/models/enums.dart';

/// Prueba END-TO-END del clasificador local con el modelo real y fotografías
/// reales (Wikimedia Commons).
///
/// Requiere que `onnxruntime.dll` esté accesible para el proceso de pruebas
/// (en desarrollo se copia junto a flutter_tester.exe).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ClasificadorLocal? clasificador;

  setUpAll(() async {
    clasificador = await ClasificadorLocal.cargar();
  });

  test('El modelo real expone un resultado tipado para una fotografía',
      () async {
    expect(clasificador, isNotNull,
        reason: ClasificadorLocal.mensajeEstado ??
            'El runtime ONNX no se pudo cargar');
    expect(ClasificadorLocal.listo, isTrue,
        reason: 'El modelo debe quedar verificado tras una inferencia real');

    final foto = File('test/datos/camiseta_prueba.jpg');
    expect(foto.existsSync(), isTrue,
        reason: 'Falta la fotografía de prueba');

    final resultado = await clasificador!.analizar(foto.readAsBytesSync());

    // El análisis nunca devuelve "nada": o acierta, o explica que no está
    // seguro, o describe el fallo.
    switch (resultado) {
      case AnalisisLocalOk ok:
        expect(ok.alternativas, isNotEmpty);
        expect(ok.confianza, greaterThan(0));
        // ignore: avoid_print
        print('Camisa doblada -> ${ok.categoria.etiqueta} · '
            '${ok.subcategoria} · confianza '
            '${(ok.confianza * 100).toStringAsFixed(1)}% · '
            'alternativas: ${ok.alternativas.length} · '
            '${ok.latencia.inMilliseconds} ms');
      case AnalisisLocalSinCoincidencia sin:
        // ignore: avoid_print
        print('Camisa doblada -> sin coincidencia '
            '(${(sin.confianzaMaxima * 100).toStringAsFixed(1)}% máx.)');
        expect(sin.alternativas, isNotEmpty,
            reason: 'Aun sin superar el umbral debe ofrecer hipótesis');
      case AnalisisLocalError error:
        fail('El análisis local falló: ${error.mensaje} ${error.detalle}');
    }
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('Reconoce una mochila negra como mochila y de color oscuro', () async {
    expect(clasificador, isNotNull);
    final foto = File('test/datos/mochila_prueba.jpg');
    expect(foto.existsSync(), isTrue,
        reason: 'Falta la fotografía de la mochila');

    final resultado = await clasificador!.analizar(foto.readAsBytesSync());
    final ok = resultado is AnalisisLocalOk ? resultado : null;
    expect(ok, isNotNull,
        reason: 'El modelo no reconoció la mochila: $resultado');
    // ignore: avoid_print
    print('Mochila -> ${ok!.categoria.etiqueta} · '
        '${ok.subcategoria} · confianza '
        '${(ok.confianza * 100).toStringAsFixed(1)}%');

    // Debe clasificarse como complemento con subcategoría mochila.
    expect(ok.categoria, Categoria.otrosComplementos);
    expect(ok.subcategoria, 'mochila');

    // Y el color detectado debe ser oscuro (no un reflejo). La foto es una
    // mochila gris-marrón oscura sobre fondo oscuro: el principal ronda el
    // 45-50 % de luminosidad con la paleta por presencia, nunca un tono
    // claro. Se exige L < 0.55 y que la prenda se haya separado del fondo.
    final servicio = ImageService();
    final analisis = servicio.analizarColores(foto.readAsBytesSync());
    final color = colorDeHex(analisis.$1);
    final (_, _, l) = hslDeColor(color);
    // ignore: avoid_print
    print('Color detectado: ${analisis.$1} '
        '(L ${(l * 100).toStringAsFixed(0)}%)');
    expect(l, lessThan(0.55),
        reason: 'La mochila oscura no puede salir clara');
    expect(analisis.fondoSeparado, isTrue,
        reason: 'La mochila debería separarse del fondo');
    expect(analisis.recto, isNotNull,
        reason: 'La mochila debería separarse del fondo');

    final recorte = await servicio.recortarSegunRecto(
        foto.readAsBytesSync(), analisis.recto!);
    final resultadoRecorte = await clasificador!.analizar(recorte);
    expect(resultadoRecorte, isA<AnalisisLocalOk>());
    final okRecorte = resultadoRecorte as AnalisisLocalOk;
    // ignore: avoid_print
    print('Mochila recortada -> ${okRecorte.categoria.etiqueta} · '
        '${okRecorte.subcategoria} · confianza '
        '${(okRecorte.confianza * 100).toStringAsFixed(1)}%');
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('Distingue una chaqueta de motorista como chaqueta', () async {
    expect(clasificador, isNotNull);
    final foto = File('test/datos/commons/chaqueta_moto_0.jpg');
    expect(foto.existsSync(), isTrue,
        reason: 'Falta la fotografía de chaqueta de moto');

    final resultado = await clasificador!.analizar(foto.readAsBytesSync());
    expect(resultado, isA<AnalisisLocalOk>(),
        reason: 'El análisis debe completarse, no devolver null ni silencio');
    final ok = resultado as AnalisisLocalOk;
    expect(ok.categoria, Categoria.chaquetas,
        reason: 'Una chaqueta de motorista no puede salir como '
            '${ok.categoria.etiqueta}');
    expect(
      const {'chaqueta de cuero', 'chaqueta de moto', 'chaqueta'},
      contains(ok.subcategoria),
      reason: 'La subcategoría reconocida fue "${ok.subcategoria}": la foto '
          'es una chaqueta de motorista y la etiqueta debe ser de chaqueta '
          'de cuero o de moto, nunca una sudadera o bomber',
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('Un archivo ilegible produce un error tipado, no un falso éxito',
      () async {
    expect(clasificador, isNotNull);
    final resultado =
        await clasificador!.analizar(Uint8List.fromList([1, 2, 3, 4]));
    expect(resultado, isA<AnalisisLocalError>());
    final error = resultado as AnalisisLocalError;
    expect(error.tipo, TipoErrorAnalisis.imagenIlegible);
    expect(error.reintentable, isFalse);
  }, timeout: const Timeout(Duration(minutes: 3)));
}
