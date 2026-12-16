import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show CheckboxListTile, FilledButton, MaterialApp, Size, TextField;

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/providers/app_providers.dart';
import 'package:tevisto/ui/screens/avatar_screen.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  testWidgets('Flujo completo: presentación → medidas → ficha y talla',
      (tester) async {
    // Viewport alto para que la hoja de edición quepa completa y todos los
    // controles sean alcanzables con un tap directo.
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [baseDatosProvider.overrideWithValue(db)],
        child: const MaterialApp(home: AvatarScreen()),
      ),
    );
    await tester.pump();
    await tester.pumpAndSettle();

    // Estado inicial: presentación con el cuerpo real como protagonista.
    expect(find.text('Tu cuerpo es el avatar'), findsOneWidget);
    expect(find.text('Subir mi foto de cuerpo'), findsOneWidget);

    // Abrir la hoja de edición manual.
    await tester.tap(find.text('Poner mis medidas a mano'));
    await tester.pumpAndSettle();

    // El botón de guardar está DESHABILITADO sin consentimiento.
    final guardar = find.ancestor(
      of: find.text('Guardar medidas'),
      matching: find.byType(FilledButton),
    );
    expect(tester.widget<FilledButton>(guardar).onPressed, isNull);

    // Rellenar altura y pecho, dar consentimiento y guardar.
    await tester.enterText(
        find.widgetWithText(TextField, 'Altura (cm)'), '178');
    await tester.enterText(
        find.widgetWithText(TextField, 'Pecho (cm)'), '100');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();
    expect(tester.widget<FilledButton>(guardar).onPressed, isNotNull);
    await tester.tap(find.text('Guardar medidas'));
    await tester.pumpAndSettle();

    // El avatar existe: banner honesto, medidas, recomendación y probador.
    expect(find.text('Mi avatar'), findsOneWidget);
    expect(find.byType(SiluetaAvatar), findsOneWidget);
    expect(find.text('100 cm'), findsOneWidget);
    expect(find.text('Talla superior'), findsOneWidget);
    expect(find.text('Confianza 75%'), findsOneWidget);
    // El banner de honestidad está siempre presente.
    expect(
      find.textContaining('100% precisa'),
      findsOneWidget,
    );
    // Y el acceso al probador.
    expect(find.text('Abrir el probador'), findsOneWidget);
  });
}
