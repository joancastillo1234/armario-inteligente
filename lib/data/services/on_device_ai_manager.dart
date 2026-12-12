import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import '../../domain/models/enums.dart';

/// Gestor centralizado de modelos de IA locales (on-device).
///
/// Coordina la descarga, verificación, inicialización, uso y liberación de
/// modelos de IA que se ejecutan completamente en el dispositivo, sin
/// depender de servidores externos.
///
/// Responsabilidades:
/// - Registro de modelos disponibles.
/// - Descarga y verificación de integridad (SHA-256).
/// - Inicialización y carga perezosa de modelos ONNX.
/// - Liberación de memoria cuando no se usan.
/// - Detección de capacidades del dispositivo (RAM, ABI, etc.).
/// - Selección del mejor runtime disponible.
class OnDeviceAIManager {
  OnDeviceAIManager._();

  static OnDeviceAIManager? _instancia;
  static OnDeviceAIManager get instancia {
    _instancia ??= OnDeviceAIManager._();
    return _instancia!;
  }

  /// Registro de modelos registrados.
  final Map<String, _ModeloRegistrado> _modelos = {};

  /// Modelos actualmente cargados en memoria.
  final Map<String, _ModeloCargado> _cargados = {};

  /// Registra un modelo disponible en el sistema.
  ///
  /// [id] identificador único del modelo.
  /// [ruta] ruta al archivo del modelo en assets o descarga.
  /// [tipo] tipo de modelo (clasificacion, pose, lenguaje, etc.).
  /// [tamañoBytes] tamaño en bytes del archivo.
  /// [sha256] hash SHA-256 para verificación de integridad.
  /// [licencia] tipo de licencia del modelo.
  /// [requiereGPU] si el modelo requiere GPU para funcionar.
  /// [memoriaMinimaMB] memoria mínima recomendada en MB.
  void registrarModelo({
    required String id,
    required String ruta,
    required String tipo,
    required int tamañoBytes,
    required String sha256,
    required String licencia,
    required bool requiereGPU,
    required int memoriaMinimaMB,
  }) {
    _modelos[id] = _ModeloRegistrado(
      id: id,
      ruta: ruta,
      tipo: tipo,
      tamañoBytes: tamañoBytes,
      sha256: sha256,
      licencia: licencia,
      requiereGPU: requiereGPU,
      memoriaMinimaMB: memoriaMinimaMB,
      estado: ModeloEstado.disponible,
    );
  }

  /// Devuelve la lista de modelos registrados.
  List<_ModeloRegistrado> get modelosRegistrados =>
      _modelos.values.toList();

  /// Devuelve los modelos de un tipo específico.
  List<_ModeloRegistrado> modelosPorTipo(String tipo) =>
      _modelos.values.where((m) => m.tipo == tipo).toList();

  /// Verifica si un modelo está cargado en memoria.
  bool estaCargado(String id) => _cargados.containsKey(id);

  /// Carga un modelo en memoria si no está ya cargado.
  ///
  /// Devuelve true si el modelo está disponible para usar.
  Future<bool> cargarModelo(String id) async {
    final modelo = _modelos[id];
    if (modelo == null) return false;
    if (_cargados.containsKey(id)) return true;

    // Verificar integridad antes de cargar.
    final archivo = File(modelo.ruta);
    if (!await archivo.exists()) {
      _modelos[id] = modelo.copyWith(estado: ModeloEstado.noDisponible);
      return false;
    }

    final hash = await _calcularSHA256(archivo);
    if (hash != modelo.sha256) {
      _modelos[id] = modelo.copyWith(estado: ModeloEstado.corrupto);
      return false;
    }

    // TODO: Aquí se cargaría el modelo ONNX real usando ONNX Runtime.
    // Por ahora marcamos como cargado lógicamente.
    _cargados[id] = _ModeloCargado(
      id: id,
      ruta: modelo.ruta,
      tipo: modelo.tipo,
      cargadoEn: DateTime.now(),
    );
    _modelos[id] = modelo.copyWith(estado: ModeloEstado.cargado);
    return true;
  }

  /// Libera un modelo de la memoria.
  Future<void> liberarModelo(String id) async {
    _cargados.remove(id);
    final modelo = _modelos[id];
    if (modelo != null) {
      _modelos[id] = modelo.copyWith(estado: ModeloEstado.disponible);
    }
  }

  /// Libera todos los modelos cargados.
  Future<void> liberarTodos() async {
    _cargados.clear();
    for (final id in _modelos.keys) {
      _modelos[id] = _modelos[id]!.copyWith(estado: ModeloEstado.disponible);
    }
  }

