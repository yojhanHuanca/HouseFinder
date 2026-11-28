import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1/core/database/app_database.dart';
import 'package:flutter_application_1/core/services/nominatim_service.dart';
import 'package:flutter_application_1/data/house_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;
  late Database db;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });
  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('housefinder-geo-');
    db = await AppDatabase.openAt(
      '${tempDir.path}${Platform.pathSeparator}test.db',
    );
  });
  tearDown(() async {
    await db.close();
    await tempDir.delete(recursive: true);
  });

  test(
    'consulta Nominatim bajo demanda y almacena resultado para no repetir llamadas',
    () async {
      final adapter = _NominatimAdapter();
      final dio = Dio(
        BaseOptions(baseUrl: 'https://nominatim.openstreetmap.org'),
      )..httpClientAdapter = adapter;
      final service = NominatimService(db, client: dio);
      final first = await service.search('Parque Kennedy, Miraflores, Lima');
      final second = await service.search('Parque Kennedy, Miraflores, Lima');
      final reversed = await service.reverse(-12.12, -77.03);

      expect(first.single.latitude, closeTo(-12.12, .001));
      expect(first.single.longitude, closeTo(-77.03, .001));
      expect(second.single.name, first.single.name);
      expect(reversed.name, 'Miraflores, Lima, Perú');
      expect(adapter.calls, 2);
      expect(adapter.requests.first.queryParameters['format'], 'jsonv2');
      expect(adapter.requests.first.queryParameters['countrycodes'], 'pe');
    },
  );

  test('fallo de geocodificación no bloquea el catálogo local', () async {
    final dio = Dio()..httpClientAdapter = _NominatimAdapter(fail: true);
    final service = NominatimService(db, client: dio);
    await expectLater(
      service.search('Dirección fuera de línea'),
      throwsA(isA<DioException>()),
    );
    expect((await HouseRepository(db).browse()), hasLength(10));
  });
}

class _NominatimAdapter implements HttpClientAdapter {
  _NominatimAdapter({this.fail = false});
  final bool fail;
  int calls = 0;
  RequestOptions? lastRequest;
  final requests = <RequestOptions>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    lastRequest = options;
    requests.add(options);
    if (fail) {
      throw DioException(
        requestOptions: options,
        type: DioExceptionType.connectionError,
        message: 'offline',
      );
    }
    if (options.path.endsWith('/search')) {
      return ResponseBody.fromString(
        jsonEncode([
          {
            'display_name': 'Parque Kennedy, Miraflores, Lima, Perú',
            'lat': '-12.1200',
            'lon': '-77.0300',
          },
        ]),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    }
    return ResponseBody.fromString(
      jsonEncode({'display_name': 'Miraflores, Lima, Perú'}),
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
