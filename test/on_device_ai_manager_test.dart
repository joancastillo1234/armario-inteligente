import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/services/on_device_ai_manager.dart';

void main() {
  group('Motor de IA local (OnDeviceAIManager)', () {
    late OnDeviceAIManager manager;

    setUp(() {
      manager = OnDeviceAIManager.instancia;
    });

    test('Registro y obtención de modelos', () {
      manager.registrarModelo(
        id: 'clasificador_prendas',
        ruta: 'assets/models/clasificador_prendas.onnx',
        tipo: 'clasificacion',
        tamañoBytes: 14 * 1024 * 1024,
        sha256: 'abc123',
        licencia: 'Apache-2.0',
        requiereGPU: false,
        memoriaMinimaMB: 256,
      );

      final modelos = manager.modelosRegistrados;
      expect(modelos.length, 1);
      expect(modelos.first.id, 'clasificador_prendas');
      expect(modelos.first.tipo, 'clasificacion');
    });

    test('Modelos por tipo', () {
      manager.registrarModelo(
        id: 'modelo1',
        ruta: 'assets/models/modelo1.onnx',
        tipo: 'clasificacion',
        tamañoBytes: 1024,
        sha256: 'abc',
        licencia: 'Apache-2.0',
        requiereGPU: false,
        memoriaMinimaMB: 128,
      );
      manager.registrarModelo(
        id: 'modelo2',
        ruta: 'assets/models/modelo2.onnx',
        tipo: 'pose',
        tamañoBytes: 1024,
        sha256: 'def',
        licencia: 'Apache-2.0',
        requiereGPU: false,
        memoriaMinimaMB: 128,
      );

      final clasificadores = manager.modelosPorTipo('clasificacion');
      expect(clasificadores.length, 2);

      final poses = manager.modelosPorTipo('pose');
      expect(poses.length, 1);
    });

    test('Carga y liberación de modelos', () async {
      manager.registrarModelo(
        id: 'modelo_test',
        ruta: 'assets/models/test.onnx',
        tipo: 'clasificacion',
        tamañoBytes: 1024,
        sha256: 'test123',
        licencia: 'Apache-2.0',
        requiereGPU: false,
        memoriaMinimaMB: 128,
      );

      // El archivo no existe, así que no debería cargar
      final resultado = await manager.cargarModelo('modelo_test');
      expect(resultado, isFalse);

      // No debería estar cargado
      expect(manager.estaCargado('modelo_test'), isFalse);
    });

    test('Liberación de modelos', () async {
      manager.registrarModelo(
        id: 'modelo_test2',
        ruta: 'assets/models/test2.onnx',
        tipo: 'clasificacion',
        tamañoBytes: 1024,
        sha256: 'test456',
        licencia: 'Apache-2.0',
        requiereGPU: false,
        memoriaMinimaMB: 128,
      );

      await manager.cargarModelo('modelo_test2');
      // El archivo no existe, pero el método cargarModelo intenta leer el archivo
      // Como no existe, no se carga. Probamos liberar un modelo que no está cargado.
      await manager.liberarModelo('modelo_test2');
      expect(manager.estaCargado('modelo_test2'), isFalse);
    });

    test('Capacidades del dispositivo', () async {
      final capacidades = await manager.detectarCapacidades();
      expect(capacidades.ramTotalMB, greaterThan(0));
      expect(capacidades.ramDisponibleMB, greaterThan(0));
      expect(capacidades.abi, isNotEmpty);
    });

    test('Puede cargar modelo', () async {
      manager.registrarModelo(
        id: 'modelo_test3',
        ruta: 'assets/models/test3.onnx',
        tipo: 'clasificacion',
        tamañoBytes: 1024,
        sha256: 'test789',
        licencia: 'Apache-2.0',
        requiereGPU: false,
        memoriaMinimaMB: 128,
      );

      // El archivo no existe, así que no debería poder cargar
      final puedeCargar = await manager.puedeCargarModelo('modelo_test3');
      expect(puedeCargar, isFalse);
    });
  });
}