import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/property.dart';

/// Supabase Data API for the HouseFinder property catalogue.
///
/// Only a public/publishable key is used by the client. PostgreSQL RLS is the
/// authority for every read and write; never place a service-role key here.
class CloudPropertyService {
  CloudPropertyService();

  static const _url = String.fromEnvironment('SUPABASE_URL');
  static const _publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured =>
      _url.startsWith('https://') && _publishableKey.isNotEmpty;

  static bool _initialized = false;
  static String? initializationError;
  static int lastResultCount = 0;
  static String lastOperation = 'Sin actividad en la nube';
  static DateTime? lastSuccessAt;

  static bool get isReady => _initialized;
  static String? get currentCloudUserId =>
      _initialized ? Supabase.instance.client.auth.currentUser?.id : null;

  /// Initializes Supabase and verifies that the Postgres Data API can read the
  /// configured table. A valid URL/key alone is not treated as a connection.
  static Future<void> initialize() async {
    if (!isConfigured) {
      initializationError =
          'Configura SUPABASE_URL y SUPABASE_PUBLISHABLE_KEY para usar la nube.';
      return;
    }
    if (_initialized) return;
    try {
      await Supabase.initialize(url: _url, publishableKey: _publishableKey);
      final client = Supabase.instance.client;
      if (client.auth.currentSession == null) {
        await client.auth.signInAnonymously();
      }
      if (client.auth.currentUser == null) {
        throw StateError('Supabase no creó una sesión para la app.');
      }

      final rows = await client.from('properties').select('id').limit(200);
      _initialized = true;
      _record('SELECT properties · verificación de Supabase', rows.length);
    } catch (error) {
      _initialized = false;
      initializationError = error.toString();
    }
  }

  SupabaseClient get _client {
    if (!_initialized) {
      throw StateError(
        initializationError ?? 'La conexión con Supabase no está disponible.',
      );
    }
    return Supabase.instance.client;
  }

  Future<List<Map<String, Object?>>> listPublic() async {
    final rows = await _client
        .from('properties')
        .select('*')
        .eq('publication_status', 'published')
        .eq('commercial_status', 'available')
        .order('created_at', ascending: false)
        .limit(200);
    _record('SELECT · catálogo público de Supabase', rows.length);
    return List<Map<String, Object?>>.from(rows);
  }

  Future<String> createProperty(
    Property property, {
    required int localOwnerId,
  }) async {
    final localId = property.id;
    if (localId == null) {
      throw StateError('La publicación necesita un ID local antes del INSERT.');
    }
    final row = await _client
        .from('properties')
        .insert(_payload(property, localOwnerId: localOwnerId))
        .select('id')
        .single();
    _record('INSERT · properties en Supabase', 1);
    return row['id'] as String;
  }

  Future<void> updateProperty(
    String cloudId,
    Property property, {
    required int localOwnerId,
  }) async {
    await _client
        .from('properties')
        .update(_payload(property, localOwnerId: localOwnerId))
        .eq('id', cloudId)
        .select('id')
        .single();
    _record('UPDATE · properties en Supabase', 1);
  }

  Future<void> deleteProperty(String cloudId) async {
    final rows = await _client
        .from('properties')
        .delete()
        .eq('id', cloudId)
        .select('id');
    if (rows.isEmpty) {
      throw StateError('Supabase no encontró una fila autorizada para borrar.');
    }
    _record('DELETE · properties en Supabase', rows.length);
  }

  Future<void> updateStatus(
    String cloudId, {
    required String publicationStatus,
    required String commercialStatus,
    String? rejectionReason,
  }) async {
    await _client
        .from('properties')
        .update({
          'publication_status': publicationStatus,
          'commercial_status': commercialStatus,
          'rejection_reason': rejectionReason,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        })
        .eq('id', cloudId)
        .select('id')
        .single();
    _record('UPDATE · estado de publicación en Supabase', 1);
  }

  /// Loads all cloud listings for the active local advertiser identity.
  Future<List<Map<String, Object?>>> listMine(int localOwnerId) async {
    final userId = currentCloudUserId;
    if (userId == null) throw StateError('La sesión de nube no está activa.');
    final rows = await _client
        .from('properties')
        .select('*')
        .eq('owner_id', userId)
        .eq('local_owner_id', localOwnerId)
        .order('created_at', ascending: false)
        .limit(200);
    _record('SELECT · mis propiedades en Supabase', rows.length);
    return List<Map<String, Object?>>.from(rows);
  }

  Future<List<Map<String, Object?>>> listOwned() async {
    final userId = currentCloudUserId;
    if (userId == null) throw StateError('La sesión de nube no está activa.');
    final rows = await _client
        .from('properties')
        .select('*')
        .eq('owner_id', userId)
        .order('created_at', ascending: false)
        .limit(500);
    _record('SELECT · anuncios de la sesión en Supabase', rows.length);
    return List<Map<String, Object?>>.from(rows);
  }

  Map<String, Object?> _payload(
    Property property, {
    required int localOwnerId,
  }) {
    final image = property.imagePath;
    return {
      'local_id': property.id,
      'local_owner_id': localOwnerId,
      'title': property.title,
      'description': property.description,
      'property_type': property.type,
      'operation': property.operation,
      'price': property.price,
      'currency': 'PEN',
      'department': 'Lima',
      'province': 'Lima',
      'district': property.district,
      'address': property.address,
      'latitude': property.latitude,
      'longitude': property.longitude,
      'bedrooms': property.bedrooms,
      'bathrooms': property.bathrooms,
      'parking': property.parking,
      'built_area': property.builtArea,
      'total_area': property.totalArea,
      'age_years': property.ageYears,
      'publication_status': property.publicationStatus,
      'commercial_status': property.commercialStatus,
      'is_demo': property.isDemo,
      'image_url': image != null && image.startsWith('https://') ? image : null,
      'rejection_reason': property.rejectionReason,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
  }

  static void _record(String operation, int count) {
    lastOperation = operation;
    lastResultCount = count;
    lastSuccessAt = DateTime.now();
    initializationError = null;
  }
}
