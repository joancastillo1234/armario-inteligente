import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:tevisto/core/utils/colores.dart';

void main() {
  group('Conversiones HEX', () {
    test('hexDeColor produce #RRGGBB en mayúsculas', () {
      expect(hexDeColor(const Color(0xFF1A2A5E)), '#1A2A5E');
      expect(hexDeColor(const Color(0xFF000000)), '#000000');
      expect(hexDeColor(const Color(0xFFFFFFFF)), '#FFFFFF');
    });

    test('colorDeHex admite con y sin almohadilla', () {
      expect(colorDeHex('#1A2A5E'), const Color(0xFF1A2A5E));
      expect(colorDeHex('1a2a5e'), const Color(0xFF1A2A5E));
    });

    test('colorDeHex devuelve gris para entradas inválidas', () {
      expect(colorDeHex('no es un color'), const Color(0xFF9E9E9E));
      expect(colorDeHex(''), const Color(0xFF9E9E9E));
      expect(colorDeHex('#12345'), const Color(0xFF9E9E9E));
    });

    test('esHexValido y hexNormalizado validan entradas del selector', () {
      expect(esHexValido('#1A2A5E'), isTrue);
      expect(esHexValido('1A2A5E'), isTrue);
      expect(esHexValido('#GGGGGG'), isFalse);
      expect(esHexValido('#12345'), isFalse);
      expect(hexNormalizado('  1a2a5e '), '#1A2A5E');
      expect(hexNormalizado('#XYZ123'), isNull);
    });
  });

  group('Conversiones HSL', () {
    test('Ida y vuelta HSL conserva el color', () {
      for (final hex in [
        '#FF0000',
        '#00FF80',
        '#0000FF',
        '#F5F5F5',
        '#123456',
        '#C9A227',
      ]) {
        final c = colorDeHex(hex);
        final (h, s, l) = hslDeColor(c);
        final vuelta = colorDeHsl(h, s, l);
        // Tolerancia de redondeo de 1-2 unidades por canal.
        expect((vuelta.r * 255 - c.r * 255).abs(), lessThan(3),
            reason: 'rojo $hex');
        expect((vuelta.g * 255 - c.g * 255).abs(), lessThan(3),
            reason: 'verde $hex');
        expect((vuelta.b * 255 - c.b * 255).abs(), lessThan(3),
            reason: 'azul $hex');
      }
    });

    test('Blanco, negro y gris tienen saturación 0', () {
      expect(hslDeColor(Colors.white).$2, 0);
      expect(hslDeColor(Colors.black).$2, 0);
      expect(hslDeColor(const Color(0xFF808080)).$2, 0);
    });

    test('colorDeHsl genera los tonos puros correctamente', () {
      expect(colorDeHsl(0, 1, 0.5), const Color(0xFFFF0000));
      expect(colorDeHsl(120, 1, 0.5), const Color(0xFF00FF00));
      expect(colorDeHsl(240, 1, 0.5), const Color(0xFF0000FF));
    });
  });

  group('RGB', () {
    test('rgbDeColor extrae los canales', () {
      final (r, g, b) = rgbDeColor(const Color(0xFF0A0B0C));
      expect(r, 0x0A);
      expect(g, 0x0B);
      expect(b, 0x0C);
    });

    test('colorDeRgb acota valores fuera de rango', () {
      expect(colorDeRgb(-5, 300, 128), const Color(0xFF00FF80));
    });
  });

  group('Semántica de colores', () {
    test('Neutros: blancos, negros, grises y poco saturados', () {
      expect(esColorNeutro(Colors.white), isTrue);
      expect(esColorNeutro(Colors.black), isTrue);
      expect(esColorNeutro(const Color(0xFF9E9E9E)), isTrue);
      expect(esColorNeutro(const Color(0xFF1A2A5E)), isFalse);
    });

    test('Armonía: monocromo puntúa más que choques opuestos', () {
      final azul1 = const Color(0xFF1A2A5E);
      final azul2 = const Color(0xFF2A3A6E);
      final amarillo = const Color(0xFFFDD835);
      final gris = const Color(0xFF9E9E9E);

      expect(puntuacionArmoniaColor(azul1, azul2),
          greaterThan(puntuacionArmoniaColor(azul1, amarillo)));
      expect(puntuacionArmoniaColor(azul1, gris), greaterThan(0));
    });

    test('Contraste vertical: parte superior más clara que la inferior bonifica',
        () {
      final claro = const Color(0xFFE6D5B8);
      final oscuro = const Color(0xFF1A1A1A);
      expect(bonificacionContrasteVertical(claro, oscuro), greaterThan(0));
      expect(bonificacionContrasteVertical(oscuro, claro), 0);
    });

    test('textoContraste elige blanco sobre oscuro y oscuro sobre claro',
        () {
      expect(textoContraste(Colors.black), Colors.white);
      expect(textoContraste(Colors.white), const Color(0xFF1A1A1A));
    });
  });

  group('Nombres de color', () {
    test('colorDeNombre reconoce la paleta sin distinguir acentos', () {
      expect(colorDeNombre('azul marino'), const Color(0xFF1A2A5E));
      expect(colorDeNombre('Burdeos'), const Color(0xFF8E2433));
    });

    test('colorDeNombre devuelve null si no coincide', () {
      expect(colorDeNombre('color de marsupial'), isNull);
      expect(colorDeNombre(''), isNull);
    });
  });

  group('Colores secundarios', () {
    test('CSV se convierte en lista y admite varios colores', () {
      final lista = coloresSecundariosDe('#FF0000,#00FF00,#0000FF');
      expect(lista.length, 3);
      expect(lista[0], const Color(0xFFFF0000));
      expect(lista[2], const Color(0xFF0000FF));
    });

    test('CSV vacío o con huecos se ignora', () {
      expect(coloresSecundariosDe(''), isEmpty);
      expect(coloresSecundariosDe(',,'), isEmpty);
    });
  });
}
