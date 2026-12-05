import 'dart:convert';

import 'package:material_ui/material_ui.dart' show Color;

import '../../core/utils/colores.dart';
import '../models/enums.dart';

/// Perfil de estilo del usuario (opcional y editable).
///
/// El motor lo usa como preferencias explicables, no como reglas duras:
/// bonifica lo preferido, penaliza lo evitado y respeta la formalidad
/// habitual sin impedir nunca una combinación razonable.
class PerfilEstilo {
  const PerfilEstilo({
    this.estilosPreferidos = const <Estilo>{},
    this.coloresFavoritos = const <Color>[],
    this.coloresEvitar = const <Color>[],
    this.formalidadHabitual,
  });

  final Set<Estilo> estilosPreferidos;
  final List<Color> coloresFavoritos;
  final List<Color> coloresEvitar;

  /// Formalidad habitual (1-5) o null si el usuario no la define.
  final int? formalidadHabitual;

  bool get vacia =>
      estilosPreferidos.isEmpty &&
      coloresFavoritos.isEmpty &&
      coloresEvitar.isEmpty &&
      formalidadHabitual == null;

  PerfilEstilo copyWith({
    Set<Estilo>? estilosPreferidos,
    List<Color>? coloresFavoritos,
    List<Color>? coloresEvitar,
    int? formalidadHabitual,
  }) =>
      PerfilEstilo(
        estilosPreferidos: estilosPreferidos ?? this.estilosPreferidos,
        coloresFavoritos: coloresFavoritos ?? this.coloresFavoritos,
        coloresEvitar: coloresEvitar ?? this.coloresEvitar,
        formalidadHabitual: formalidadHabitual ?? this.formalidadHabitual,
      );

  Map<String, dynamic> aJson() => {
        'estilos': estilosPreferidos.map((e) => e.index).toList(),
        'colores_favoritos': coloresFavoritos.map(hexDeColor).toList(),
        'colores_evitar': coloresEvitar.map(hexDeColor).toList(),
        'formalidad': formalidadHabitual,
      };

  factory PerfilEstilo.deJson(Map<String, dynamic> j) => PerfilEstilo(
        estilosPreferidos: {
          for (final v in (j['estilos'] as List?) ?? const [])
            if (v is num && v.toInt() >= 0 && v.toInt() < Estilo.values.length)
              Estilo.values[v.toInt()],
        },
        coloresFavoritos: [
          for (final h in (j['colores_favoritos'] as List?) ?? const [])
            if (h is String) colorDeHex(h),
        ],
        coloresEvitar: [
          for (final h in (j['colores_evitar'] as List?) ?? const [])
            if (h is String) colorDeHex(h),
        ],
        formalidadHabitual: (j['formalidad'] as num?)?.toInt(),
      );

  String serializar() => jsonEncode(aJson());

  static PerfilEstilo deserializar(String texto) {
    try {
      return PerfilEstilo.deJson(jsonDecode(texto) as Map<String, dynamic>);
    } catch (_) {
      return const PerfilEstilo();
    }
  }
}
