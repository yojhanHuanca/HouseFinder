import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/database/app_database.dart';
import 'package:flutter_application_1/core/theme/app_theme.dart';
import 'package:flutter_application_1/features/auth/login_screen.dart';
import 'package:flutter_application_1/providers/house_provider.dart';
import 'package:provider/provider.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory tempDir;
  late Database db;
  late HouseProvider provider;

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('housefinder-widget-');
    db = await AppDatabase.openAt(
      '${tempDir.path}${Platform.pathSeparator}test.db',
    );
    provider = HouseProvider(db);
    await provider.loadBrowse();
  });

  tearDown(() async {
    provider.dispose();
    await db.close();
    await tempDir.delete(recursive: true);
  });

  testWidgets('muestra el acceso HouseFinder y sus perfiles de demostración', (
    tester,
  ) async {
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: provider,
        child: MaterialApp(theme: buildAppTheme(), home: const LoginScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Tu próximo hogar'), findsOneWidget);
    expect(find.text('Acceso de demostración'), findsOneWidget);
    expect(find.text('Entrar como Comprador'), findsOneWidget);
    expect(find.text('Entrar como Anunciante'), findsOneWidget);
    expect(find.text('Entrar como Administrador'), findsOneWidget);
  });
}
