import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Device cache and auxiliary storage for HouseFinder. Supabase is the source
/// of truth for property records. Property images are paths/URLs only; binary
/// image data is never stored in SQLite.
class AppDatabase {
  AppDatabase._();

  static Database? _instance;
  static const schemaVersion = 2;

  static Future<Database> get instance async {
    if (_instance != null) return _instance!;
    final dir = await getApplicationDocumentsDirectory();
    final db = await openDatabase(
      p.join(dir.path, 'housefinder.db'),
      version: schemaVersion,
      onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
      onUpgrade: _upgrade,
    );
    _instance = db;
    return db;
  }

  @visibleForTesting
  static Future<Database> openAt(String path) async => openDatabase(
    path,
    version: schemaVersion,
    onConfigure: (db) async => db.execute('PRAGMA foreign_keys = ON'),
    onCreate: _createSchema,
    onUpgrade: _upgrade,
  );

  static Future<void> close() async {
    await _instance?.close();
    _instance = null;
  }

  static Future<void> _upgrade(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE properties ADD COLUMN cloud_id TEXT');
      await db.execute(
        'CREATE UNIQUE INDEX IF NOT EXISTS properties_cloud_id_idx '
        'ON properties(cloud_id) WHERE cloud_id IS NOT NULL',
      );
    }
  }

  static Future<void> _createSchema(Database db, int version) async {
    await db.transaction((txn) async {
      final statements = <String>[
        '''CREATE TABLE users (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          email TEXT NOT NULL COLLATE NOCASE UNIQUE,
          phone TEXT,
          avatar_path TEXT,
          role TEXT NOT NULL CHECK(role IN ('buyer','advertiser','admin')),
          password_salt TEXT NOT NULL,
          password_hash TEXT NOT NULL,
          is_active INTEGER NOT NULL DEFAULT 1 CHECK(is_active IN (0,1)),
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )''',
        '''CREATE TABLE properties (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          cloud_id TEXT UNIQUE,
          owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          title TEXT NOT NULL,
          description TEXT NOT NULL,
          property_type TEXT NOT NULL CHECK(property_type IN ('Departamento','Casa','Terreno','Local comercial')),
          operation TEXT NOT NULL CHECK(operation IN ('Venta','Alquiler')),
          price REAL NOT NULL CHECK(price >= 0),
          currency TEXT NOT NULL DEFAULT 'PEN',
          department TEXT NOT NULL,
          province TEXT NOT NULL,
          district TEXT NOT NULL,
          address TEXT NOT NULL,
          latitude REAL NOT NULL CHECK(latitude BETWEEN -90 AND 90),
          longitude REAL NOT NULL CHECK(longitude BETWEEN -180 AND 180),
          bedrooms INTEGER NOT NULL DEFAULT 0 CHECK(bedrooms >= 0),
          bathrooms INTEGER NOT NULL DEFAULT 0 CHECK(bathrooms >= 0),
          parking INTEGER NOT NULL DEFAULT 0 CHECK(parking >= 0),
          built_area REAL NOT NULL DEFAULT 0 CHECK(built_area >= 0),
          total_area REAL NOT NULL DEFAULT 0 CHECK(total_area >= 0),
          age_years INTEGER NOT NULL DEFAULT 0 CHECK(age_years >= 0),
          publication_status TEXT NOT NULL DEFAULT 'pending' CHECK(publication_status IN ('draft','pending','published','rejected','hidden')),
          commercial_status TEXT NOT NULL DEFAULT 'available' CHECK(commercial_status IN ('available','reserved','sold','rented')),
          rejection_reason TEXT,
          is_demo INTEGER NOT NULL DEFAULT 0 CHECK(is_demo IN (0,1)),
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )''',
        '''CREATE TABLE property_images (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          image_path TEXT NOT NULL,
          sort_order INTEGER NOT NULL DEFAULT 0,
          is_primary INTEGER NOT NULL DEFAULT 0 CHECK(is_primary IN (0,1))
        )''',
        '''CREATE TABLE property_features (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          feature TEXT NOT NULL,
          UNIQUE(property_id, feature)
        )''',
        '''CREATE TABLE favorites (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          created_at TEXT NOT NULL,
          UNIQUE(user_id, property_id)
        )''',
        '''CREATE TABLE comparisons (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          name TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )''',
        '''CREATE TABLE comparison_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          comparison_id INTEGER NOT NULL REFERENCES comparisons(id) ON DELETE CASCADE,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          UNIQUE(comparison_id, property_id)
        )''',
        '''CREATE TABLE collections (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          name TEXT NOT NULL,
          note TEXT,
          created_at TEXT NOT NULL,
          UNIQUE(user_id, name)
        )''',
        '''CREATE TABLE collection_items (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          collection_id INTEGER NOT NULL REFERENCES collections(id) ON DELETE CASCADE,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          note TEXT,
          created_at TEXT NOT NULL,
          UNIQUE(collection_id, property_id)
        )''',
        '''CREATE TABLE requests (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          buyer_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          advertiser_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          requested_at TEXT NOT NULL,
          message TEXT NOT NULL DEFAULT '',
          status TEXT NOT NULL DEFAULT 'pending' CHECK(status IN ('pending','accepted','rejected','cancelled','completed')),
          response_note TEXT,
          created_at TEXT NOT NULL,
          updated_at TEXT NOT NULL
        )''',
        '''CREATE TABLE notifications (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          title TEXT NOT NULL,
          body TEXT NOT NULL,
          kind TEXT NOT NULL DEFAULT 'general',
          is_read INTEGER NOT NULL DEFAULT 0 CHECK(is_read IN (0,1)),
          created_at TEXT NOT NULL
        )''',
        '''CREATE TABLE search_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
          query TEXT NOT NULL,
          filters_json TEXT NOT NULL DEFAULT '{}',
          created_at TEXT NOT NULL
        )''',
        '''CREATE TABLE property_reports (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          reporter_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          reason TEXT NOT NULL CHECK(reason IN ('Información incorrecta','Precio engañoso','Fotografías falsas','Propiedad inexistente','Publicación duplicada','Otro motivo')),
          detail TEXT NOT NULL DEFAULT '',
          status TEXT NOT NULL DEFAULT 'open' CHECK(status IN ('open','resolved','dismissed')),
          admin_note TEXT,
          created_at TEXT NOT NULL,
          resolved_at TEXT
        )''',
        '''CREATE TABLE property_views (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          viewer_id INTEGER REFERENCES users(id) ON DELETE SET NULL,
          viewed_at TEXT NOT NULL
        )''',
        '''CREATE TABLE price_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          old_price REAL NOT NULL,
          new_price REAL NOT NULL,
          changed_at TEXT NOT NULL
        )''',
        '''CREATE TABLE moderation_history (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          property_id INTEGER NOT NULL REFERENCES properties(id) ON DELETE CASCADE,
          admin_id INTEGER NOT NULL REFERENCES users(id) ON DELETE RESTRICT,
          action TEXT NOT NULL,
          note TEXT NOT NULL DEFAULT '',
          created_at TEXT NOT NULL
        )''',
        '''CREATE TABLE geocode_cache (
          query TEXT PRIMARY KEY COLLATE NOCASE,
          display_name TEXT NOT NULL,
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          cached_at TEXT NOT NULL
        )''',
        '''CREATE TABLE app_settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )''',
      ];
      for (final sql in statements) {
        await txn.execute(sql);
      }
      for (final sql in <String>[
        'CREATE INDEX idx_properties_public ON properties(publication_status, commercial_status, created_at DESC)',
        'CREATE INDEX idx_properties_owner ON properties(owner_id, created_at DESC)',
        'CREATE INDEX idx_properties_location ON properties(department, province, district)',
        'CREATE INDEX idx_images_property ON property_images(property_id, sort_order)',
        'CREATE INDEX idx_requests_advertiser ON requests(advertiser_id, status, requested_at)',
        'CREATE INDEX idx_requests_buyer ON requests(buyer_id, created_at DESC)',
        'CREATE INDEX idx_views_property ON property_views(property_id, viewed_at)',
        'CREATE INDEX idx_reports_status ON property_reports(status, created_at)',
      ]) {
        await txn.execute(sql);
      }
      await _seed(txn);
    });
  }

  static Future<void> _seed(Transaction txn) async {
    final now = DateTime.now().toIso8601String();
    final demoSalt = 'housefinder-demo-v1';
    final accounts = <Map<String, Object?>>[
      _userSeed(
        'María Compradora',
        'comprador@housefinder.demo',
        'buyer',
        'Compra2026!',
        demoSalt,
        now,
      ),
      _userSeed(
        'Carlos Anunciante',
        'anunciante@housefinder.demo',
        'advertiser',
        'Publica2026!',
        demoSalt,
        now,
      ),
      _userSeed(
        'Admin HouseFinder',
        'admin@housefinder.demo',
        'admin',
        'Admin2026!',
        demoSalt,
        now,
      ),
    ];
    for (final user in accounts) {
      await txn.insert('users', user);
    }
    final advertiserId = 2;
    final homes = <List<Object>>[
      [
        'Departamento luminoso cerca al malecón',
        'Departamento',
        'Venta',
        685000.0,
        'Miraflores',
        'Av. José Pardo 1200',
        -12.117,
        -77.045,
        3,
        2,
        1,
        112.0,
        128.0,
        6,
        'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=1200',
      ],
      [
        'Casa familiar con jardín privado',
        'Casa',
        'Venta',
        1290000.0,
        'Santiago de Surco',
        'Jr. Monte Real 340',
        -12.135,
        -76.988,
        4,
        3,
        2,
        245.0,
        310.0,
        12,
        'https://images.unsplash.com/photo-1600585154340-be6161a56a0c?w=1200',
      ],
      [
        'Flat moderno con balcón',
        'Departamento',
        'Alquiler',
        3900.0,
        'San Isidro',
        'Av. Camino Real 850',
        -12.097,
        -77.036,
        2,
        2,
        1,
        89.0,
        95.0,
        3,
        'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?w=1200',
      ],
      [
        'Terreno residencial en zona tranquila',
        'Terreno',
        'Venta',
        540000.0,
        'La Molina',
        'Calle Los Cedros 520',
        -12.083,
        -76.923,
        0,
        0,
        0,
        0.0,
        300.0,
        0,
        'https://images.unsplash.com/photo-1500382017468-9049fed747ef?w=1200',
      ],
      [
        'Departamento con terraza en Barranco',
        'Departamento',
        'Venta',
        598000.0,
        'Barranco',
        'Av. San Martín 410',
        -12.145,
        -77.021,
        2,
        2,
        1,
        94.0,
        104.0,
        8,
        'https://images.unsplash.com/photo-1600607687920-4e2a09cf159d?w=1200',
      ],
      [
        'Local comercial a pie de calle',
        'Local comercial',
        'Alquiler',
        5200.0,
        'Magdalena',
        'Av. Brasil 3250',
        -12.091,
        -77.067,
        0,
        1,
        0,
        105.0,
        105.0,
        10,
        'https://images.unsplash.com/photo-1497366754035-f200968a6e72?w=1200',
      ],
      [
        'Hogar amplio junto a parques',
        'Departamento',
        'Venta',
        745000.0,
        'San Borja',
        'Av. San Luis 2200',
        -12.105,
        -76.999,
        3,
        2,
        2,
        130.0,
        142.0,
        4,
        'https://images.unsplash.com/photo-1600566753086-00f18fb6b3ea?w=1200',
      ],
      [
        'Mini departamento amoblado',
        'Departamento',
        'Alquiler',
        2400.0,
        'Jesús María',
        'Jr. Huiracocha 1450',
        -12.078,
        -77.047,
        1,
        1,
        0,
        52.0,
        58.0,
        2,
        'https://images.unsplash.com/photo-1600210492486-724fe5c67fb0?w=1200',
      ],
      [
        'Casa de una planta con patio',
        'Casa',
        'Venta',
        820000.0,
        'San Miguel',
        'Calle Los Álamos 180',
        -12.078,
        -77.092,
        3,
        2,
        1,
        175.0,
        220.0,
        18,
        'https://images.unsplash.com/photo-1600047509807-ba8f99d2cdde?w=1200',
      ],
      [
        'Departamento práctico con vista abierta',
        'Departamento',
        'Venta',
        425000.0,
        'Santa Anita',
        'Av. Los Eucaliptos 700',
        -12.044,
        -76.969,
        2,
        2,
        1,
        76.0,
        82.0,
        5,
        'https://images.unsplash.com/photo-1600607687939-ce8a6c25118c?w=1200',
      ],
    ];
    for (var i = 0; i < homes.length; i++) {
      final h = homes[i];
      final id = await txn.insert('properties', {
        'owner_id': advertiserId,
        'title': h[0],
        'description':
            'Anuncio de demostración de HouseFinder. La información, ubicación y fotografía son referenciales y no corresponden a una oferta inmobiliaria verificada. Consulta los detalles con el anunciante antes de tomar una decisión.',
        'property_type': h[1],
        'operation': h[2],
        'price': h[3],
        'currency': 'PEN',
        'department': 'Lima',
        'province': 'Lima',
        'district': h[4],
        'address': h[5],
        'latitude': h[6],
        'longitude': h[7],
        'bedrooms': h[8],
        'bathrooms': h[9],
        'parking': h[10],
        'built_area': h[11],
        'total_area': h[12],
        'age_years': h[13],
        'publication_status': 'published',
        'commercial_status': 'available',
        'is_demo': 1,
        'created_at': now,
        'updated_at': now,
      });
      await txn.insert('property_images', {
        'property_id': id,
        'image_path': h[14],
        'sort_order': 0,
        'is_primary': 1,
      });
      await txn.insert('property_features', {
        'property_id': id,
        'feature': 'Contenido de demostración',
      });
    }
    await txn.insert('app_settings', {
      'key': 'nominatim_base_url',
      'value': 'https://nominatim.openstreetmap.org',
    });
    await txn.insert('app_settings', {
      'key': 'osm_tile_url',
      'value': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
    });
    await txn.insert('collections', {
      'user_id': 1,
      'name': 'Mis opciones',
      'note': 'Colección de ejemplo editable',
      'created_at': now,
    });
  }

  static Map<String, Object?> _userSeed(
    String name,
    String email,
    String role,
    String password,
    String salt,
    String now,
  ) => {
    'name': name,
    'email': email,
    'role': role,
    'password_salt': salt,
    'password_hash': sha256.convert('$salt:$password'.codeUnits).toString(),
    'is_active': 1,
    'created_at': now,
    'updated_at': now,
  };
}
