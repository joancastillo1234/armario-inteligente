import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Interfaz mínima de almacenamiento de secretos del dispositivo.
///
/// Permite sustituir la implementación real en pruebas y encapsula la
/// elección de mecanismos por plataforma.
abstract class AlmacenSecretos {
  Future<String?> leer(String clave);

  Future<void> guardar(String clave, String valor);

  Future<void> borrar(String clave);
}

/// Almacenamiento seguro multiplataforma mediante [FlutterSecureStorage]:
///
/// - **Android**: cifrado respaldado por el Keystore del sistema, ligado
///   al dispositivo.
/// - **Windows**: credenciales cifradas por usuario (DPAPI/CNG); nadie más
///   que el mismo usuario de Windows en el mismo equipo puede leerlas.
///
/// La clave API de la IA vive aquí, nunca en la base de datos ni en las
/// copias de seguridad.
class AlmacenSeguro implements AlmacenSecretos {
  AlmacenSeguro({FlutterSecureStorage? plataforma})
      : _plataforma = plataforma ?? const FlutterSecureStorage();

  final FlutterSecureStorage _plataforma;

  @override
  Future<String?> leer(String clave) async {
    try {
      return await _plataforma.read(key: clave);
    } catch (_) {
      // Fallo del almacén (p. ej. Keystore corrupto): devolver nulo y no
      // romper la aplicación; el usuario reintroduce la clave.
      return null;
    }
  }

  @override
  Future<void> guardar(String clave, String valor) async {
    try {
      await _plataforma.write(key: clave, value: valor);
    } catch (_) {
      // Silencioso a propósito: si el almacén no está disponible se sigue
      // funcionando sin persistir el secreto en esta sesión.
    }
  }

  @override
  Future<void> borrar(String clave) async {
    try {
      await _plataforma.delete(key: clave);
    } catch (_) {
      // Ignorado: borrar un secreto que no se puede tocar no es crítico.
    }
  }
}

/// Clave bajo la que se guarda el secreto de la IA en el almacenamiento
/// seguro. Es el único identificador admitido; nunca el valor.
const String claveSecretaIA = 'ia_clave_api';
