import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart'
    show Icons, Key, ListView, Scrollable, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tevisto/app.dart';
import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/repositories/outfit_repository.dart'
    show ConjuntoConPrendas;
import 'package:tevisto/data/services/meteo_service.dart';
import 'package:tevisto/providers/app_providers.dart';
import 'package:tevisto/providers/meteo_providers.dart';
import 'package:tevisto/providers/outfit_diario_providers.dart';

void main() {
  late AppDatabase baseDatosPruebas;

  /// Sin red en las pruebas: el servicio de meteorología responde error y
  /// la pantalla muestra el aviso correspondiente. El contador de prendas
  /// se simula con un stream simple para no dejar temporizadores de Drift
  /// pendientes en el entorno de pruebas.
  sobrecargas() => [
        baseDatosProvider.overrideWithValue(baseDatosPruebas),
        totalPrendasProvider.overrideWith((ref) => Stream.value(0)),
        // Los resúmenes del inicio usan consultas reales: en pruebas se
        // simulan para no dejar streams de Drift pendientes al desmontar.
        resumenArmarioProvider.overrideWith((ref) => Future.value((0, 0))),
        prendasRecientesProvider
            .overrideWith((ref) => Stream.value(const <Prenda>[])),
        estadisticasInicioProvider.overrideWith((ref) =>
            Stream.value(const EstadisticasInicio(
                total: 0, colores: 0, porcentajeUso: 0))),
        meteoServiceProvider.overrideWith((ref) => MeteoService(
              cliente: MockClient((request) async => http.Response('no', 500)),
            )),
      ];

  setUp(() {
    baseDatosPruebas = AppDatabase.paraPruebas(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseDatosPruebas.close();
  });

  testWidgets('La aplicación arranca y muestra la navegación principal', (
    tester,
  ) async {
    // Barra inferior flotante: se prueba en formato teléfono.
    tester.view.physicalSize = const Size(430 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(overrides: sobrecargas(), child: const TevistoApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Los destinos de la navegación existen (Inicio, Armario, Conjuntos,
    // Perfil; Calendario se abre desde Inicio/Conjuntos).
    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Armario'), findsWidgets);
    expect(find.text('Conjuntos'), findsWidgets);
    expect(find.text('Perfil'), findsWidgets);
    expect(find.byKey(const Key('bar-anadir')), findsOneWidget);
  });

  testWidgets('La navegación cambia de pantalla', (tester) async {
    await tester.pumpWidget(
      ProviderScope(overrides: sobrecargas(), child: const TevistoApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.person_outline).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // La cabecera de perfil y sus accesos están visibles.
    expect(find.text('Historial'), findsOneWidget);

    // La primera sección de ajustes queda debajo: se desplaza hasta ella
    // usando el deslizador de la propia pantalla de perfil.
    final listaPerfil = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    ).first;
    await tester.scrollUntilVisible(
      find.text('Ubicación meteorológica'),
      200,
      scrollable: listaPerfil,
    );
    expect(find.text('Ubicación meteorológica'), findsOneWidget);
  });

  testWidgets(
      'En móvil estrecho y con texto grande no hay desbordamiento '
      '("Conjuntos" y botones de una sola línea)', (tester) async {
    // Pantalla de teléfono (430 lógicos) y escala de texto por encima de la
    // accesibilidad normal; la app limita el escalado a 1.2 para que las
    // pestañas y botones no se partan.
    tester.view.physicalSize = const Size(430 * 3, 900 * 3);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.4;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...sobrecargas(),
          // Historial y planificados vacíos: evita el spinner infinito de
          // la consulta real de Drift bajo el reloj falso de las pruebas.
          historialProvider
              .overrideWith((ref) => Stream.value(const <ConjuntoConPrendas>[])),
          planificadosProvider.overrideWith(
              (ref) => Stream.value(const <ConjuntoConPrendas>[])),
        ],
        child: const TevistoApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Las pestañas de la barra inferior siguen legibles en una sola línea.
    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Armario'), findsWidgets);
    expect(find.text('Conjuntos'), findsWidgets);
    expect(find.text('Perfil'), findsWidgets);

    // Recorrer las pantallas sin errores de render (los desbordes de filas
    // lanzan excepción y hacen fallar la prueba). «Calendario» ya no es una
    // pestaña (se abre desde Inicio/Conjuntos) y no se toca aquí:
    // table_calendar no se puede renderizar en pruebas de widget (fallo de
    // entorno, no de la app); su layout se valida en el emulador.
    for (final (etiqueta, clave) in [
      ('Armario', 'bar-1'),
      ('Conjuntos', 'bar-2'),
      ('Perfil', 'bar-4'),
    ]) {
      await tester.tap(find.byKey(Key(clave)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull,
          reason: 'Pantalla $etiqueta con desbordamiento en móvil estrecho');
    }
    // Deja que cualquier temporizador de refresco (meteorología, etc.) se
    // agote antes de acabar la prueba.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  });
}
