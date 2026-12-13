/// Información de la compilación, inyectada con `--dart-define` al compilar.
///
/// Se muestra en Ajustes para que cualquier APK instalado pueda
/// identificarse sin depender del nombre del archivo: commit exacto, rama,
/// versión, fecha, firma y hash del APK se registran además en el informe de
/// publicación.
abstract final class BuildInfo {
  static const String commit = String.fromEnvironment(
    'BUILD_COMMIT',
    defaultValue: 'sin-definir',
  );

  static const String rama = String.fromEnvironment(
    'BUILD_BRANCH',
    defaultValue: 'local',
  );

  static const String version = String.fromEnvironment(
    'BUILD_VERSION',
    defaultValue: '0.5.0+3011',
  );

  static const String fecha = String.fromEnvironment(
    'BUILD_DATE',
    defaultValue: '',
  );

  /// SHA-256 del certificado de firma (no del APK).
  static const String firma = String.fromEnvironment(
    'BUILD_FIRMA',
    defaultValue:
        '6215D82458319A08DAB23F16B19DAA130EC5B2D1315C9A67CD8F1BB2096EAFD5',
  );

  /// SHA-256 del archivo APK. Se deja vacío en compilaciones locales de
  /// depuración; en la compilación de publicación se inyecta el valor real.
  static const String apkSha256 = String.fromEnvironment(
    'BUILD_APK_SHA256',
    defaultValue: '',
  );

  static const String canal = String.fromEnvironment(
    'BUILD_CANAL',
    defaultValue: 'local',
  );

  static bool get tieneCommit => commit != 'sin-definir' && commit.isNotEmpty;
}
