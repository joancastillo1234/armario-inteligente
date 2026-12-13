import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/services/clasificador_local.dart';
import 'package:tevisto/domain/models/enums.dart';

/// Pruebas de contrato del clasificador local CLIP.
///
/// No ejecutan ONNX (eso lo cubre `clasificador_e2e_test.dart`): verifican que
/// los recursos empaquetados son coherentes con lo que el código declara, de
/// modo que un cambio de modelo sin actualizar metadatos o etiquetas falle aquí.
void main() {
  const rutaModelo = 'assets/models/clip_prendas.onnx';
  const rutaEtiquetas = 'assets/models/clip_prendas_etiquetas.json';

  late Map<String, dynamic> etiquetasJson;

  setUpAll(() {
    etiquetasJson = jsonDecode(File(rutaEtiquetas).readAsStringSync())
        as Map<String, dynamic>;
  });

  group('Metadatos del modelo local', () {
    test('El asset del modelo existe y su tamaño coincide con los metadatos',
        () {
      final archivo = File(rutaModelo);
      expect(archivo.existsSync(), isTrue,
          reason: 'Falta $rutaModelo en assets/models');
      expect(archivo.lengthSync(), ClasificadorLocal.info.bytes,
          reason: 'El tamaño real del ONNX no coincide con '
              'ClasificadorLocal.info.bytes');
    });

    test('El hash declarado tiene formato SHA-256', () {
      expect(
        ClasificadorLocal.info.sha256,
        matches(RegExp(r'^[0-9a-f]{64}$')),
        reason: 'Debe registrarse el SHA-256 real del archivo, no "PENDIENTE"',
      );
    });

    test('La identidad del modelo es CLIP ViT-B/32 y la licencia es MIT', () {
      expect(ClasificadorLocal.info.id, 'openai/clip-vit-base-patch32');
      expect(ClasificadorLocal.info.licencia.toUpperCase(), contains('MIT'));
      expect(ClasificadorLocal.info.entrada, contains('224'));
      expect(ClasificadorLocal.info.salida, contains('512'));
    });

    test('El JSON de etiquetas declara el mismo modelo y licencia', () {
      expect(etiquetasJson['modelo'], ClasificadorLocal.info.id);
      expect(
        (etiquetasJson['licencia'] as String).toUpperCase(),
        contains('MIT'),
      );
      final entrada = etiquetasJson['entrada'] as Map<String, dynamic>;
      expect(entrada['alto'], 224);
      expect(entrada['ancho'], 224);
    });
  });

  group('Etiquetas de prenda', () {
    late List<EtiquetaPrenda> etiquetas;

    setUpAll(() {
      etiquetas = (etiquetasJson['etiquetas'] as List)
          .map((e) => EtiquetaPrenda.desdeJson(e as Map<String, dynamic>))
          .toList(growable: false);
    });

    test('Hay 25 etiquetas con vectores de 512 dimensiones', () {
      expect(etiquetas, hasLength(25));
      for (final e in etiquetas) {
        expect(e.embedding, hasLength(512),
            reason: 'La etiqueta ${e.subcategoria} no mide 512');
      }
    });

    test('Cada vector está normalizado (norma ≈ 1)', () {
      for (final e in etiquetas) {
        final norma =
            math.sqrt(e.embedding.fold<double>(0, (a, b) => a + b * b));
        expect(norma, closeTo(1.0, 1e-3),
            reason: 'Vector no normalizado: ${e.subcategoria}');
      }
    });

    test('Todas las etiquetas apuntan a categorías reales de TEVISTO', () {
      final validas = Categoria.values.toSet();
      for (final e in etiquetas) {
        expect(validas, contains(e.categoria));
      }
    });

    test('Están cubiertas todas las categorías de prenda y accesorio', () {
      final cubiertas = etiquetas.map((e) => e.categoria).toSet();
      // Falda y vestido no tienen categoría propia en TEVISTO y se agrupan
      // como complementos, pero el resto debe estar cubierto.
      const exigidas = {
        Categoria.camisetas,
        Categoria.camisas,
        Categoria.polos,
        Categoria.jerseys,
        Categoria.sudaderas,
        Categoria.chaquetas,
        Categoria.abrigos,
        Categoria.pantalones,
        Categoria.bermudas,
        Categoria.ropaDeportiva,
        Categoria.calzado,
        Categoria.relojes,
        Categoria.cinturones,
        Categoria.sombreros,
        Categoria.gorras,
        Categoria.bufandas,
        Categoria.guantes,
        Categoria.gafas,
      };
      expect(cubiertas.containsAll(exigidas), isTrue,
          reason: 'Faltan categorías: ${exigidas.difference(cubiertas)}');
    });

    test('No hay subcategorías duplicadas', () {
      final vistas = <String>{};
      for (final e in etiquetas) {
        expect(vistas.add(e.subcategoria), isTrue,
            reason: 'Subcategoría duplicada: ${e.subcategoria}');
      }
    });
  });

  group('Umbrales', () {
    test('El umbral fiable es mayor que el mínimo y ambos están en (0,1)', () {
      expect(ClasificadorLocal.umbralFiable,
          greaterThan(ClasificadorLocal.umbralMinimo));
      expect(ClasificadorLocal.umbralMinimo, greaterThan(0));
      expect(ClasificadorLocal.umbralFiable, lessThanOrEqualTo(1));
    });
  });
}
