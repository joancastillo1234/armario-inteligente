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
}
