import 'dart:async';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

class GeoResult {
  const GeoResult({
    required this.name,
    required this.latitude,
    required this.longitude,
    this.fromCache = false,
  });
  final String name;
  final double latitude;
  final double longitude;
  final bool fromCache;
}

/// Explicit, cached geocoding only. Requests are spaced to respect Nominatim's
/// public service policy; map tiles remain separate and show OSM attribution.
class NominatimService {
  NominatimService(this.db, {Dio? client})
    : _dio =
          client ??
          Dio(
            BaseOptions(
              baseUrl: 'https://nominatim.openstreetmap.org',
              connectTimeout: const Duration(seconds: 8),
              receiveTimeout: const Duration(seconds: 10),
              headers: const {
                'User-Agent': 'HouseFinder/1.0 (Android; com.housefinder.app)',
              },
            ),
          );

  final Database db;
  final Dio _dio;
  static DateTime? _lastRequest;
  static Future<void> _requestQueue = Future<void>.value();
  Future<void>? _configuration;

  Future<void> _configureEndpoint() => _configuration ??= () async {
    final rows = await db.query(
      'app_settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['nominatim_base_url'],
      limit: 1,
    );
    if (rows.isNotEmpty) {
      final endpoint = rows.first['value'] as String;
      if (endpoint.startsWith('https://')) _dio.options.baseUrl = endpoint;
    }
  }();

  Future<void> setBaseUrl(int adminId, String url) async {
    final roles = await db.query(
      'users',
      columns: ['role'],
      where: 'id = ? AND is_active = 1',
      whereArgs: [adminId],
      limit: 1,
    );
    if (roles.isEmpty || roles.first['role'] != 'admin') {
      throw StateError('Se requiere una cuenta administradora.');
    }
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw ArgumentError('Usa un endpoint HTTPS válido.');
    }
    final normalized = url.trim().replaceFirst(RegExp(r'/+$'), '');
    await db.insert('app_settings', {
      'key': 'nominatim_base_url',
      'value': normalized,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    _dio.options.baseUrl = normalized;
    _configuration = Future<void>.value();
  }

  Future<void> _respectRateLimit() {
    final release = Completer<void>();
    _requestQueue = _requestQueue.then((_) async {
      final last = _lastRequest;
      if (last != null) {
        final remaining =
            const Duration(seconds: 1) - DateTime.now().difference(last);
        if (remaining > Duration.zero) await Future<void>.delayed(remaining);
      }
      _lastRequest = DateTime.now();
      release.complete();
    });
    return release.future;
  }

  Future<List<GeoResult>> search(String query) async {
    await _configureEndpoint();
    final normalized = query.trim();
    if (normalized.length < 3) return const [];
    final cached = await db.query(
      'geocode_cache',
      where: 'query = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (cached.isNotEmpty) {
      final row = cached.first;
      return [
        GeoResult(
          name: row['display_name'] as String,
          latitude: (row['latitude'] as num).toDouble(),
          longitude: (row['longitude'] as num).toDouble(),
          fromCache: true,
        ),
      ];
    }
    await _respectRateLimit();
    final response = await _dio.get<List<dynamic>>(
      '/search',
      queryParameters: {
        'q': normalized,
        'format': 'jsonv2',
        'limit': 5,
        'addressdetails': 1,
        'countrycodes': 'pe',
      },
    );
    final rows = response.data ?? const [];
    final results = rows
        .whereType<Map<String, dynamic>>()
        .map(
          (row) => GeoResult(
            name: row['display_name'] as String? ?? normalized,
            latitude: double.parse(row['lat'] as String),
            longitude: double.parse(row['lon'] as String),
          ),
        )
        .toList();
    if (results.isNotEmpty) {
      await db.insert('geocode_cache', {
        'query': normalized,
        'display_name': results.first.name,
        'latitude': results.first.latitude,
        'longitude': results.first.longitude,
        'cached_at': DateTime.now().toIso8601String(),
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }
    return results;
  }

  Future<GeoResult> reverse(double latitude, double longitude) async {
    await _configureEndpoint();
    final cacheKey =
        'reverse:${latitude.toStringAsFixed(5)},${longitude.toStringAsFixed(5)}';
    final cached = await db.query(
      'geocode_cache',
      where: 'query = ?',
      whereArgs: [cacheKey],
      limit: 1,
    );
    if (cached.isNotEmpty) {
      final row = cached.first;
      return GeoResult(
        name: row['display_name'] as String,
        latitude: (row['latitude'] as num).toDouble(),
        longitude: (row['longitude'] as num).toDouble(),
        fromCache: true,
      );
    }
    await _respectRateLimit();
    final response = await _dio.get<Map<String, dynamic>>(
      '/reverse',
      queryParameters: {
        'lat': latitude,
        'lon': longitude,
        'format': 'jsonv2',
        'zoom': 18,
      },
    );
    final data = response.data;
    if (data == null || data['display_name'] is! String) {
      throw StateError('No encontramos una dirección para ese punto.');
    }
    final result = GeoResult(
      name: data['display_name'] as String,
      latitude: latitude,
      longitude: longitude,
    );
    await db.insert('geocode_cache', {
      'query': cacheKey,
      'display_name': result.name,
      'latitude': latitude,
      'longitude': longitude,
      'cached_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return result;
  }
}
