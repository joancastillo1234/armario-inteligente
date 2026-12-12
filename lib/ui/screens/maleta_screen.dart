import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/colores.dart';
import '../../domain/models/enums.dart';
import '../../domain/viaje/maleta.dart';
import '../../providers/app_providers.dart';
import '../../providers/meteo_providers.dart';

/// Maleta inteligente: propone qué llevar según el inventario real, la
/// duración del viaje y el tipo de viaje. Todo local; sin previsiones
/// inventadas.
class MaletaScreen extends ConsumerStatefulWidget {
  const MaletaScreen({super.key});

  @override
  ConsumerState<MaletaScreen> createState() => _MaletaScreenState();
}

class _MaletaScreenState extends ConsumerState<MaletaScreen> {
  DateTime _inicio = DateTime.now().add(const Duration(days: 7));
  int _dias = 4;
  TipoViaje _tipo = TipoViaje.casual;
  MaletaSugerida? _propuesta;
  bool _generando = false;
  final Set<int> _metidas = {};

  DateTime get _fin =>
      DateTime(_inicio.year, _inicio.month, _inicio.day)
          .add(Duration(days: _dias - 1));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Maleta inteligente')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _formulario(),
          const SizedBox(height: 16),
          if (_generando)
            const Center(child: CircularProgressIndicator())
          else if (_propuesta != null)
            _propuestaWidget()
          else ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer
                    .withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline
                      .withValues(alpha: 0.10),
                ),
              ),
              child: Column(
                children: const [
                  Icon(Icons.luggage_outlined, size: 56),
                  SizedBox(height: 14),
                  Text(
                    'Maleta inteligente',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w700,
                      fontSize: 20,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Elige las fechas y el tipo de viaje, y TEVISTO '
                    'propondrá qué llevar con la ropa que realmente '
                    'tienes, priorizando prendas combinables.',
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _formulario() {
    final formato = DateFormat('EEE d MMM', 'es');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _elegirFechaInicio,
                    icon: const Icon(Icons.flight_takeoff, size: 18),
                    label: Text(formato.format(_inicio)),
                  ),
                ),
                const Padding(padding: EdgeInsets.symmetric(horizontal: 6)),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _elegirFechaFin,
                    icon: const Icon(Icons.flight_land, size: 18),
                    label: Text(formato.format(_fin)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final tipo in TipoViaje.values)
                  ChoiceChip(
                    label: Text(tipo.etiqueta),
                    selected: _tipo == tipo,
                    onSelected: (_) => setState(() => _tipo = tipo),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _generando ? null : _generar,
                icon: const Icon(Icons.auto_fix_high),
                label: const Text('Generar propuesta'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _elegirFechaInicio() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _inicio,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (fecha != null) setState(() => _inicio = fecha);
  }

  Future<void> _elegirFechaFin() async {
    final fecha = await showDatePicker(
      context: context,
      initialDate: _fin,
      firstDate: _inicio,
      lastDate: _inicio.add(const Duration(days: 29)),
    );
    if (fecha != null) {
      setState(() {
        _dias = fecha
                .difference(DateTime(_inicio.year, _inicio.month, _inicio.day))
                .inDays +
            1;
      });
    }
  }

  Future<void> _generar() async {
    setState(() => _generando = true);
    try {
      final itemRepo = ref.read(itemRepoProvider);
      final ajustes = ref.read(ajustesRepoProvider);

      final disponibles = await itemRepo.disponibles();
      final perfil = await ajustes.leerPerfil();
      final meteo = ref.read(previsionProvider).value?.datos;

      final propuesta = GeneradorMaletas().generar(
        solicitud: SolicitudMaleta(
            inicio: _inicio, fin: _fin, tipo: _tipo),
        disponibles: disponibles,
        combinacionesRecientes: const [],
        perfil: perfil.vacia ? null : perfil,
        previsionDias: meteo?.dias,
      );
      setState(() {
        _propuesta = propuesta;
        _metidas.clear();
      });
    } finally {
      if (mounted) setState(() => _generando = false);
    }
  }

  Widget _propuestaWidget() {
    final propuesta = _propuesta!;
    final esquema = Theme.of(context).colorScheme;
    final union = propuesta.unionPorRol();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: esquema.primaryContainer.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${propuesta.totalPrendas} prendas para ${propuesta.porDia.length} días',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                for (final e in propuesta.explicaciones)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text('• ${e.truncate(160)}',
                        style: const TextStyle(fontSize: 12)),
                  ),
                for (final f in propuesta.faltan)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text('⚠ $f',
                        style: TextStyle(
                            fontSize: 12,
                            color: esquema.error,
                            fontWeight: FontWeight.w600)),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        for (final entrada in union.entries) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(_tituloRol(entrada.key),
                style: Theme.of(context).textTheme.titleSmall),
          ),
          for (final prenda in entrada.value)
            CheckboxListTile(
              value: _metidas.contains(prenda.id),
              onChanged: (v) => setState(() {
                v! ? _metidas.add(prenda.id) : _metidas.remove(prenda.id);
              }),
              title: Text(prenda.nombre,
                  style: TextStyle(
                      decoration: _metidas.contains(prenda.id)
                          ? TextDecoration.lineThrough
                          : null,
                      fontSize: 14)),
              subtitle: Text(
                  '${prenda.categoria.etiqueta}'
                  '${prenda.favorita ? ' · favorita' : ''}',
                  style: const TextStyle(fontSize: 11)),
              secondary: SizedBox(
                width: 52,
                height: 52,
                child: prenda.thumbPath != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(File(prenda.thumbPath!),
                            fit: BoxFit.cover, cacheWidth: 120))
                    : Icon(Icons.checkroom,
                        color: colorDeHex(prenda.colorPrincipal)),
              ),
            ),
          const SizedBox(height: 10),
        ],
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Outfits por día',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 8),
                for (final (fecha, outfit) in propuesta.porDia)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Text(
                      '${DateFormat('EEE d', 'es').format(fecha)}: '
                      '${outfit.todas.map((p) => p.nombre).join(' + ')}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _guardarPlanificados,
                  icon: const Icon(Icons.calendar_month_outlined, size: 18),
                  label: const Text('Guardar en el calendario'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  String _tituloRol(Rol rol) => switch (rol) {
        Rol.parteSuperior => 'Partes superiores',
        Rol.parteInferior => 'Partes inferiores',
        Rol.calzado => 'Calzado',
        Rol.abrigo => 'Abrigos',
        Rol.reloj => 'Relojes',
        Rol.cinturon => 'Cinturones',
        Rol.complemento => 'Complementos',
      };

  /// Guarda los outfits por día como planificados en el calendario.
  Future<void> _guardarPlanificados() async {
    if (_propuesta == null) return;
    final outfitRepo = ref.read(outfitRepoProvider);
    var guardados = 0;
    for (final (fecha, outfit) in _propuesta!.porDia) {
      await outfitRepo.crear(
        fecha: fecha,
        planificado: true,
        ocasion: _tipo.ocasion,
        prendasPorRol: outfit.porRol
            .map((rol, lista) => MapEntry(rol, lista.map((p) => p.id).toList())),
      );
      guardados++;
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$guardados días guardados en el calendario.'),
      ));
    }
  }
}

extension on String {
  String truncate(int max) =>
      length <= max ? this : '${substring(0, max)}…';
}
