import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/services/clasificador_local.dart';

/// Prueba END-TO-END del clasificador local con el modelo real y una
/// fotografÃ­a real de una camiseta (Wikimedia Commons).
///
/// Requiere que `onnxruntime.dll` estÃ© accesible para el proceso de
/// pruebas (en desarrollo se copia junto a flutter_tester.exe).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('El modelo real clasifica una camiseta sin conexiÃ³n', () async {
    final foto = File('test/datos/camiseta_prueba.jpg');
    expect(foto.existsSync(), isTrue,
        reason: 'Falta la fotografÃ­a de prueba');

    final clasificador = await ClasificadorLocal.cargar();
    expect(clasificador, isNotNull,
        reason: 'El runtime ONNX no se pudo cargar');

    final sugerencia = await clasificador!.analizar(foto.readAsBytesSync());

    // Con una camiseta clara en el encuadre debe reconocer el tipo.
    expect(sugerencia, isNotNull,
        reason: 'El modelo no reconociÃ³ la prenda de la foto');
    expect(sugerencia!.categoria, isNotNull);
    // ignore: avoid_print
    print('ClasificaciÃ³n: ${sugerencia.categoria?.etiqueta} Â· '
        '${sugerencia.subcategoria} Â· confianza '
        '${(sugerencia.confianza * 100).toStringAsFixed(1)}%');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
