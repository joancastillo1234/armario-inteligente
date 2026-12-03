import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tevisto/data/database/app_database.dart';
import 'package:tevisto/domain/busqueda/busqueda_natural.dart';
import 'package:tevisto/domain/models/enums.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.paraPruebas(NativeDatabase.memory());
  });

  tearDown(() async => db.close());

  Future<Prenda> insertar({
    required String nombre,
    required Categoria categoria,
    String color = '#1565C0',
    String secundarios = '',
    double? tempMin,
    double? tempMax,
    Set<Estacion>? estaciones,
    Estilo estilo = Estilo.casual,
    Disponibilidad disponibilidad = Disponibilidad.disponible,
  }) async {
    final id = await db.into(db.items).insert(ItemsCompanion.insert(
          nombre: nombre,
          categoria: categoria,
          colorPrincipal: color,
          coloresSecundarios: Value(secundarios),
          tempMin: Value(tempMin),
          tempMax: Value(tempMax),
          estaciones: Value(estaciones ?? Estacion.values.toSet()),
          estilo: Value(estilo),
          disponibilidad: Value(disponibilidad),
        ));
    return (await (db.select(db.items)..where((t) => t.id.equals(id)))
        .getSingle());
  }

  test('«camisetas azul marino» filtra por categoría y color', () async {
    final camiseta = await insertar(
      nombre: 'Camiseta marino',
      categoria: Categoria.camisetas,
      color: '#1A2A5E',
    );
    await insertar(
        nombre: 'Pantalón marino', categoria: Categoria.pantalones);
    await insertar(
        nombre: 'Camiseta verde', categoria: Categoria.camisetas,
        color: '#43A047');

    final f = interpretarBusqueda('camisetas azul marino');
    expect(f.categoria, Categoria.camisetas);
    expect(f.colores, isNotEmpty);

    final cumpleCamiseta = cumpleFiltros(camiseta, f);
    expect(cumpleCamiseta, isTrue);
  });

  test('«ropa para días fríos» solo pasa prendas de frío', () async {
    final abrigo = await insertar(
      nombre: 'Abrigo',
      categoria: Categoria.abrigos,
      tempMin: -5,
      tempMax: 10,
    );
    final camiseta = await insertar(
      nombre: 'Camiseta',
      categoria: Categoria.camisetas,
      tempMin: 18,
      tempMax: 40,
    );

    final f = interpretarBusqueda('ropa para días fríos');
    expect(f.tempMaxDeseada, isNotNull);
    expect(cumpleFiltros(abrigo, f), isTrue);
    expect(cumpleFiltros(camiseta, f), isFalse);
  });

  test('«prendas deportivas» filtra por estilo', () async {
    final deportiva = await insertar(
      nombre: 'Malla',
      categoria: Categoria.ropaDeportiva,
      estilo: Estilo.deportivo,
    );
    final formal = await insertar(
      nombre: 'Camisa formal',
      categoria: Categoria.camisas,
      estilo: Estilo.formal,
    );

    final f = interpretarBusqueda('prendas deportivas');
    expect(f.estilo, Estilo.deportivo);
    expect(cumpleFiltros(deportiva, f), isTrue);
    expect(cumpleFiltros(formal, f), isFalse);
  });

  test('«pantalones para verano» filtra por estación', () async {
    final veraniego = await insertar(
      nombre: 'Pantalón de lino',
      categoria: Categoria.pantalones,
      estaciones: {Estacion.verano},
      tempMin: 22,
      tempMax: 42,
    );
    final invernal = await insertar(
      nombre: 'Pantalón grueso',
      categoria: Categoria.pantalones,
      estaciones: {Estacion.invierno},
      tempMin: -5,
      tempMax: 15,
    );

    final f = interpretarBusqueda('pantalones para verano');
    expect(f.categoria, Categoria.pantalones);
    expect(f.estacion, Estacion.verano);
    expect(cumpleFiltros(veraniego, f), isTrue);
    expect(cumpleFiltros(invernal, f), isFalse);
  });

  test('Colores secundarios también cuentan para el filtro cromático',
      () async {
    final prenda = await insertar(
      nombre: 'Camiseta con detalles',
      categoria: Categoria.camisetas,
      color: '#1A1A1A',
      secundarios: '#FF0000',
    );

    final f = interpretarBusqueda('camisetas rojas');
    expect(cumpleFiltros(prenda, f), isTrue);
  });

  test('Consulta sin palabras clave no filtra nada', () {
    final f = interpretarBusqueda('cualquier cosa sin sentido');
    expect(f.vacia, isTrue);
    expect(f.etiquetas, isEmpty);
  });

  test('Disponibilidad se interpreta («limpia», «lavándose»)', () async {
    expect(interpretarBusqueda('camisas limpias').disponibilidad,
        Disponibilidad.disponible);
    expect(interpretarBusqueda('ropa lavándose').disponibilidad,
        Disponibilidad.lavandose);
  });

  test('Las etiquetas de interpretación describen el filtro', () {
    final f = interpretarBusqueda('camisetas azul marino para frío');
    final texto = f.etiquetas.join(' · ');
    expect(texto, contains('Camisetas'));
    expect(texto, contains('frío'));
  });
}
