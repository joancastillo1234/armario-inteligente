import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/services/clasificador_local.dart';
import 'package:tevisto/domain/models/enums.dart';

void main() {
  // Subconjunto realista de nombres de ImageNet en sus posiciones
  // habituales (el orden real lo aporta el fichero de etiquetas).
  final nombres = <String>[
    'tench', // 0
    'goldfish', // 1
    'great white shark', // 2
    'jersey, T-shirt, tee shirt', // 3
    'sweatshirt', // 4
    'cardigan', // 5
    'jean', // 6
    'running shoe', // 7
    'sandal', // 8
    'loafer, loafer pump', // 9
    'cowboy boot', // 10
    'cowboy hat', // 11
    'sombrero', // 12
    'sunglass', // 13
    'mitten', // 14
    'sock', // 15
    'bikini', // 16
    'swimming trunks', // 17
    'parka', // 18
    'trench coat', // 19
    'fur coat', // 20
    'gown', // 21
    'pajama, pyjama', // 22
    'stopwatch, stop watch', // 23
    'analog clock', // 24
    'sorrel', // 25 (planta: NO es ropa)
  ];

  group('Construcción del mapa ImageNet → categorías', () {
    final mapa = ClasificadorLocal.construirMapaRopa(nombres);

    test('Reconoce camisetas por «T-shirt» aunque el nombre mencione jersey',
        () {
      expect(mapa[3]?.$1, Categoria.camisetas);
    });

    test('Sudaderas, jerseys y cárdigans', () {
      expect(mapa[4]?.$1, Categoria.sudaderas);
      expect(mapa[5]?.$1, Categoria.jerseys);
    });

    test('Pantalón vaquero', () {
      expect(mapa[6]?.$1, Categoria.pantalones);
      expect(mapa[6]?.$2, 'vaquero');
    });

    test('Calzado: zapatilla, sandalia, mocasín y bota vaquera', () {
      expect(mapa[7]?.$1, Categoria.calzado);
      expect(mapa[8]?.$1, Categoria.calzado);
      expect(mapa[9]?.$1, Categoria.calzado);
      expect(mapa[10]?.$1, Categoria.calzado);
    });

    test('Gorras y sombreros', () {
      expect(mapa[11]?.$1, Categoria.gorras);
      expect(mapa[12]?.$1, Categoria.gorras);
    });

    test('Gafas de sol y guantes', () {
      expect(mapa[13]?.$1, Categoria.gafas);
      expect(mapa[14]?.$1, Categoria.guantes);
    });

    test('Abrigos: parka, gabardina y abrigo de pelo', () {
      expect(mapa[18]?.$1, Categoria.abrigos);
      expect(mapa[19]?.$1, Categoria.abrigos);
      expect(mapa[20]?.$1, Categoria.abrigos);
    });

    test('Ropa de baño como ropa deportiva', () {
      expect(mapa[16]?.$1, Categoria.ropaDeportiva);
      expect(mapa[17]?.$1, Categoria.ropaDeportiva);
    });

    test('Un reloj es reloj, pero un reloj de pared no engaña', () {
      expect(mapa[23]?.$1, Categoria.relojes);
      expect(mapa.containsKey(24), isFalse); // «analog clock» no es ropa
      expect(mapa.containsKey(0), isFalse); // «tench» (pez) no es ropa
      expect(mapa.containsKey(25), isFalse); // «sorrel» no es ropa
    });

    test('Nombres vacíos o desconocidos no generan entradas', () {
      final vacio = ClasificadorLocal.construirMapaRopa(
          List.filled(10, ''));
      expect(vacio, isEmpty);
    });
  });
}
