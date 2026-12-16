import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/tema_app.dart';
import 'providers/app_providers.dart';
import 'ui/screens/root_shell.dart';

/// Raíz de la aplicación: tema en español y navegación principal.
class TevistoApp extends ConsumerWidget {
  const TevistoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tema = ref.watch(temaProvider).value ?? TemaApp.oscuro;
    return MaterialApp(
      title: 'Armario Inteligente',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.clara,
      darkTheme: AppTheme.oscura,
      // Por defecto, la dirección de arte oscura editorial; el usuario
      // puede elegir claro o seguir al dispositivo desde Ajustes.
      themeMode: tema.themeMode,
      locale: const Locale('es', 'ES'),
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        // El diseño editorial tolera hasta un 20 % de escalado de texto sin
        // romper pestañas ni botones («Calendario», «Otra combinación»).
        minScaleFactor: 0.9,
        maxScaleFactor: 1.2,
        child: child!,
      ),
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es'), Locale('es_ES')],
      home: const RootShell(),
    );
  }
}
