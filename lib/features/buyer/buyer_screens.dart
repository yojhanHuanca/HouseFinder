import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/property_card.dart';
import '../../core/widgets/property_image.dart';
import '../../domain/property.dart';
import '../../providers/house_provider.dart';
import '../shared/account_screens.dart';

void openProperty(BuildContext context, Property property) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PropertyDetailScreen(property: property),
    ),
  );
}

class BuyerHomeScreen extends StatelessWidget {
  const BuyerHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final picks = provider.properties.take(4).toList();
    return RefreshIndicator(
      onRefresh: provider.refresh,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 19, 20, 110),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Lima · encuentra tu lugar',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.leaf,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Hola, ${provider.user?.name.split(' ').first ?? 'bienvenido'}',
                      style: const TextStyle(
                        fontFamily: 'serif',
                        fontSize: 29,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -.7,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton.filledTonal(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ),
                icon: const Icon(Icons.notifications_none_rounded),
                tooltip: 'Notificaciones',
              ),
            ],
          ),
          const SizedBox(height: 19),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.forest,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Un espacio para\ntu siguiente historia.',
                  style: TextStyle(
                    fontFamily: 'serif',
                    fontSize: 26,
                    height: 1.2,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Explora opciones en Lima a tu ritmo.',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 17),
                TextField(
                  onSubmitted: (value) {
                    context.read<HouseProvider>().setSearch(value);
                    context.read<HouseProvider>().setTab(1);
                  },
                  decoration: InputDecoration(
                    hintText: 'Distrito, zona o propiedad',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(13),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _quickAction(context, 'Comprar', Icons.key_outlined, () {
                  context.read<HouseProvider>().applyFilters(
                    newOperation: 'Venta',
                  );
                  context.read<HouseProvider>().setTab(1);
                }),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _quickAction(
                  context,
                  'Alquilar',
                  Icons.apartment_outlined,
                  () {
                    context.read<HouseProvider>().applyFilters(
                      newOperation: 'Alquiler',
                    );
                    context.read<HouseProvider>().setTab(1);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Descubre propiedades',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
              ),
              TextButton(
                onPressed: () => context.read<HouseProvider>().setTab(1),
                child: const Text('Ver todas'),
              ),
            ],
          ),
          if (provider.loading && picks.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: CircularProgressIndicator(),
              ),
            )
          else if (picks.isEmpty)
            const HouseEmptyState(
              icon: Icons.search_off,
              title: 'No encontramos opciones',
              body: 'Prueba limpiar los filtros de búsqueda.',
            )
          else
            ...picks.map(
              (p) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: PropertyCard(
                  property: p,
                  onTap: () => openProperty(context, p),
                  showCompare: true,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _quickAction(
    BuildContext context,
    String label,
    IconData icon,
    VoidCallback onTap,
  ) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(17),
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: AppColors.forest, size: 19),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
        ],
      ),
    ),
  );
}

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    if (_query.text != provider.query && !_query.selection.isValid) {
      _query.text = provider.query;
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Explorar',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _query,
                      onSubmitted: provider.setSearch,
                      decoration: const InputDecoration(
                        hintText: 'Buscar por zona o título',
                        prefixIcon: Icon(Icons.search),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 9),
                  IconButton.filledTonal(
                    onPressed: () => _showFilters(context, provider),
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: 'Filtros',
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${provider.properties.length} propiedades disponibles',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: provider.clearFilters,
                    child: const Text('Limpiar'),
                  ),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: provider.loading && provider.properties.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : provider.properties.isEmpty
              ? const HouseEmptyState(
                  icon: Icons.home_work_outlined,
                  title: 'Sin resultados',
                  body: 'Cambia el texto o quita algún filtro.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 2, 20, 105),
                  itemCount: provider.properties.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => PropertyCard(
                    property: provider.properties[i],
                    onTap: () => openProperty(context, provider.properties[i]),
                    showCompare: true,
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _showFilters(
    BuildContext context,
    HouseProvider provider,
  ) async {
    var operation = provider.operation;
    var type = provider.type;
    var low = provider.minPrice?.toStringAsFixed(0) ?? '';
    var high = provider.maxPrice?.toStringAsFixed(0) ?? '';
    var areaLow = provider.minArea?.toStringAsFixed(0) ?? '';
    var areaHigh = provider.maxArea?.toStringAsFixed(0) ?? '';
    int? rooms = provider.bedrooms;
    int? baths = provider.bathrooms;
    int? parking = provider.parking;
    var district = provider.district;
    var order = provider.order;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setStateSheet) => Padding(
          padding: EdgeInsets.fromLTRB(
            22,
            0,
            22,
            MediaQuery.viewInsetsOf(context).bottom + 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Ajusta tu búsqueda',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 17),
                const Text(
                  'Operación',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 8,
                  children: ['Todo', 'Venta', 'Alquiler']
                      .map(
                        (v) => ChoiceChip(
                          label: Text(v),
                          selected: operation == v,
                          onSelected: (_) => setStateSheet(() => operation = v),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Tipo de inmueble',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 8,
                  children:
                      [
                            'Todos',
                            'Departamento',
                            'Casa',
                            'Terreno',
                            'Local comercial',
                          ]
                          .map(
                            (v) => ChoiceChip(
                              label: Text(v),
                              selected: type == v,
                              onSelected: (_) => setStateSheet(() => type = v),
                            ),
                          )
                          .toList(),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Dormitorios mínimos',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 8,
                  children: [null, 1, 2, 3, 4]
                      .map(
                        (v) => ChoiceChip(
                          label: Text(v == null ? 'Cualquiera' : '$v+'),
                          selected: rooms == v,
                          onSelected: (_) => setStateSheet(() => rooms = v),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Baños mínimos',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 8,
                  children: [null, 1, 2, 3]
                      .map(
                        (v) => ChoiceChip(
                          label: Text(v == null ? 'Cualquiera' : '$v+'),
                          selected: baths == v,
                          onSelected: (_) => setStateSheet(() => baths = v),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Cocheras mínimas',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Wrap(
                  spacing: 8,
                  children: [null, 1, 2]
                      .map(
                        (v) => ChoiceChip(
                          label: Text(v == null ? 'Cualquiera' : '$v+'),
                          selected: parking == v,
                          onSelected: (_) => setStateSheet(() => parking = v),
                        ),
                      )
                      .toList(),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: district,
                  decoration: const InputDecoration(labelText: 'Distrito'),
                  items:
                      const [
                            'Todos',
                            'Miraflores',
                            'San Isidro',
                            'Santiago de Surco',
                            'La Molina',
                            'San Borja',
                            'Barranco',
                            'Magdalena',
                            'Jesús María',
                            'Santa Anita',
                            'San Miguel',
                          ]
                          .map(
                            (v) => DropdownMenuItem(value: v, child: Text(v)),
                          )
                          .toList(),
                  onChanged: (v) =>
                      setStateSheet(() => district = v ?? 'Todos'),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Rango de precio (S/)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: low,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Mínimo'),
                        onChanged: (v) => low = v,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        initialValue: high,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Máximo'),
                        onChanged: (v) => high = v,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Área total (m²)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        initialValue: areaLow,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Mínima'),
                        onChanged: (v) => areaLow = v,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextFormField(
                        initialValue: areaHigh,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Máxima'),
                        onChanged: (v) => areaHigh = v,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Text(
                  'Ordenar por',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                DropdownButtonFormField<String>(
                  initialValue: order,
                  items: const [
                    DropdownMenuItem(
                      value: 'newest',
                      child: Text('Más recientes'),
                    ),
                    DropdownMenuItem(
                      value: 'price_low',
                      child: Text('Precio menor'),
                    ),
                    DropdownMenuItem(
                      value: 'price_high',
                      child: Text('Precio mayor'),
                    ),
                    DropdownMenuItem(value: 'area', child: Text('Mayor área')),
                  ],
                  onChanged: (v) => setStateSheet(() => order = v ?? 'newest'),
                ),
                const SizedBox(height: 19),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () async {
                      Navigator.pop(sheetContext);
                      await provider.applyFilters(
                        newOperation: operation,
                        newType: type,
                        low: double.tryParse(low),
                        high: double.tryParse(high),
                        rooms: rooms,
                        baths: baths,
                        parkingSpaces: parking,
                        areaLow: double.tryParse(areaLow),
                        areaHigh: double.tryParse(areaHigh),
                        newDistrict: district,
                        newOrder: order,
                      );
                    },
                    child: const Text('Ver propiedades'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<HouseProvider>().favorites;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(20, 18, 20, 14),
          child: Text(
            'Tus favoritos',
            style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
          ),
        ),
        Expanded(
          child: favorites.isEmpty
              ? const HouseEmptyState(
                  icon: Icons.favorite_border,
                  title: 'Aún no guardas propiedades',
                  body: 'Toca el corazón de un anuncio para tenerlo a mano.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                  itemCount: favorites.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) => PropertyCard(
                    property: favorites[i],
                    onTap: () => openProperty(context, favorites[i]),
                    showCompare: true,
                  ),
                ),
        ),
      ],
    );
  }
}

enum _MapApiStatus { connecting, connected, partial, unavailable }

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  LatLng _center = const LatLng(-12.115, -77.04);
  String _tileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  final _mapController = MapController();
  final Map<String, bool> _recentTileResults = {};
  bool _locating = false;

  _MapApiStatus get _mapApiStatus {
    final loaded = _recentTileResults.values.where((value) => value).length;
    final failed = _recentTileResults.length - loaded;
    if (loaded == 0 && failed == 0) return _MapApiStatus.connecting;
    if (loaded > 0 && failed == 0) return _MapApiStatus.connected;
    if (loaded > 0) return _MapApiStatus.partial;
    return _MapApiStatus.unavailable;
  }

  String get _tileApiHost {
    final safeUrl = _tileUrl
        .replaceAll('{z}', '0')
        .replaceAll('{x}', '0')
        .replaceAll('{y}', '0');
    return Uri.tryParse(safeUrl)?.host ?? 'OpenStreetMap';
  }

  void _scheduleTileResult(TileImage tile, bool loaded) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final coordinates = tile.coordinates;
      final key = '${coordinates.z}/${coordinates.x}/${coordinates.y}';
      if (_recentTileResults[key] == loaded) return;
      setState(() {
        _recentTileResults.remove(key);
        _recentTileResults[key] = loaded;
        if (_recentTileResults.length > 24) {
          _recentTileResults.remove(_recentTileResults.keys.first);
        }
      });
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final tileUrl = await context.read<HouseProvider>().repository.setting(
        'osm_tile_url',
      );
      if (mounted && tileUrl != null && tileUrl != _tileUrl) {
        setState(() {
          _tileUrl = tileUrl;
          _recentTileResults.clear();
        });
      }
    });
  }

  Future<void> _locate() async {
    setState(() => _locating = true);
    try {
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw StateError('Permiso de ubicación no concedido.');
      }
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      if (!mounted) return;
      setState(() => _center = LatLng(position.latitude, position.longitude));
      _mapController.move(_center, 14);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final properties = context.watch<HouseProvider>().properties;
    final markers = properties
        .map(
          (p) => Marker(
            point: LatLng(p.latitude, p.longitude),
            width: 98,
            height: 42,
            child: GestureDetector(
              onTap: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => _MapPropertySheet(property: p),
              ),
              child: Container(
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.forest,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: Colors.white, width: 2),
                ),
                child: Text(
                  NumberFormat.compactCurrency(
                    locale: 'es_PE',
                    symbol: 'S/',
                  ).format(p.price),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
        )
        .toList();
    return Stack(
      children: [
        FlutterMap(
          mapController: _mapController,
          options: MapOptions(
            initialCenter: _center,
            initialZoom: 12,
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: _tileUrl,
              userAgentPackageName: 'com.housefinder.app',
              tileBuilder: (context, tileWidget, tile) {
                if (tile.loadFinishedAt != null && !tile.loadError) {
                  _scheduleTileResult(tile, true);
                }
                return tileWidget;
              },
              errorTileCallback: (tile, error, stackTrace) {
                _scheduleTileResult(tile, false);
              },
            ),
            MarkerLayer(markers: markers),
            const RichAttributionWidget(
              attributions: [
                TextSourceAttribution('© OpenStreetMap contributors'),
              ],
            ),
          ],
        ),
        Positioned(
          top: 16,
          left: 16,
          right: 16,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [
                BoxShadow(color: Color(0x18000000), blurRadius: 16),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Icon(Icons.map_outlined, color: AppColors.forest),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        '${properties.length} propiedades en el mapa',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            switch (_mapApiStatus) {
                              _MapApiStatus.connecting => Icons.sync_rounded,
                              _MapApiStatus.connected =>
                                Icons.cloud_done_outlined,
                              _MapApiStatus.partial =>
                                Icons.cloud_sync_outlined,
                              _MapApiStatus.unavailable =>
                                Icons.cloud_off_outlined,
                            },
                            size: 15,
                            color: switch (_mapApiStatus) {
                              _MapApiStatus.connecting => AppColors.muted,
                              _MapApiStatus.connected => AppColors.leaf,
                              _MapApiStatus.partial => const Color(0xFF8F601D),
                              _MapApiStatus.unavailable => AppColors.danger,
                            },
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              switch (_mapApiStatus) {
                                _MapApiStatus.connecting =>
                                  'Conectando a la API del mapa…',
                                _MapApiStatus.connected =>
                                  'API del mapa conectada',
                                _MapApiStatus.partial =>
                                  'Conexión parcial con el mapa',
                                _MapApiStatus.unavailable =>
                                  'API del mapa sin conexión',
                              },
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: switch (_mapApiStatus) {
                                  _MapApiStatus.connecting => AppColors.muted,
                                  _MapApiStatus.connected => AppColors.leaf,
                                  _MapApiStatus.partial => const Color(
                                    0xFF8F601D,
                                  ),
                                  _MapApiStatus.unavailable => AppColors.danger,
                                },
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.only(left: 20, top: 2),
                        child: Text(
                          'OpenStreetMap · $_tileApiHost',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Text(
                    'Lima',
                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: 16,
          bottom: 100,
          child: FloatingActionButton.small(
            onPressed: _locating ? null : _locate,
            backgroundColor: Colors.white,
            foregroundColor: AppColors.forest,
            child: _locating
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.my_location_rounded),
          ),
        ),
      ],
    );
  }
}

class _MapPropertySheet extends StatelessWidget {
  const _MapPropertySheet({required this.property});
  final Property property;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 0, 18, 25),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 64,
              height: 64,
              child: PropertyImage(path: property.imagePath),
            ),
          ),
          title: Text(
            property.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            '${property.district} · ${NumberFormat.currency(locale: 'es_PE', symbol: 'S/ ', decimalDigits: 0).format(property.price)}',
          ),
        ),
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            onPressed: () {
              Navigator.pop(context);
              openProperty(context, property);
            },
            child: const Text('Ver propiedad'),
          ),
        ),
      ],
    ),
  );
}

