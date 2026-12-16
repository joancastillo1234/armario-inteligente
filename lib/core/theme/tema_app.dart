import 'package:material_ui/material_ui.dart';

/// Preferencia de tema de la aplicación, persistida en la tabla de ajustes.
///
/// El valor por defecto histórico de TEVISTO es el tema oscuro editorial;
/// el usuario puede cambiarlo a claro o dejar que siga al dispositivo.
enum TemaApp {
  oscuro,
  claro,
  sistema;

  String get clave => switch (this) {
        TemaApp.oscuro => 'oscuro',
        TemaApp.claro => 'claro',
        TemaApp.sistema => 'sistema',
      };

  String get etiqueta => switch (this) {
        TemaApp.oscuro => 'Oscuro',
        TemaApp.claro => 'Claro',
        TemaApp.sistema => 'Sistema',
      };

  IconData get icono => switch (this) {
        TemaApp.oscuro => Icons.dark_mode_outlined,
        TemaApp.claro => Icons.light_mode_outlined,
        TemaApp.sistema => Icons.brightness_auto_outlined,
      };

  ThemeMode get themeMode => switch (this) {
        TemaApp.oscuro => ThemeMode.dark,
        TemaApp.claro => ThemeMode.light,
        TemaApp.sistema => ThemeMode.system,
      };

  static TemaApp desdeClave(String? valor) => switch (valor) {
        'claro' => TemaApp.claro,
        'sistema' => TemaApp.sistema,
        _ => TemaApp.oscuro,
      };
}
