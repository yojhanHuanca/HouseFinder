import 'package:crypto/crypto.dart';
import 'dart:math';
import 'package:sqflite/sqflite.dart';

import '../core/services/cloud_property_service.dart';
import '../domain/app_user.dart';
import '../domain/property.dart';

class HouseRepository {
  HouseRepository(this.db) : _cloud = CloudPropertyService();
  final Database db;
  final CloudPropertyService _cloud;

  Future<void> _syncStatusIfReady(
    Property property, {
    required String publicationStatus,
    required String commercialStatus,
    String? rejectionReason,
  }) async {
    final cloudId = property.cloudId;
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No hay conexión con la base de datos en Supabase.',
      );
    }
    if (!CloudPropertyService.isReady) return;
    if (cloudId == null) {
      throw StateError('La publicación aún no existe en Supabase.');
    }
    await _cloud.updateStatus(
      cloudId,
      publicationStatus: publicationStatus,
      commercialStatus: commercialStatus,
      rejectionReason: rejectionReason,
    );
  }

  Future<int?> _localAdvertiserId({int? preferred}) async {
    if (preferred != null) {
      final preferredUser = await user(preferred);
      if (preferredUser?.role == 'advertiser') return preferred;
    }
    final rows = await db.query(
      'users',
      columns: ['id'],
      where: "role = 'advertiser' AND is_active = 1",
      orderBy: 'id',
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['id'] as int;
  }

  /// Caches Supabase rows so local favorites and visit requests keep stable IDs.
  Future<void> _cacheCloudRows(
    List<Map<String, Object?>> rows, {
    int? preferredOwnerId,
  }) async {
    for (final row in rows) {
      final cloudId = row['id'] as String?;
      if (cloudId == null) continue;
      final candidateOwnerId = row['local_owner_id'] is int
          ? row['local_owner_id'] as int
          : preferredOwnerId;
      final localOwnerId = await _localAdvertiserId(
        preferred: candidateOwnerId,
      );
      if (localOwnerId == null) continue;

      final existing = await db.query(
        'properties',
        columns: ['id'],
        where: 'cloud_id = ?',
        whereArgs: [cloudId],
        limit: 1,
      );
      final now = DateTime.now().toIso8601String();
      final values = <String, Object?>{
        'cloud_id': cloudId,
        'owner_id': localOwnerId,
        'title': row['title'] ?? '',
        'description': row['description'] ?? '',
        'property_type': row['property_type'] ?? 'Departamento',
        'operation': row['operation'] ?? 'Venta',
        'price': row['price'] ?? 0,
        'currency': row['currency'] ?? 'PEN',
        'department': row['department'] ?? 'Lima',
        'province': row['province'] ?? 'Lima',
        'district': row['district'] ?? '',
        'address': row['address'] ?? '',
        'latitude': row['latitude'] ?? 0,
        'longitude': row['longitude'] ?? 0,
        'bedrooms': row['bedrooms'] ?? 0,
        'bathrooms': row['bathrooms'] ?? 0,
        'parking': row['parking'] ?? 0,
        'built_area': row['built_area'] ?? 0,
        'total_area': row['total_area'] ?? 0,
        'age_years': row['age_years'] ?? 0,
        'publication_status': row['publication_status'] ?? 'pending',
        'commercial_status': row['commercial_status'] ?? 'available',
        'rejection_reason': row['rejection_reason'],
        'is_demo': row['is_demo'] == true || row['is_demo'] == 1 ? 1 : 0,
        'created_at': row['created_at'] ?? now,
        'updated_at': row['updated_at'] ?? now,
      };

      final localId = existing.isEmpty
          ? await db.insert('properties', values)
          : existing.first['id'] as int;
      if (existing.isNotEmpty) {
        await db.update(
          'properties',
          values,
          where: 'id = ?',
          whereArgs: [localId],
        );
      }

      final imageUrl = row['image_url'] as String?;
      if (imageUrl != null && imageUrl.startsWith('https://')) {
        await db.delete(
          'property_images',
          where: 'property_id = ?',
          whereArgs: [localId],
        );
        await db.insert('property_images', {
          'property_id': localId,
          'image_path': imageUrl,
          'is_primary': 1,
          'sort_order': 0,
        });
      }
    }
  }

  Future<AppUser?> login(String email, String password) async {
    final rows = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email.trim()],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    if (row['is_active'] != 1) return null;
    final digest = sha256
        .convert('${row['password_salt']}:$password'.codeUnits)
        .toString();
    if (digest != row['password_hash']) return null;
    return AppUser.fromMap(row);
  }

  Future<AppUser> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    if (!['buyer', 'advertiser'].contains(role)) {
      throw ArgumentError('No es posible registrarse como administrador.');
    }
    final normalizedEmail = email.trim().toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(normalizedEmail)) {
      throw ArgumentError('Ingresa un correo válido.');
    }
    if (password.length < 8) {
      throw ArgumentError('La contraseña debe tener al menos 8 caracteres.');
    }
    final salt = List.generate(
      24,
      (_) => Random.secure().nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
    final now = DateTime.now().toIso8601String();
    try {
      final id = await db.insert('users', {
        'name': name.trim(),
        'email': normalizedEmail,
        'role': role,
        'password_salt': salt,
        'password_hash': sha256.convert('$salt:$password'.codeUnits).toString(),
        'is_active': 1,
        'created_at': now,
        'updated_at': now,
      });
      return (await user(id))!;
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw StateError('Ya existe una cuenta con este correo.');
      }
      rethrow;
    }
  }

  Future<void> updateProfile({
    required int userId,
    required String name,
    String? phone,
  }) async {
    if (name.trim().isEmpty) throw ArgumentError('El nombre es obligatorio.');
    await db.update(
      'users',
      {
        'name': name.trim(),
        'phone': phone?.trim(),
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  Future<List<Map<String, Object?>>> notificationsFor(int userId) => db.query(
    'notifications',
    where: 'user_id = ?',
    whereArgs: [userId],
    orderBy: 'created_at DESC',
    limit: 100,
  );

  Future<void> markNotificationsRead(int userId) => db.update(
    'notifications',
    {'is_read': 1},
    where: 'user_id = ?',
    whereArgs: [userId],
  );

  Future<String?> setting(String key) async {
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  Future<void> updateServiceSetting(
    int adminId,
    String key,
    String value,
  ) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin' ||
        !['nominatim_base_url', 'osm_tile_url'].contains(key)) {
      throw StateError('Ajuste no permitido.');
    }
    final uri = Uri.tryParse(value.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ArgumentError('Usa una URL HTTPS válida.');
    }
    await db.insert('app_settings', {
      'key': key,
      'value': value.trim(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<List<Property>> browse({
    String query = '',
    String operation = 'Todo',
    String type = 'Todos',
    double? minPrice,
    double? maxPrice,
    int? bedrooms,
    int? bathrooms,
    int? parking,
    double? minArea,
    double? maxArea,
    String? district,
    String order = 'newest',
  }) async {
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No se pudo conectar con la base de datos en la nube.',
      );
    }
    final clauses = <String>[
      'p.publication_status = ?',
      'p.commercial_status = ?',
    ];
    final args = <Object?>['published', 'available'];
    if (CloudPropertyService.isReady) {
      final cloudRows = await _cloud.listPublic();
      await _cacheCloudRows(cloudRows);
      clauses.add('p.cloud_id IS NOT NULL');
    }
    if (query.trim().isNotEmpty) {
      clauses.add('(p.title LIKE ? OR p.district LIKE ? OR p.address LIKE ?)');
      final pattern = '%${query.trim()}%';
      args.addAll([pattern, pattern, pattern]);
    }
    if (operation != 'Todo') {
      clauses.add('p.operation = ?');
      args.add(operation);
    }
    if (type != 'Todos') {
      clauses.add('p.property_type = ?');
      args.add(type);
    }
    if (minPrice != null) {
      clauses.add('p.price >= ?');
      args.add(minPrice);
    }
    if (maxPrice != null) {
      clauses.add('p.price <= ?');
      args.add(maxPrice);
    }
    if (bedrooms != null) {
      clauses.add('p.bedrooms >= ?');
      args.add(bedrooms);
    }
    if (bathrooms != null) {
      clauses.add('p.bathrooms >= ?');
      args.add(bathrooms);
    }
    if (parking != null) {
      clauses.add('p.parking >= ?');
      args.add(parking);
    }
    if (minArea != null) {
      clauses.add('p.total_area >= ?');
      args.add(minArea);
    }
    if (maxArea != null) {
      clauses.add('p.total_area <= ?');
      args.add(maxArea);
    }
    if (district != null && district != 'Todos') {
      clauses.add('p.district = ?');
      args.add(district);
    }
    final orderBy = switch (order) {
      'price_low' => 'p.price ASC',
      'price_high' => 'p.price DESC',
      'area' => 'p.total_area DESC',
      _ => 'p.created_at DESC',
    };
    final rows = await db.rawQuery('''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p WHERE ${clauses.join(' AND ')} ORDER BY $orderBy
    ''', args);
    return rows.map(Property.fromMap).toList();
  }

  Future<List<Property>> propertiesForOwner(int userId) async {
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No se pudo conectar con la base de datos en la nube.',
      );
    }
    if (CloudPropertyService.isReady) {
      var localRows = await _ownerPropertyRows(userId);
      for (final row in localRows) {
        final property = Property.fromMap(row);
        if (property.cloudId != null) continue;
        final cloudId = await _cloud.createProperty(
          property,
          localOwnerId: userId,
        );
        await db.update(
          'properties',
          {'cloud_id': cloudId},
          where: 'id = ? AND owner_id = ?',
          whereArgs: [property.id, userId],
        );
      }
      final cloudRows = await _cloud.listMine(userId);
      await _cacheCloudRows(cloudRows, preferredOwnerId: userId);
      localRows = await _ownerPropertyRows(userId);
      return localRows.map(Property.fromMap).toList();
    }

    final rows = await _ownerPropertyRows(userId);
    return rows.map(Property.fromMap).toList();
  }

  /// Seeds the existing, clearly labeled sample catalogue into Supabase once
  /// for a fresh academic project so cloud reads have real rows to display.
  Future<void> seedDemoCatalogInCloud() async {
    if (!CloudPropertyService.isReady) return;
    final existing = await _cloud.listMine(2);
    await _cacheCloudRows(existing, preferredOwnerId: 2);
    final cloudLocalIds = existing
        .map((row) => row['local_id'])
        .whereType<int>()
        .toSet();
    final rows = await db.rawQuery('''
      SELECT p.*,
        (SELECT image_path FROM property_images i
         WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p
      WHERE p.owner_id = 2 AND p.is_demo = 1
      ORDER BY p.created_at
    ''');
    for (final row in rows) {
      final property = Property.fromMap(row);
      if (cloudLocalIds.contains(property.id)) continue;
      final cloudId = await _cloud.createProperty(property, localOwnerId: 2);
      await db.update(
        'properties',
        {'cloud_id': cloudId},
        where: 'id = ?',
        whereArgs: [property.id],
      );
    }
  }

  Future<List<Map<String, Object?>>> _ownerPropertyRows(int userId) =>
      db.rawQuery(
        '''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p WHERE owner_id = ? ORDER BY created_at DESC
    ''',
        [userId],
      );

  Future<List<Property>> pendingProperties() async {
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No se pudo conectar con la base de datos en la nube.',
      );
    }
    if (CloudPropertyService.isReady) {
      final rows = await _cloud.listOwned();
      await _cacheCloudRows(rows);
      final pending = rows
          .where(
            (row) => [
              'pending',
              'rejected',
              'hidden',
            ].contains(row['publication_status']),
          )
          .toList();
      if (pending.isEmpty) return const [];
      final localRows = await db.rawQuery('''
        SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
        FROM properties p WHERE p.cloud_id IN (${List.filled(pending.length, '?').join(',')}) ORDER BY p.created_at DESC
        ''', pending.map((row) => row['id']).toList());
      return localRows.map(Property.fromMap).toList();
    }
    final rows = await db.rawQuery('''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p WHERE publication_status IN ('pending','rejected','hidden') ORDER BY created_at DESC
    ''');
    return rows.map(Property.fromMap).toList();
  }

  Future<Property?> property(int id) async {
    final rows = await db.rawQuery(
      '''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p WHERE p.id = ? LIMIT 1
    ''',
      [id],
    );
    return rows.isEmpty ? null : Property.fromMap(rows.first);
  }

  Future<void> saveProperty(
    Property property, {
    String? imagePath,
    List<String>? imagePaths,
  }) async {
    final owner = await user(property.ownerId);
    if (owner?.role != 'advertiser' || owner?.isActive != true) {
      throw StateError('Solo un anunciante activo puede publicar.');
    }
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No hay conexión con la base de datos en Supabase.',
      );
    }
    if (property.id != null) {
      final existing = await this.property(property.id!);
      if (existing == null || existing.ownerId != property.ownerId) {
        throw StateError('No tienes permiso para editar este inmueble.');
      }
      if (CloudPropertyService.isReady && existing.cloudId != null) {
        await _cloud.updateProperty(
          existing.cloudId!,
          property,
          localOwnerId: owner!.id,
        );
      }
    }
    var savedLocalId = property.id;
    await db.transaction((txn) async {
      final now = DateTime.now().toIso8601String();
      final paths =
          imagePaths ?? (imagePath == null ? const <String>[] : [imagePath]);
      if (property.id == null) {
        final map = property.toMap()..remove('id');
        map['created_at'] = now;
        map['updated_at'] = now;
        final id = await txn.insert('properties', map);
        savedLocalId = id;
        for (var i = 0; i < paths.length; i++) {
          await txn.insert('property_images', {
            'property_id': id,
            'image_path': paths[i],
            'is_primary': i == 0 ? 1 : 0,
            'sort_order': i,
          });
        }
      } else {
        final old = await txn.query(
          'properties',
          columns: ['price'],
          where: 'id = ?',
          whereArgs: [property.id],
        );
        final map = property.toMap()..remove('created_at');
        map['updated_at'] = now;
        await txn.update(
          'properties',
          map,
          where: 'id = ?',
          whereArgs: [property.id],
        );
        if (old.isNotEmpty && old.first['price'] != property.price) {
          await txn.insert('price_history', {
            'property_id': property.id,
            'old_price': old.first['price'],
            'new_price': property.price,
            'changed_at': now,
          });
        }
        if (imagePaths != null || imagePath != null) {
          await txn.delete(
            'property_images',
            where: 'property_id = ?',
            whereArgs: [property.id],
          );
          for (var i = 0; i < paths.length; i++) {
            await txn.insert('property_images', {
              'property_id': property.id,
              'image_path': paths[i],
              'is_primary': i == 0 ? 1 : 0,
              'sort_order': i,
            });
          }
        }
      }
    });
    final localId = savedLocalId;
    if (localId != null && CloudPropertyService.isReady) {
      try {
        final saved = await this.property(localId);
        if (saved == null || owner == null) {
          throw StateError('No se encontró la publicación local.');
        }
        final cloudId =
            saved.cloudId ??
            await _cloud.createProperty(saved, localOwnerId: owner.id);
        if (saved.cloudId == null) {
          await db.update(
            'properties',
            {'cloud_id': cloudId},
            where: 'id = ?',
            whereArgs: [localId],
          );
        }
      } catch (error) {
        if (property.id == null) {
          await db.delete('properties', where: 'id = ?', whereArgs: [localId]);
        }
        throw StateError('Supabase no confirmó el guardado: $error');
      }
    }
  }

  Future<void> deleteProperty(int propertyId, int actorId) async {
    final actor = await user(actorId);
    final property = await this.property(propertyId);
    if (actor == null ||
        property == null ||
        (actor.role != 'admin' && property.ownerId != actor.id)) {
      throw StateError('No tienes permiso para eliminar esta publicación.');
    }
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No hay conexión con la base de datos en Supabase.',
      );
    }
    if (CloudPropertyService.isReady) {
      final cloudId = property.cloudId;
      if (cloudId == null) {
        throw StateError('La publicación aún no está guardada en Supabase.');
      }
      await _cloud.deleteProperty(property.cloudId!);
    }
    await db.delete('properties', where: 'id = ?', whereArgs: [propertyId]);
  }

  Future<AppUser?> user(int id) async {
    final rows = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  Future<List<String>> imagesForProperty(int propertyId) async {
    final rows = await db.query(
      'property_images',
      columns: ['image_path'],
      where: 'property_id = ?',
      whereArgs: [propertyId],
      orderBy: 'sort_order',
    );
    return rows.map((row) => row['image_path'] as String).toList();
  }

  Future<bool> isFavorite(int userId, int propertyId) async => (await db.query(
    'favorites',
    where: 'user_id = ? AND property_id = ?',
    whereArgs: [userId, propertyId],
  )).isNotEmpty;

  Future<void> toggleFavorite(int userId, int propertyId) async {
    final actor = await user(userId);
    if (actor?.role != 'buyer' || actor?.isActive != true) {
      throw StateError('Solo un comprador activo puede guardar favoritos.');
    }
    final listing = await property(propertyId);
    if (listing == null || listing.publicationStatus != 'published') {
      throw StateError('Esta publicación no está disponible.');
    }
    if (await isFavorite(userId, propertyId)) {
      await db.delete(
        'favorites',
        where: 'user_id = ? AND property_id = ?',
        whereArgs: [userId, propertyId],
      );
    } else {
      await db.insert('favorites', {
        'user_id': userId,
        'property_id': propertyId,
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<List<Property>> favorites(int userId) async {
    final rows = await db.rawQuery(
      '''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p JOIN favorites f ON f.property_id = p.id WHERE f.user_id = ? ORDER BY f.created_at DESC
    ''',
      [userId],
    );
    return rows.map(Property.fromMap).toList();
  }

  Future<void> recordView(int propertyId, int? viewerId) =>
      db.insert('property_views', {
        'property_id': propertyId,
        'viewer_id': viewerId,
        'viewed_at': DateTime.now().toIso8601String(),
      });

  Future<void> recordSearch(
    int userId,
    String query, {
    String filtersJson = '{}',
  }) async {
    final actor = await user(userId);
    if (actor?.role != 'buyer' || query.trim().isEmpty) return;
    await db.insert('search_history', {
      'user_id': userId,
      'query': query.trim(),
      'filters_json': filtersJson,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> updateCommercialStatus(
    int ownerId,
    int propertyId,
    String status,
  ) async {
    if (!['available', 'reserved', 'sold', 'rented'].contains(status)) {
      throw ArgumentError('Estado comercial no válido.');
    }
    final listing = await property(propertyId);
    final actor = await user(ownerId);
    if (listing == null ||
        listing.ownerId != ownerId ||
        actor?.role != 'advertiser' ||
        actor?.isActive != true) {
      throw StateError('No tienes permiso para actualizar esta publicación.');
    }
    await _syncStatusIfReady(
      listing,
      publicationStatus: listing.publicationStatus,
      commercialStatus: status,
      rejectionReason: listing.rejectionReason,
    );
    await db.update(
      'properties',
      {
        'commercial_status': status,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [propertyId],
    );
  }

  Future<void> submitForReview(int propertyId, int ownerId) async {
    final property = await this.property(propertyId);
    if (property == null || property.ownerId != ownerId) {
      throw StateError('Publicación no disponible.');
    }
    final imageCount =
        Sqflite.firstIntValue(
          await db.rawQuery(
            'SELECT COUNT(*) FROM property_images WHERE property_id = ?',
            [propertyId],
          ),
        ) ??
        0;
    if (imageCount == 0) {
      throw StateError('Agrega una fotografía antes de enviar a revisión.');
    }
    await _syncStatusIfReady(
      property,
      publicationStatus: 'pending',
      commercialStatus: property.commercialStatus,
    );
    await db.update(
      'properties',
      {
        'publication_status': 'pending',
        'rejection_reason': null,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [propertyId],
    );
  }

  Future<void> moderate(
    Property property,
    int adminId,
    String action, {
    String note = '',
  }) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin') {
      throw StateError('Se requiere una cuenta administradora.');
    }
    final status = action == 'approved'
        ? 'published'
        : action == 'hidden'
        ? 'hidden'
        : 'rejected';
    await _syncStatusIfReady(
      property,
      publicationStatus: status,
      commercialStatus: property.commercialStatus,
      rejectionReason: status == 'rejected' ? note : null,
    );
    await db.transaction((txn) async {
      await txn.update(
        'properties',
        {
          'publication_status': status,
          'rejection_reason': status == 'rejected' ? note : null,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'id = ?',
        whereArgs: [property.id],
      );
      await txn.insert('moderation_history', {
        'property_id': property.id,
        'admin_id': adminId,
        'action': action,
        'note': note,
        'created_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<void> requestVisit({
    required Property property,
    required int buyerId,
    required DateTime date,
    required String message,
  }) async {
    final buyer = await user(buyerId);
    if (buyer?.role != 'buyer' || buyer?.isActive != true) {
      throw StateError('Solo un comprador activo puede solicitar visitas.');
    }
    final current = await this.property(property.id!);
    if (current == null ||
        current.publicationStatus != 'published' ||
        current.commercialStatus != 'available') {
      throw StateError('Esta propiedad no está disponible para visitas.');
    }
    if (date.isBefore(DateTime.now())) {
      throw ArgumentError('Selecciona una fecha futura.');
    }
    if ((await db.query(
      'requests',
      where:
          'property_id = ? AND buyer_id = ? AND requested_at = ? AND status NOT IN (\'cancelled\',\'rejected\')',
      whereArgs: [property.id, buyerId, date.toIso8601String()],
    )).isNotEmpty) {
      throw StateError('Ya existe una solicitud para esa fecha.');
    }
    await db.transaction((txn) async {
      await txn.insert('requests', {
        'property_id': property.id,
        'buyer_id': buyerId,
        'advertiser_id': property.ownerId,
        'requested_at': date.toIso8601String(),
        'message': message.trim(),
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
        'updated_at': DateTime.now().toIso8601String(),
      });
      await txn.insert('notifications', {
        'user_id': property.ownerId,
        'title': 'Nueva solicitud de visita',
        'body': '${buyer!.name} solicita visitar ${property.title}.',
        'kind': 'request',
        'created_at': DateTime.now().toIso8601String(),
      });
    });
  }

  Future<int> dashboardCount(
    String table, {
    String? where,
    List<Object?> args = const [],
  }) async {
    final count = Sqflite.firstIntValue(
      await db.rawQuery(
        'SELECT COUNT(*) FROM $table${where == null ? '' : ' WHERE $where'}',
        args,
      ),
    );
    return count ?? 0;
  }

  Future<List<Map<String, Object?>>> viewsByOwner(int ownerId) => db.rawQuery(
    '''
    SELECT p.id, p.title, COUNT(v.id) AS views FROM properties p
    LEFT JOIN property_views v ON v.property_id = p.id WHERE p.owner_id = ?
    GROUP BY p.id ORDER BY views DESC LIMIT 6
  ''',
    [ownerId],
  );

  Future<List<Map<String, Object?>>> requestsFor(
    int userId, {
    required bool advertiser,
  }) => db.rawQuery(
    '''
    SELECT r.*, p.title, p.district, u.name AS contact_name, u.email AS contact_email
    FROM requests r JOIN properties p ON p.id = r.property_id
    JOIN users u ON u.id = ${advertiser ? 'r.buyer_id' : 'r.advertiser_id'}
    WHERE r.${advertiser ? 'advertiser_id' : 'buyer_id'} = ? ORDER BY r.requested_at DESC
  ''',
    [userId],
  );

  Future<void> updateRequestStatus(
    int requestId,
    int actorId,
    String status,
  ) async {
    final actor = await user(actorId);
    if (actor == null || !['advertiser', 'buyer'].contains(actor.role)) {
      throw StateError('Acceso no permitido.');
    }
    final rows = await db.query(
      'requests',
      where: 'id = ?',
      whereArgs: [requestId],
      limit: 1,
    );
    if (rows.isEmpty) return;
    final request = rows.first;
    if ((actor.role == 'advertiser' && request['advertiser_id'] != actorId) ||
        (actor.role == 'buyer' &&
            (request['buyer_id'] != actorId || status != 'cancelled'))) {
      throw StateError('No tienes permiso para cambiar esta solicitud.');
    }
    final currentStatus = request['status'] as String;
    final allowed = actor.role == 'buyer'
        ? currentStatus == 'pending' && status == 'cancelled'
        : (currentStatus == 'pending' &&
                  ['accepted', 'rejected'].contains(status)) ||
              (currentStatus == 'accepted' && status == 'completed');
    if (!allowed) throw StateError('Cambio de estado no permitido.');
    await db.update(
      'requests',
      {'status': status, 'updated_at': DateTime.now().toIso8601String()},
      where: 'id = ?',
      whereArgs: [requestId],
    );
    if (actor.role == 'advertiser') {
      await db.insert('notifications', {
        'user_id': request['buyer_id'],
        'title': 'Actualización de visita',
        'body':
            'Tu solicitud ahora está ${status == 'accepted'
                ? 'aceptada'
                : status == 'rejected'
                ? 'rechazada'
                : 'completada'}.',
        'kind': 'request',
        'created_at': DateTime.now().toIso8601String(),
      });
    }
  }

  Future<List<Property>> allPropertiesForAdmin(int adminId) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin') {
      throw StateError('Se requiere una cuenta administradora.');
    }
    if (CloudPropertyService.isConfigured && !CloudPropertyService.isReady) {
      throw StateError(
        CloudPropertyService.initializationError ??
            'No se pudo conectar con la base de datos en la nube.',
      );
    }
    if (CloudPropertyService.isReady) {
      final cloudRows = await _cloud.listOwned();
      if (cloudRows.isEmpty) return const [];
      await _cacheCloudRows(cloudRows);
      final cloudIds = cloudRows.map((row) => row['id']).toList();
      final cached = await db.rawQuery('''
        SELECT p.*,
          (SELECT image_path FROM property_images i
           WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
        FROM properties p WHERE p.cloud_id IN (${List.filled(cloudIds.length, '?').join(',')})
        ORDER BY p.created_at DESC
      ''', cloudIds);
      return cached.map(Property.fromMap).toList();
    }
    final rows = await db.rawQuery('''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p ORDER BY p.created_at DESC
    ''');
    return rows.map(Property.fromMap).toList();
  }

  Future<List<Map<String, Object?>>> usersForAdmin(int adminId) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin') {
      throw StateError('Se requiere una cuenta administradora.');
    }
    return db.query(
      'users',
      columns: ['id', 'name', 'email', 'role', 'is_active', 'created_at'],
      orderBy: 'created_at DESC',
    );
  }

  Future<void> createVisitRequestReport({
    required int propertyId,
    required int reporterId,
    required String reason,
    required String detail,
  }) async {
    final actor = await user(reporterId);
    final listing = await property(propertyId);
    if (actor == null ||
        !['buyer', 'advertiser'].contains(actor.role) ||
        listing == null) {
      throw StateError('No puedes reportar esta propiedad.');
    }
    await db.insert('property_reports', {
      'property_id': propertyId,
      'reporter_id': reporterId,
      'reason': reason,
      'detail': detail,
      'status': 'open',
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, Object?>>> reportsForAdmin(int adminId) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin') {
      throw StateError('Se requiere una cuenta administradora.');
    }
    return db.rawQuery('''
      SELECT r.*, p.title, u.name AS reporter_name FROM property_reports r
      JOIN properties p ON p.id = r.property_id JOIN users u ON u.id = r.reporter_id
      ORDER BY CASE r.status WHEN 'open' THEN 0 ELSE 1 END, r.created_at DESC
    ''');
  }

  Future<void> resolveReport(
    int adminId,
    int id,
    String status,
    String note,
  ) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin' || !['resolved', 'dismissed'].contains(status)) {
      throw StateError('Acción administrativa no permitida.');
    }
    await db.update(
      'property_reports',
      {
        'status': status,
        'admin_note': note,
        'resolved_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setUserActive(int adminId, int targetId, bool active) async {
    final admin = await user(adminId);
    if (admin?.role != 'admin' || adminId == targetId) {
      throw StateError('No puedes cambiar esta cuenta.');
    }
    await db.update(
      'users',
      {
        'is_active': active ? 1 : 0,
        'updated_at': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [targetId],
    );
  }

  Future<List<Map<String, Object?>>> collections(int userId) => db.query(
    'collections',
    where: 'user_id = ?',
    whereArgs: [userId],
    orderBy: 'created_at DESC',
  );

  Future<int> createCollection(
    int userId,
    String name, {
    String note = '',
  }) async {
    final actor = await user(userId);
    if (actor?.role != 'buyer' || actor?.isActive != true) {
      throw StateError('Solo un comprador activo puede crear colecciones.');
    }
    if (name.trim().isEmpty) {
      throw ArgumentError('Escribe un nombre para la colección.');
    }
    return db.insert('collections', {
      'user_id': userId,
      'name': name.trim(),
      'note': note.trim(),
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> renameCollection(
    int userId,
    int collectionId,
    String name, {
    String? note,
  }) async {
    final owned = await db.query(
      'collections',
      columns: ['id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [collectionId, userId],
    );
    if (owned.isEmpty || name.trim().isEmpty) {
      throw StateError('Colección no disponible o nombre inválido.');
    }
    await db.update(
      'collections',
      {'name': name.trim(), 'note': note?.trim() ?? ''},
      where: 'id = ?',
      whereArgs: [collectionId],
    );
  }

  Future<void> deleteCollection(int userId, int collectionId) async {
    final owned = await db.query(
      'collections',
      columns: ['id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [collectionId, userId],
    );
    if (owned.isEmpty) throw StateError('Colección no disponible.');
    await db.delete('collections', where: 'id = ?', whereArgs: [collectionId]);
  }

  Future<void> removeFromCollection(
    int userId,
    int collectionId,
    int propertyId,
  ) async {
    final owned = await db.query(
      'collections',
      columns: ['id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [collectionId, userId],
    );
    if (owned.isEmpty) throw StateError('Colección no disponible.');
    await db.delete(
      'collection_items',
      where: 'collection_id = ? AND property_id = ?',
      whereArgs: [collectionId, propertyId],
    );
  }

  Future<void> addToCollection(
    int collectionId,
    int userId,
    int propertyId, {
    String note = '',
  }) async {
    final rows = await db.query(
      'collections',
      where: 'id = ? AND user_id = ?',
      whereArgs: [collectionId, userId],
    );
    if (rows.isEmpty) throw StateError('Colección no disponible.');
    await db.insert('collection_items', {
      'collection_id': collectionId,
      'property_id': propertyId,
      'note': note,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, Object?>>> collectionItems(
    int collectionId,
    int userId,
  ) async {
    final owner = await db.query(
      'collections',
      columns: ['id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [collectionId, userId],
    );
    if (owner.isEmpty) throw StateError('Colección no disponible.');
    return db.rawQuery(
      '''
      SELECT p.*, i.note AS personal_note, (SELECT image_path FROM property_images pi WHERE pi.property_id = p.id ORDER BY pi.sort_order LIMIT 1) AS image_path
      FROM collection_items i JOIN properties p ON p.id = i.property_id WHERE i.collection_id = ? ORDER BY i.created_at DESC
    ''',
      [collectionId],
    );
  }

  Future<int> saveComparison(
    int userId,
    String name,
    List<int> propertyIds,
  ) async {
    final actor = await user(userId);
    if (actor?.role != 'buyer' || actor?.isActive != true) {
      throw StateError('Solo un comprador activo puede guardar comparaciones.');
    }
    if (propertyIds.isEmpty || propertyIds.length > 4) {
      throw ArgumentError('Una comparación requiere de 1 a 4 propiedades.');
    }
    return db.transaction((txn) async {
      final now = DateTime.now().toIso8601String();
      final id = await txn.insert('comparisons', {
        'user_id': userId,
        'name': name,
        'created_at': now,
        'updated_at': now,
      });
      for (final propertyId in propertyIds.toSet()) {
        await txn.insert('comparison_items', {
          'comparison_id': id,
          'property_id': propertyId,
        });
      }
      return id;
    });
  }

  Future<List<Map<String, Object?>>> savedComparisons(int userId) => db.query(
    'comparisons',
    where: 'user_id = ?',
    whereArgs: [userId],
    orderBy: 'updated_at DESC',
  );

  Future<List<Property>> comparisonProperties(
    int comparisonId,
    int userId,
  ) async {
    final owner = await db.query(
      'comparisons',
      columns: ['id'],
      where: 'id = ? AND user_id = ?',
      whereArgs: [comparisonId, userId],
    );
    if (owner.isEmpty) throw StateError('Comparación no disponible.');
    final rows = await db.rawQuery(
      '''
      SELECT p.*, (SELECT image_path FROM property_images i WHERE i.property_id = p.id ORDER BY i.sort_order LIMIT 1) AS image_path
      FROM properties p JOIN comparison_items ci ON ci.property_id = p.id WHERE ci.comparison_id = ?
    ''',
      [comparisonId],
    );
    return rows.map(Property.fromMap).toList();
  }
}
