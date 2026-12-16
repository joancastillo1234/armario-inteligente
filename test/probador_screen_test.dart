import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialApp, Size;

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/providers/app_providers.dart';
import 'package:tevisto/ui/screens/probador_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('Probador: dos pestañas, aviso honesto y subida de prenda',
      (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [baseDatosProvider.overrideWithValue(db)],
        child: const MaterialApp(home: ProbadorScreen(porRol: {})),
      ),
    );
    await tester.pumpAndSettle();

    // Pestañas y aviso de que todo es una estimación, siempre visibles.
    expect(find.text('Mi conjunto'), findsOneWidget);
    expect(find.text('Prenda online'), findsOneWidget);
    expect(find.textContaining('ESTIMACIONES'), findsOneWidget);
    expect(find.textContaining('Avatar genérico'), findsOneWidget);
    // Sin foto del avatar, invita a subirla.
    expect(find.text('Sube una foto de tu cuerpo'), findsOneWidget);

    // Pestaña de prenda online: enlace, carga y opción de foto propia.
    await tester.tap(find.text('Prenda online'));
    await tester.pumpAndSettle();
    expect(find.text('Enlace del producto'), findsOneWidget);
    expect(find.text('Subir foto o captura de la prenda'), findsOneWidget);
    expect(find.textContaining('ESTIMACIONES'), findsOneWidget);
  });
}
