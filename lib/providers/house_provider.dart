import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../core/services/cloud_property_service.dart';
import '../core/services/nominatim_service.dart';
import '../data/house_repository.dart';
import '../domain/app_user.dart';
import '../domain/property.dart';

class HouseProvider extends ChangeNotifier {
  HouseProvider(Database db)
    : repository = HouseRepository(db),
      geocoder = NominatimService(db);

  final HouseRepository repository;
  final NominatimService geocoder;
  AppUser? user;
  List<Property> properties = [];
  List<Property> favorites = [];
  List<Property> ownProperties = [];
  List<Property> moderationQueue = [];
  final List<Property> comparison = [];
  bool loading = false;
  String? error;
  int tabIndex = 0;
  String query = '';
  String operation = 'Todo';
  String type = 'Todos';
  double? minPrice;
  double? maxPrice;
  int? bedrooms;
  int? bathrooms;
  int? parking;
  double? minArea;
  double? maxArea;
  String district = 'Todos';
  String order = 'newest';

  bool get isBuyer => user?.role == 'buyer';
  bool get isAdvertiser => user?.role == 'advertiser';
  bool get isAdmin => user?.role == 'admin';

  Future<void> initializeCatalog() async {
    if (CloudPropertyService.isReady) {
      try {
        await repository.seedDemoCatalogInCloud();
      } catch (e) {
        error = 'No se pudieron preparar los datos de Supabase: $e';
      }
    }
    await loadBrowse();
  }

  Future<bool> signIn(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await repository.login(email, password);
      if (user == null) {
        error = 'Correo o contraseña incorrectos, o cuenta desactivada.';
        return false;
      }
      tabIndex = 0;
      await refresh();
      return true;
    } catch (e) {
      error = 'No se pudo iniciar sesión: $e';
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    user = null;
    properties = [];
    favorites = [];
    ownProperties = [];
    comparison.clear();
    tabIndex = 0;
    await loadBrowse();
  }

  Future<bool> signUp({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await repository.register(
        name: name,
        email: email,
        password: password,
        role: role,
      );
      tabIndex = 0;
      await refresh();
      return true;
    } catch (e) {
      error = e
          .toString()
          .replaceFirst('Bad state: ', '')
          .replaceFirst('Invalid argument(s): ', '');
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    if (isBuyer) {
      await Future.wait([loadBrowse(), loadFavorites()]);
    } else if (isAdvertiser) {
      ownProperties = await repository.propertiesForOwner(user!.id);
    } else if (isAdmin) {
      moderationQueue = await repository.pendingProperties();
    }
    notifyListeners();
  }

  Future<void> loadBrowse() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      properties = await repository.browse(
        query: query,
        operation: operation,
        type: type,
        minPrice: minPrice,
        maxPrice: maxPrice,
        bedrooms: bedrooms,
        order: order,
        bathrooms: bathrooms,
        parking: parking,
        minArea: minArea,
        maxArea: maxArea,
        district: district,
      );
    } catch (e) {
      error = CloudPropertyService.isConfigured
          ? 'No se pudieron cargar los inmuebles desde Supabase: $e'
          : 'No se pudieron cargar los inmuebles de demostración.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorites() async {
    if (user != null) favorites = await repository.favorites(user!.id);
    notifyListeners();
  }

  Future<void> setSearch(String value) async {
    query = value;
    if (user?.role == 'buyer') await repository.recordSearch(user!.id, value);
    await loadBrowse();
  }

  Future<void> toggleFavorite(Property property) async {
    if (user == null) return;
    await repository.toggleFavorite(user!.id, property.id!);
    await loadFavorites();
  }

  bool isFavorite(Property property) =>
      favorites.any((item) => item.id == property.id);

  void setTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  Future<void> applyFilters({
    String? newOperation,
    String? newType,
    double? low,
    double? high,
    int? rooms,
    int? baths,
    int? parkingSpaces,
    double? areaLow,
    double? areaHigh,
    String? newDistrict,
    String? newOrder,
  }) async {
    operation = newOperation ?? operation;
    type = newType ?? type;
    minPrice = low;
    maxPrice = high;
    bedrooms = rooms;
    bathrooms = baths;
    parking = parkingSpaces;
    minArea = areaLow;
    maxArea = areaHigh;
    district = newDistrict ?? district;
    order = newOrder ?? order;
    await loadBrowse();
  }

  void toggleComparison(Property property) {
    final existing = comparison.indexWhere((item) => item.id == property.id);
    if (existing >= 0) {
      comparison.removeAt(existing);
    } else if (comparison.length < 4) {
      comparison.add(property);
    }
    notifyListeners();
  }

  void clearFilters() {
    query = '';
    operation = 'Todo';
    type = 'Todos';
    minPrice = null;
    maxPrice = null;
    bedrooms = null;
    bathrooms = null;
    parking = null;
    minArea = null;
    maxArea = null;
    district = 'Todos';
    order = 'newest';
    loadBrowse();
  }

  Future<void> saveProperty(Property property, {String? imagePath}) async {
    if (user?.role != 'advertiser') {
      throw StateError('Solo un anunciante puede publicar propiedades.');
    }
    await repository.saveProperty(property, imagePath: imagePath);
    await refresh();
  }

  Future<void> savePropertyImages(
    Property property,
    List<String> imagePaths,
  ) async {
    if (user?.role != 'advertiser') {
      throw StateError('Solo un anunciante puede publicar propiedades.');
    }
    await repository.saveProperty(property, imagePaths: imagePaths);
    await refresh();
  }

  Future<void> updateProfile(String name, String? phone) async {
    if (user == null) throw StateError('Inicia sesión para continuar.');
    await repository.updateProfile(userId: user!.id, name: name, phone: phone);
    user = await repository.user(user!.id);
    notifyListeners();
  }

  Future<void> deleteProperty(int id) async {
    if (user == null) throw StateError('Inicia sesión para continuar.');
    await repository.deleteProperty(id, user!.id);
    await refresh();
  }

  Future<void> moderate(
    Property property,
    String action, {
    String note = '',
  }) async {
    if (user?.role != 'admin') {
      throw StateError('Solo administración puede moderar publicaciones.');
    }
    await repository.moderate(property, user!.id, action, note: note);
    await refresh();
  }
}