class PropertyDetailScreen extends StatefulWidget {
  const PropertyDetailScreen({super.key, required this.property});
  final Property property;
  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final p = context.read<HouseProvider>();
      p.repository.recordView(widget.property.id!, p.user?.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HouseProvider>();
    final p = widget.property;
    final favorite = provider.isFavorite(p);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 310,
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.arrow_back),
              ),
            ),
            actions: [
              IconButton(
                onPressed: () => provider.toggleFavorite(p),
                icon: CircleAvatar(
                  backgroundColor: Colors.white,
                  child: Icon(
                    favorite ? Icons.favorite : Icons.favorite_border,
                    color: favorite ? AppColors.danger : AppColors.ink,
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Hero(
                tag: 'property-${p.id}',
                child: PropertyGallery(property: p),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 21, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (p.isDemo)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'ANUNCIO DE DEMOSTRACIÓN · FOTO REFERENCIAL',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: .3,
                          color: AppColors.forest,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  const SizedBox(height: 13),
                  Text(
                    '${p.operation} · ${p.type}',
                    style: const TextStyle(
                      color: AppColors.leaf,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    p.title,
                    style: const TextStyle(
                      fontSize: 26,
                      height: 1.18,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: AppColors.muted,
                        size: 18,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '${p.address}, ${p.district}, Lima',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    NumberFormat.currency(
                      locale: 'es_PE',
                      symbol: 'S/ ',
                      decimalDigits: 0,
                    ).format(p.price),
                    style: const TextStyle(
                      color: AppColors.forest,
                      fontWeight: FontWeight.w800,
                      fontSize: 28,
                    ),
                  ),
                  const SizedBox(height: 17),
                  Wrap(
                    spacing: 9,
                    runSpacing: 9,
                    children: [
                      _feature(Icons.bed_outlined, '${p.bedrooms} dormitorios'),
                      _feature(Icons.bathtub_outlined, '${p.bathrooms} baños'),
                      _feature(
                        Icons.directions_car_outlined,
                        '${p.parking} cocheras',
                      ),
                      _feature(
                        Icons.square_foot,
                        '${p.totalArea.toStringAsFixed(0)} m² total',
                      ),
                      _feature(
                        Icons.home_work_outlined,
                        '${p.builtArea.toStringAsFixed(0)} m² techados',
                      ),
                      _feature(Icons.history, '${p.ageYears} años'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Acerca de este inmueble',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.description,
                    style: const TextStyle(
                      color: AppColors.muted,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            provider.toggleComparison(p);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Comparador actualizado. Máximo 4 inmuebles.',
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.compare_arrows),
                          label: const Text('Comparar'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _report(context, p),
                          icon: const Icon(Icons.flag_outlined),
                          label: const Text('Reportar'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton.icon(
                      onPressed: provider.user == null
                          ? null
                          : () => _requestVisit(context, provider, p),
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: const Text('Solicitar una visita'),
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'La información del anuncio debe ser verificada directamente con su anunciante.',
                    style: TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _feature(IconData icon, String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.forest),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );

  Future<void> _requestVisit(
    BuildContext context,
    HouseProvider provider,
    Property property,
  ) async {
    final message = TextEditingController();
    var date = DateTime.now().add(const Duration(days: 1));
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Solicitar visita'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  Icons.calendar_month,
                  color: AppColors.forest,
                ),
                title: Text(
                  DateFormat('EEE d MMM, HH:mm', 'es_PE').format(date),
                ),
                onTap: () async {
                  final chosen = await showDatePicker(
                    context: context,
                    initialDate: date,
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 90)),
                  );
                  if (chosen != null) {
                    setState(
                      () => date = DateTime(
                        chosen.year,
                        chosen.month,
                        chosen.day,
                        11,
                      ),
                    );
                  }
                },
              ),
              TextField(
                controller: message,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Mensaje para el anunciante',
                  hintText: 'Cuéntale qué horario te acomoda',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enviar solicitud'),
            ),
          ],
        ),
      ),
    );
    if (result == true && context.mounted) {
      try {
        await provider.repository.requestVisit(
          property: property,
          buyerId: provider.user!.id,
          date: date,
          message: message.text,
        );
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Solicitud guardada en este dispositivo.'),
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(e.toString())));
        }
      }
    }
    message.dispose();
  }

  Future<void> _report(BuildContext context, Property property) async {
    final p = context.read<HouseProvider>();
    final detail = TextEditingController();
    const reasons = [
      'Información incorrecta',
      'Precio engañoso',
      'Fotografías falsas',
      'Propiedad inexistente',
      'Publicación duplicada',
      'Otro motivo',
    ];
    var reason = reasons.first;
    final sent = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Reportar anuncio'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: reason,
                items: reasons
                    .map(
                      (r) => DropdownMenuItem(
                        value: r,
                        child: Text(r, overflow: TextOverflow.ellipsis),
                      ),
                    )
                    .toList(),
                onChanged: (v) => setState(() => reason = v ?? reasons.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: detail,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Detalle (opcional)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enviar'),
            ),
          ],
        ),
      ),
    );
    if (sent == true && p.user != null) {
      await p.repository.createVisitRequestReport(
        propertyId: property.id!,
        reporterId: p.user!.id,
        reason: reason,
        detail: detail.text,
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reporte enviado para revisión.')),
        );
      }
    }
    detail.dispose();
  }
}