  /// Detecta las capacidades del dispositivo para la IA local.
  ///
  /// Retorna información sobre RAM, ABI, arquitectura y espacio disponible.
  Future<CapacidadesDispositivo> detectarCapacidades() async {
    // En una implementación real se usaría package:device_info_plus y
    // package:package_info_plus para obtener datos reales del dispositivo.
    // Por ahora devolvemos valores por defecto seguros.
    return const CapacidadesDispositivo(
      ramTotalMB: 4096,
      ramDisponibleMB: 2048,
      abi: 'arm64-v8a',
      arquitecturaAndroid: 'arm64',
      versionAndroid: 12,
      soportaGPU: false,
      soportaNPU: false,
      espacioDisponibleMB: 4096,
    );
  }

  /// Determina si un modelo puede cargarse en el dispositivo actual.
  Future<bool> puedeCargarModelo(String id) async {
    final modelo = _modelos[id];
    if (modelo == null) return false;
    final capacidades = await detectarCapacidades();
    return capacidades.espacioDisponibleMB >= modelo.tamañoBytes ~/ (1024 * 1024) &&
        capacidades.ramDisponibleMB >= modelo.memoriaMinimaMB;
  }

  /// Limpia modelos no utilizados para liberar memoria.
  Future<void> limpiarModelosNoUsados() async {
    // En una implementación completa se haría un seguimiento del uso
    // y se liberarían modelos no usados hace tiempo.
    // Por ahora no hay implementación de seguimiento de uso.
  }
}

/// Estado de un modelo en el registro.
enum ModeloEstado {
  disponible,   // Disponible para cargar
  cargado,      // Cargado en memoria
  noDisponible, // Archivo no encontrado
  corrupto,     // Hash SHA-256 no coincide
  descargando,  // En proceso de descarga
  error,        // Error al cargar
}

/// Registro de un modelo en el sistema.
class _ModeloRegistrado {
  _ModeloRegistrado({
    required this.id,
    required this.ruta,
    required this.tipo,
    required this.tamañoBytes,
    required this.sha256,
    required this.licencia,
    required this.requiereGPU,
    required this.memoriaMinimaMB,
    required this.estado,
  });

  final String id;
  final String ruta;
  final String tipo;
  final int tamañoBytes;
  final String sha256;
  final String licencia;
  final bool requiereGPU;
  final int memoriaMinimaMB;
  ModeloEstado estado;

  _ModeloRegistrado copyWith({
    String? id,
    String? ruta,
    String? tipo,
    int? tamañoBytes,
    String? sha256,
    String? licencia,
    bool? requiereGPU,
    int? memoriaMinimaMB,
    ModeloEstado? estado,
  }) {
    return _ModeloRegistrado(
      id: id ?? this.id,
      ruta: ruta ?? this.ruta,
      tipo: tipo ?? this.tipo,
      tamañoBytes: tamañoBytes ?? this.tamañoBytes,
      sha256: sha256 ?? this.sha256,
      licencia: licencia ?? this.licencia,
      requiereGPU: requiereGPU ?? this.requiereGPU,
      memoriaMinimaMB: memoriaMinimaMB ?? this.memoriaMinimaMB,
      estado: estado ?? this.estado,
    );
  }
}

/// Modelo cargado en memoria.
class _ModeloCargado {
  _ModeloCargado({
    required this.id,
    required this.ruta,
    required this.tipo,
    required this.cargadoEn,
  });

  final String id;
  final String ruta;
  final String tipo;
  final DateTime cargadoEn;
}

/// Capacidades del dispositivo para IA local.
class CapacidadesDispositivo {
  const CapacidadesDispositivo({
    required this.ramTotalMB,
    required this.ramDisponibleMB,
    required this.abi,
    required this.arquitecturaAndroid,
    required this.versionAndroid,
    required this.soportaGPU,
    required this.soportaNPU,
    required this.espacioDisponibleMB,
  });

  final int ramTotalMB;
  final int ramDisponibleMB;
  final String abi;
  final String arquitecturaAndroid;
  final int versionAndroid;
  final bool soportaGPU;
  final bool soportaNPU;
  final int espacioDisponibleMB;

  /// Verdadero si el dispositivo tiene suficiente RAM para modelos pesados.
  bool get puedeEjecutarModelosPesados => ramDisponibleMB >= 2048;

  /// Verdadero si el dispositivo es de gama baja.
  bool get esGamaBaja => ramTotalMB < 3072;
}

/// Calcula el hash SHA-256 de un archivo.
Future<String> _calcularSHA256(File archivo) async {
  final bytes = await archivo.readAsBytes();
  final digest = await sha256.convert(bytes);
  return digest.toString();
}

/// Importación de la librería de hash SHA-256.
import 'package:crypto/crypto.dart' show sha256;