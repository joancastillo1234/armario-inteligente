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
import 'importar_screen.dart';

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
    _comprobarBackupMensual();
  }

  /// Si el usuario activó las copias mensuales y aún no hay ninguna de este
  /// mes, crea una en segundo plano sin bloquear el arranque.
  Future<void> _comprobarBackupMensual() async {
    try {
      final ruta = await ref
          .read(copiaSeguridadProvider)
          .backupMensualAutomaticoSiToca();
      if (ruta != null && mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text('Copia mensual automática creada:\n$ruta'),
          ),
        );
      }
    } catch (_) {
      // Una copia fallida nunca debe impedir usar la app.
    }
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
      body: SafeArea(
        bottom: false,
        child: _pantallas[_indice],
      ),
      bottomNavigationBar: _BarraInferior(
        seleccionado: _indice,
        alElegir: (i) {
          HapticFeedback.selectionClick();
          setState(() => _indice = i);
        },
        alAnadir: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const ImportarScreen()),
        ),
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

/// Barra inferior flotante de la referencia: 4 pestañas (Inicio, Armario,
/// Conjuntos, Perfil) con la **percha central** como acción principal que
/// abre «Añadir prenda». Fondo pizarra, borde sutil, icono de trazo fino y
/// acento melocotón en la pestaña activa.
class _BarraInferior extends StatelessWidget {
  const _BarraInferior({
    required this.seleccionado,
    required this.alElegir,
    required this.alAnadir,
  });

  final int seleccionado;
  final ValueChanged<int> alElegir;
  final VoidCallback alAnadir;

  @override
  Widget build(BuildContext context) {
    final oscuro = Theme.of(context).brightness == Brightness.dark;
    final esquema = Theme.of(context).colorScheme;
    final fondoBarra = oscuro ? AppTheme.superficieAlt : const Color(0xFFFFFFFF);

    Widget item({
      required Key key,
      required IconData icono,
      required IconData iconoActivo,
      required String etiqueta,
      required int indice,
    }) {
      final activo = seleccionado == indice;
      return Expanded(
        child: InkWell(
          key: key,
          onTap: () => alElegir(indice),
          borderRadius: BorderRadius.circular(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                activo ? iconoActivo : icono,
                size: 22,
                color: activo ? esquema.primary : esquema.onSurfaceVariant,
              ),
              const SizedBox(height: 3),
              Text(
                etiqueta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                  color: activo ? esquema.primary : esquema.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.fromLTRB(10, 0, 10, 8 + MediaQuery.paddingOf(context).bottom * 0.2),
      child: Container(
        decoration: BoxDecoration(
          color: fondoBarra,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: esquema.outline.withValues(alpha: oscuro ? 0.55 : 0.2),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: oscuro ? 0.55 : 0.12),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: SizedBox(
            height: 66,
            child: Row(
              children: [
                item(
                  key: const Key('bar-0'),
                  icono: Icons.home_outlined,
                  iconoActivo: Icons.home,
                  etiqueta: 'Inicio',
                  indice: 0,
                ),
                item(
                  key: const Key('bar-1'),
                  icono: Icons.checkroom_outlined,
                  iconoActivo: Icons.checkroom,
                  etiqueta: 'Armario',
                  indice: 1,
                ),
                // Percha central: acción principal «Añadir prenda».
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      key: const Key('bar-anadir'),
                      onTap: alAnadir,
                      child: Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: esquema.primary,
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.12),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: esquema.primary.withValues(alpha: 0.4),
                              blurRadius: 16,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Icon(
                          Icons.dry_cleaning,
                          size: 25,
                          color: esquema.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
                item(
                  key: const Key('bar-2'),
                  icono: Icons.dry_cleaning,
                  iconoActivo: Icons.dry_cleaning,
                  etiqueta: 'Conjuntos',
                  indice: 2,
                ),
                item(
                  key: const Key('bar-4'),
                  icono: Icons.person_outline,
                  iconoActivo: Icons.person,
                  etiqueta: 'Perfil',
                  indice: 4,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