class HouseEmptyState extends StatelessWidget {
  const HouseEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
  });
  final IconData icon;
  final String title;
  final String body;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(30),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppColors.sage,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(icon, color: AppColors.forest, size: 28),
          ),
          const SizedBox(height: 15),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    ),
  );
}

class PropertyGallery extends StatefulWidget {
  const PropertyGallery({super.key, required this.property});
  final Property property;
  @override
  State<PropertyGallery> createState() => _PropertyGalleryState();
}

class _PropertyGalleryState extends State<PropertyGallery> {
  late Future<List<String>> _images;
  final _controller = PageController();
  int _index = 0;
  @override
  void initState() {
    super.initState();
    _images = context.read<HouseProvider>().repository.imagesForProperty(
      widget.property.id!,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<List<String>>(
    future: _images,
    builder: (context, snapshot) {
      final paths = snapshot.data?.isNotEmpty == true
          ? snapshot.data!
          : [widget.property.imagePath ?? ''];
      return Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _controller,
            itemCount: paths.length,
            onPageChanged: (index) => setState(() => _index = index),
            itemBuilder: (context, index) => PropertyImage(path: paths[index]),
          ),
          if (paths.length > 1)
            Positioned(
              bottom: 17,
              right: 17,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${_index + 1} / ${paths.length}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}
