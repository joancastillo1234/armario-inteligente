import 'dart:convert';

import '../../domain/outfit/perfil_estilo.dart';
import '../database/app_database.dart';

/// Ajustes de la aplicación guardados en la base de datos local.
class AjustesRepository {
  AjustesRepository(this._db);

  final AppDatabase _db;

  /// Perfil de estilo del usuario (preferencias del motor). Vacío si el
  /// usuario no lo ha configurado nunca.
  Future<PerfilEstilo> leerPerfil() async {
    final texto = await leer('perfil_estilo');
    if (texto == null || texto.isEmpty) return const PerfilEstilo();
    return PerfilEstilo.deserializar(texto);
  }

  Future<void> guardarPerfil(PerfilEstilo perfil) =>
      guardar('perfil_estilo', perfil.serializar());

  Future<String?> leer(String clave) async {
    final fila = await (_db.select(_db.ajustes)
          ..where((t) => t.clave.equals(clave)))
        .getSingleOrNull();
    return fila?.valor;
  }

  Future<void> guardar(String clave, String valor) async {
    await _db.into(_db.ajustes).insertOnConflictUpdate(
          AjustesCompanion.insert(clave: clave, valor: valor),
        );
  }

  Future<void> guardarJson(String clave, Object? valor) =>
      guardar(clave, jsonEncode(valor));

  Future<Map<String, dynamic>?> leerJson(String clave) async {
    final bruto = await leer(clave);
    if (bruto == null || bruto.isEmpty) return null;
    try {
      return jsonDecode(bruto) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Días sin repetir un mismo outfit completo (por defecto, 60).
  Future<int> diasSinRepetir() async {
    final valor = await leer('dias_sin_repetir');
    final n = int.tryParse(valor ?? '');
    return (n == null || n < 1) ? 60 : n;
  }

  Future<void> setDiasSinRepetir(int dias) =>
      guardar('dias_sin_repetir', dias.clamp(1, 365).toString());
}
