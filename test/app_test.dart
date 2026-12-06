import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show Icons, ListView, Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:tevisto/app.dart';
import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/data/services/meteo_service.dart';
import 'package:tevisto/providers/app_providers.dart';
import 'package:tevisto/providers/meteo_providers.dart';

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
    await tester.pumpWidget(
      ProviderScope(overrides: sobrecargas(), child: const TevistoApp()),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    // Los cinco destinos de navegación existen.
    expect(find.text('Inicio'), findsWidgets);
    expect(find.text('Armario'), findsWidgets);
    expect(find.text('Conjuntos'), findsWidgets);
    expect(find.text('Calendario'), findsWidgets);
    expect(find.text('Perfil'), findsWidgets);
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
}
