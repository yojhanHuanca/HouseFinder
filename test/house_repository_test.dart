import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/database/app_database.dart';
import 'package:flutter_application_1/data/house_repository.dart';
import 'package:flutter_application_1/domain/property.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;
  late Database db;
  late HouseRepository repository;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('housefinder-db-');
    db = await AppDatabase.openAt(
      '${tempDir.path}${Platform.pathSeparator}test.db',
    );
    repository = HouseRepository(db);
  });

  tearDown(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  test(
    'crea tablas y siembra diez propiedades y tres roles de demostración',
    () async {
      expect(await repository.dashboardCount('properties'), 10);
      expect(await repository.dashboardCount('users'), 3);
      expect(await repository.dashboardCount('favorites'), 0);
      final tables = await db.rawQuery(
        "SELECT name FROM sqlite_master WHERE type = 'table'",
      );
      for (final table in [
        'users',
        'properties',
        'property_images',
        'favorites',
        'comparisons',
        'comparison_items',
        'collections',
        'collection_items',
        'requests',
        'notifications',
        'search_history',
        'property_reports',
        'property_views',
      ]) {
        expect(
          tables.any((row) => row['name'] == table),
          isTrue,
          reason: 'Falta la tabla $table',
        );
      }
    },
  );

  test('inicia sesión con hash y no acepta contraseña incorrecta', () async {
    expect(
      (await repository.login(
        'comprador@housefinder.demo',
        'Compra2026!',
      ))?.role,
      'buyer',
    );
    expect(
      await repository.login('comprador@housefinder.demo', 'incorrecta'),
      isNull,
    );
  });

  test('filtra por operación, distrito y precio desde SQLite', () async {
    final result = await repository.browse(
      operation: 'Venta',
      query: 'Miraflores',
      maxPrice: 700000,
    );
    expect(result, hasLength(1));
    expect(result.single.district, 'Miraflores');
    expect(result.single.operation, 'Venta');
  });

  test(
    'ejecuta CRUD de inmueble y guarda el historial del cambio de precio',
    () async {
      final listing = _property(ownerId: 2, price: 300000);
      await repository.saveProperty(listing, imagePath: '/demo/foto.jpg');
      var ownerItems = await repository.propertiesForOwner(2);
      final created = ownerItems.firstWhere((p) => p.title == listing.title);
      expect(created.publicationStatus, 'pending');
      expect((await repository.imagesForProperty(created.id!)), [
        '/demo/foto.jpg',
      ]);

      final updated = _property(
        ownerId: 2,
        id: created.id,
        price: 325000,
        title: listing.title,
      );
      await repository.saveProperty(
        updated,
        imagePaths: ['/demo/foto-a.jpg', '/demo/foto-b.jpg'],
      );
      ownerItems = await repository.propertiesForOwner(2);
      expect(ownerItems.firstWhere((p) => p.id == created.id).price, 325000);
      expect(await repository.imagesForProperty(created.id!), [
        '/demo/foto-a.jpg',
        '/demo/foto-b.jpg',
      ]);
      expect(
        await repository.dashboardCount(
          'price_history',
          where: 'property_id = ?',
          args: [created.id],
        ),
        1,
      );

      await repository.deleteProperty(created.id!, 2);
      expect(await repository.property(created.id!), isNull);
      expect(
        await repository.dashboardCount(
          'property_images',
          where: 'property_id = ?',
          args: [created.id],
        ),
        0,
      );
    },
  );

  test('evita favoritos duplicados y persiste colecciones', () async {
    await repository.toggleFavorite(1, 1);
    await repository.toggleFavorite(1, 1);
    await repository.toggleFavorite(1, 1);
    expect((await repository.favorites(1)).map((p) => p.id), [1]);
    final collection = await repository.createCollection(
      1,
      'Vistas este mes',
      note: 'Opciones para revisar',
    );
    await repository.addToCollection(
      collection,
      1,
      1,
      note: 'Llamar el sábado',
    );
    await repository.addToCollection(collection, 1, 1);
    expect(
      (await repository.collectionItems(collection, 1)).map((row) => row['id']),
      [1],
    );
  });

  test(
    'compara como máximo cuatro inmuebles y persiste la selección',
    () async {
      final id = await repository.saveComparison(1, 'Opciones Lima', [
        1,
        2,
        3,
        4,
      ]);
      expect((await repository.comparisonProperties(id, 1)), hasLength(4));
      await expectLater(
        repository.saveComparison(1, 'Demasiados', [1, 2, 3, 4, 5]),
        throwsArgumentError,
      );
    },
  );

  test(
    'crea solicitud futura, impide fecha pasada y aplica permisos por rol',
    () async {
      final property = (await repository.browse()).first;
      await repository.requestVisit(
        property: property,
        buyerId: 1,
        date: DateTime.now().add(const Duration(days: 2)),
        message: 'Por la tarde',
      );
      expect(await repository.dashboardCount('requests'), 1);
      expect(
        await repository.dashboardCount(
          'notifications',
          where: 'user_id = ?',
          args: [2],
        ),
        1,
      );
      await expectLater(
        repository.requestVisit(
          property: property,
          buyerId: 1,
          date: DateTime.now().subtract(const Duration(days: 1)),
          message: '',
        ),
        throwsArgumentError,
      );
      await expectLater(
        repository.moderate(property, 1, 'approved'),
        throwsStateError,
      );
      await expectLater(
        repository.saveComparison(2, 'No permitido', [1]),
        throwsStateError,
      );
    },
  );

  test(
    'modera solo con administrador y conserva el motivo de rechazo',
    () async {
      final property = (await repository.browse()).first;
      await repository.moderate(
        property,
        3,
        'rejected',
        note: 'Revisar el precio',
      );
      final rejected = await repository.property(property.id!);
      expect(rejected?.publicationStatus, 'rejected');
      expect(rejected?.rejectionReason, 'Revisar el precio');
      expect(await repository.dashboardCount('moderation_history'), 1);
    },
  );

  test(
    'registra usuarios nuevos sin exponer contraseñas ni permitir admins',
    () async {
      final created = await repository.register(
        name: 'Ana Tester',
        email: 'ana@example.com',
        password: 'Secreto123',
        role: 'advertiser',
      );
      expect(created.role, 'advertiser');
      expect(
        (await repository.login('ana@example.com', 'Secreto123'))?.id,
        created.id,
      );
      await expectLater(
        repository.register(
          name: 'Admin',
          email: 'a@b.pe',
          password: 'clave12345',
          role: 'admin',
        ),
        throwsArgumentError,
      );
      await expectLater(
        repository.register(
          name: 'Duplicada',
          email: 'ANA@example.com',
          password: 'clave12345',
          role: 'buyer',
        ),
        throwsStateError,
      );
    },
  );
}

Property _property({
  required int ownerId,
  required double price,
  int? id,
  String title = 'Casa creada por test',
}) => Property(
  id: id,
  ownerId: ownerId,
  title: title,
  description: 'Anuncio de prueba con datos locales.',
  type: 'Casa',
  operation: 'Venta',
  price: price,
  district: 'San Borja',
  address: 'Calle de prueba 100',
  latitude: -12.1,
  longitude: -77.0,
  bedrooms: 3,
  bathrooms: 2,
  parking: 1,
  builtArea: 100,
  totalArea: 120,
  ageYears: 5,
  publicationStatus: id == null ? 'pending' : 'pending',
  commercialStatus: 'available',
  isDemo: false,
);
