import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/core/utils/colores.dart';
import 'package:tevisto/data/services/analisis_prenda_service.dart';
import 'package:tevisto/data/services/image_service.dart';

MuestraColor muestra(String hex, double porcentaje, {double confianza = 0.8}) {
  return MuestraColor(
    hex: hex,
    nombre: nombreHumanoDeColor(colorDeHex(hex)),
    porcentaje: porcentaje,
    confianza: confianza,
  );
}

void main() {
  group('componerNombrePrenda', () {
    test('Combina tipo fiable con color fiable', () {
      final nombre = componerNombrePrenda(
        subcategoria: 'camisa',
        confianza: 0.62,
        margen: 0.3,
        paleta: [
          muestra('#1B2A4A', 0.6),
          muestra('#F7F6F2', 0.25),
        ],
      );
      expect(nombre, 'Camisa azul marino');
    });

    test('Confianza baja no compone nada (sin falsa certeza)', () {
      expect(
        componerNombrePrenda(
          subcategoria: 'jersey',
          confianza: 0.1,
          margen: 0.01,
          paleta: [muestra('#616161', 0.7)],
        ),
        isNull,
      );
    });

    test('Probabilidad alta pero empatada (margen bajo) no es fiable', () {
      expect(
        componerNombrePrenda(
          subcategoria: 'chaqueta',
          confianza: 0.55,
          margen: 0.02,
          paleta: [muestra('#4A3020', 0.7)],
        ),
        isNull,
      );
    });

    test('Color con poca presencia no entra en el nombre', () {
      expect(
        componerNombrePrenda(
          subcategoria: 'camisa',
          confianza: 0.6,
          margen: 0.2,
          paleta: [muestra('#F7F6F2', 0.1, confianza: 0.3)],
        ),
        'Camisa',
      );
    });

    test('Nunca acepta nombres tipo hash o identificadores internos', () {
      for (final basura in [
        'scaled 8c70a52e 39e7 441a',
        '3f9a1c8b7e5d441a9f1234',
        'imagen_123',
      ]) {
        expect(
          componerNombrePrenda(
            subcategoria: basura,
            confianza: 0.9,
            margen: 0.4,
            paleta: [muestra('#121212', 0.8)],
          ),
          isNull,
          reason: '$basura no debería convertirse en nombre',
        );
      }
    });

    test('Sin paleta el nombre usa solo el tipo', () {
      expect(
        componerNombrePrenda(
          subcategoria: 'americana',
          confianza: 0.7,
          margen: 0.25,
          paleta: const [],
        ),
        'Americana',
      );
    });
  });

  group('OrigenAtributo', () {
    test('Etiqueta todos los orígenes', () {
      expect(OrigenAtributo.detectado.etiqueta, 'detectado');
      expect(OrigenAtributo.estimado.etiqueta, 'estimado');
      expect(OrigenAtributo.regla.etiqueta, 'inferido por reglas');
      expect(OrigenAtributo.usuario.etiqueta, 'escrito por ti');
    });
  });

  group('MuestraColor', () {
    test('aJson serializa hex, nombre, presencia y confianza', () {
      final m = muestra('#1B2A4A', 0.55);
      final json = m.aJson();
      expect(json['hex'], '#1B2A4A');
      expect(json['nombre'], isA<String>());
      expect(json['porcentaje'], 0.55);
      expect(json['confianza'], isA<num>());
    });

    test('El color de la muestra se puede convertir', () {
      expect(muestra('#1B2A4A', 0.5).color.toARGB32() & 0xFFFFFF, 0x1B2A4A);
    });
  });
}
