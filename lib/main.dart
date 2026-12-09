import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import 'app_shell.dart';
import 'core/database/app_database.dart';
import 'core/services/cloud_property_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/house_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_PE');
  await CloudPropertyService.initialize();
  runApp(const HouseFinderBootstrap());
}

class HouseFinderBootstrap extends StatefulWidget {
  const HouseFinderBootstrap({super.key});
  @override
  State<HouseFinderBootstrap> createState() => _HouseFinderBootstrapState();
}

class _HouseFinderBootstrapState extends State<HouseFinderBootstrap> {
  late final Future<Database> _database = AppDatabase.instance;

  @override
  Widget build(BuildContext context) => FutureBuilder<Database>(
    future: _database,
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return MaterialApp(
          home: Scaffold(
            backgroundColor: AppColors.mist,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No se pudo iniciar la base local.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        );
      }
      if (!snapshot.hasData) {
        return MaterialApp(theme: buildAppTheme(), home: const _SplashScreen());
      }
      return ChangeNotifierProvider(
        create: (_) => HouseProvider(snapshot.data!)..initializeCatalog(),
        child: const HouseFinderApp(),
      );
    },
  );
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.forest,
    body: Center(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: .82, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutBack,
        builder: (context, value, child) => Opacity(
          opacity: ((value - .82) / .18).clamp(0, 1),
          child: Transform.scale(scale: value, child: child),
        ),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.home_work_rounded, size: 64, color: Colors.white),
            SizedBox(height: 16),
            Text(
              'HouseFinder',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 26,
                color: Colors.white,
                letterSpacing: .4,
              ),
            ),
            SizedBox(height: 26),
            SizedBox(
              width: 23,
              height: 23,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
