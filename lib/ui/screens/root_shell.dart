import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import 'ajustes_screen.dart';
import 'armario_screen.dart';
import 'calendario_screen.dart';
import 'conjuntos_screen.dart';
import 'home_screen.dart';

/// Contenedor principal de navegación.
///
/// En pantallas estrechas (teléfono) usa una barra inferior; en pantallas
/// anchas (Windows/tableta) usa un riel lateral de navegación.
///
/// Destinos: Inicio, Armario, Conjuntos (centro), Calendario y Perfil.
/// Rotación, Historial y Maleta se abren desde Inicio (accesos rápidos)
/// y desde Perfil.
///
/// Al arrancar lanza la limpieza de fotografías huérfanas (archivos que
/// quedaron sin referencia por una edición interrumpida).
class RootShell extends ConsumerStatefulWidget {
  const RootShell({super.key});

  @override
  ConsumerState<RootShell> createState() => _RootShellState();
}

class _RootShellState extends ConsumerState<RootShell> {
  int _indice = 0;
  Timer? _limpiezaProgramada;

  @override
  void initState() {
    super.initState();
    // Tras el primer frame y con margen, para no estorbar al arranque.
    _limpiezaProgramada = Timer(const Duration(seconds: 10), _limpiarHuerfanos);
  }

  @override
  void dispose() {
    _limpiezaProgramada?.cancel();
    super.dispose();
  }

  Future<void> _limpiarHuerfanos() async {
    try {
      final referidas = await ref.read(itemRepoProvider).rutasFotosReferidas();
      await ref
          .read(imageServiceProvider)
          .limpiarHuerfanos(referidas);
    } catch (_) {
      // La limpieza es un mantenimiento: si falla, no molesta.
    }
  }

  List<Widget> get _pantallas => [
        HomeScreen(alCambiarPestana: (i) => setState(() => _indice = i)),
        const ArmarioScreen(),
        const ConjuntosScreen(),
        const CalendarioScreen(),
        const AjustesScreen(),
      ];

  static const List<String> _titulos = [
    'Inicio',
    'Mi Armario',
    'Conjuntos',
    'Calendario',
    'Perfil',
  ];

  /// Icono central destacado: colgador en círculo champagne (como la
  /// referencia premium).
  static Widget _iconoConjuntos(bool seleccionado) => Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: seleccionado
              ? AppTheme.champagne
              : AppTheme.champagne.withValues(alpha: 0.16),
        ),
        child: Icon(
          Icons.dry_cleaning,
          size: 24,
          color: seleccionado ? const Color(0xFF2A1B08) : AppTheme.champagne,
        ),
      );

  static List<NavigationRailDestination> get _destinosRail => [
        const NavigationRailDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home),
          label: Text('Inicio', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.checkroom_outlined),
          selectedIcon: Icon(Icons.checkroom),
          label: Text('Armario', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        NavigationRailDestination(
          icon: _iconoConjuntos(false),
          selectedIcon: _iconoConjuntos(true),
          label: const Text('Conjuntos', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.calendar_month_outlined),
          selectedIcon: Icon(Icons.calendar_month),
          label: Text('Calendario', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
        const NavigationRailDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: Text('Perfil', maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.sizeOf(context).width;
    // Puntos de ruptura M3: compacto <600, medio 600-840, expandido >840.
    final enPantallaAncha = ancho >= 600;

    if (enPantallaAncha) {
      return Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _indice,
              onDestinationSelected: (i) {
                HapticFeedback.selectionClick();
                setState(() => _indice = i);
              },
              labelType: ancho >= 840
                  ? NavigationRailLabelType.all
                  : NavigationRailLabelType.selected,
              leading: const SizedBox(height: 8),
              destinations: _destinosRail,
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: _conTitulo(_pantallas[_indice]),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(_titulos[_indice])),
      body: _pantallas[_indice],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indice,
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          setState(() => _indice = i);
        },
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          const NavigationDestination(
            icon: Icon(Icons.checkroom_outlined),
            selectedIcon: Icon(Icons.checkroom),
            label: 'Armario',
          ),
          NavigationDestination(
            icon: _iconoConjuntos(false),
            selectedIcon: _iconoConjuntos(true),
            label: 'Conjuntos',
          ),
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Calendario',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }

  /// En pantallas anchas cada pantalla pone su propio título en una barra
  /// superior ligera.
  Widget _conTitulo(Widget pantalla) {
    return Column(
      children: [
        AppBar(title: Text(_titulos[_indice]), automaticallyImplyLeading: false),
        Expanded(child: pantalla),
      ],
    );
  }
}
