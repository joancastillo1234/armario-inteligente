import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/services/atributos_locales.dart';
import 'package:tevisto/domain/models/enums.dart';

void main() {
  test('Camiseta: material, cuello, estilo y ocasiones típicos', () {
    final a = AtributosLocales.estimar(
      categoria: Categoria.camisetas,
      subcategoria: '',
      tieneColoresSecundarios: false,
    );
    expect(a['material'], 'Algodón');
    expect(a['cuello'], 'Redondo');
    expect(a['estilo'], Estilo.casual);
    expect(a['formalidad'], 1);
    expect((a['usos'] as List<String>).contains('Casual'), isTrue);
    expect(a.containsKey('estampado'), isFalse,
        reason: 'Sin colores secundarios no se sugiere multicolor');
  });

  test('Pantalón vaquero usa denim; un chino es más formal', () {
    final vaquero = AtributosLocales.estimar(
      categoria: Categoria.pantalones,
      subcategoria: 'vaquero',
      tieneColoresSecundarios: false,
    );
    expect(vaquero['material'], 'Denim');
    expect(vaquero['estilo'], Estilo.casual);

    final chino = AtributosLocales.estimar(
      categoria: Categoria.pantalones,
      subcategoria: 'chino',
      tieneColoresSecundarios: false,
    );
    expect(chino['estilo'], Estilo.formal);
    expect(chino['formalidad'], 4);
  });

  test('Con colores secundarios se sugiere multicolor', () {
    final a = AtributosLocales.estimar(
      categoria: Categoria.camisetas,
      subcategoria: '',
      tieneColoresSecundarios: true,
    );
    expect(a['estampado'], 'Multicolor');
  });

  test('Deportiva: técnica, estilo deportivo y ocasión Deporte', () {
    final a = AtributosLocales.estimar(
      categoria: Categoria.ropaDeportiva,
      subcategoria: 'malla',
      tieneColoresSecundarios: false,
    );
    expect(a['material'], 'Poliéster técnico');
    expect(a['estilo'], Estilo.deportivo);
    expect((a['usos'] as List<String>), ['Deporte']);
  });

  group('Metadatos de sastrería y capas', () {
    test('Camisa de vestir: capa base, estructurada y rango térmico', () {
      final a = AtributosLocales.estimar(
        categoria: Categoria.camisas,
        subcategoria: 'de vestir',
        tieneColoresSecundarios: false,
      );
      expect(a['rolEstructural'], 'camisa');
      expect(a['nivelCapa'], 1);
      expect(a['estructura'], 'estructurada');
      expect(a['tempMin'], isA<num>());
      expect(a['tempMax'], isA<num>());
    });

    test('Blazer: capa 3, estructurada, con solapa', () {
      final a = AtributosLocales.estimar(
        categoria: Categoria.chaquetas,
        subcategoria: 'blazer',
        tieneColoresSecundarios: false,
      );
      expect(a['rolEstructural'], 'blazer');
      expect(a['nivelCapa'], 3);
      expect(a['estructura'], 'estructurada');
      expect(a['solapa'], 'si');
      expect(a['aislamiento'], 1);
    });

    test('Abrigo plum: capa 4 y máximo aislamiento', () {
      final a = AtributosLocales.estimar(
        categoria: Categoria.abrigos,
        subcategoria: 'plumífero',
        tieneColoresSecundarios: false,
      );
      expect(a['rolEstructural'], 'abrigo');
      expect(a['nivelCapa'], 4);
      expect(a['aislamiento'], 4);
    });

    test('Lino: temporada primavera/verano y aislamiento ligero', () {
      final a = AtributosLocales.estimar(
        categoria: Categoria.camisas,
        subcategoria: 'lino',
        tieneColoresSecundarios: false,
      );
      expect(a['aislamiento'], 0);
      expect(a['estaciones'], {Estacion.primavera, Estacion.verano});
    });
  });

  group('Confianza independiente por atributo', () {
    test('Subcategoría concreta sube la confianza y varía por atributo', () {
      final generica = AtributosLocales.confianzas(
        categoria: Categoria.camisetas,
        subcategoria: '',
      );
      final concreta = AtributosLocales.confianzas(
        categoria: Categoria.camisas,
        subcategoria: 'de vestir',
      );
      expect(concreta['rolEstructural']!,
          greaterThan(generica['rolEstructural']!));
      expect(concreta['material'] != concreta['aislamiento'], isTrue,
          reason: 'Cada atributo tiene su propia confianza');
      for (final c in concreta.values) {
        expect(c, inInclusiveRange(0.2, 0.85));
      }
      expect(
        AtributosLocales.confianzas(categoria: null, subcategoria: 'x'),
        isEmpty,
      );
    });
  });
}
