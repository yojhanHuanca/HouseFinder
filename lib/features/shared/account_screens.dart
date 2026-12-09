import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/property_card.dart';
import '../../core/widgets/property_image.dart';
import '../../domain/property.dart';
import '../../providers/house_provider.dart';
import '../buyer/buyer_screens.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<HouseProvider>();
    final user = p.user!;
    final role = switch (user.role) {
      'buyer' => 'Comprador',
      'advertiser' => 'Anunciante',
      _ => 'Administrador',
    };
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 108),
      children: [
        const Text(
          'Tu cuenta',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(21),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              CircleAvatar(
                radius: 27,
                backgroundColor: AppColors.sage,
                child: Text(
                  user.name.characters.first.toUpperCase(),
                  style: const TextStyle(
                    color: AppColors.forest,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      user.email,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.sage,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        role,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppColors.forest,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 21),
        _menu(
          context,
          Icons.edit_outlined,
          'Editar perfil',
          'Actualiza tu información local',
          () => _editProfile(context),
        ),
        _menu(
          context,
          Icons.notifications_none_rounded,
          'Notificaciones',
          'Mensajes sobre visitas y publicaciones',
          () => Navigator.push(
            context,
            MaterialPageRoute<void>(
              builder: (_) => const NotificationsScreen(),
            ),
          ),
        ),
        if (p.isBuyer) ...[
          _menu(
            context,
            Icons.compare_arrows_rounded,
            'Comparar propiedades',
            '${p.comparison.length} seleccionadas',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(builder: (_) => const ComparisonScreen()),
            ),
          ),
          _menu(
            context,
            Icons.bookmarks_outlined,
            'Mis colecciones',
            'Guarda y organiza opciones',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const CollectionsScreen(),
              ),
            ),
          ),
          _menu(
            context,
            Icons.history,
            'Historial de búsqueda',
            'Vuelve a tus últimas búsquedas',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const SearchHistoryScreen(),
              ),
            ),
          ),
          _menu(
            context,
            Icons.event_note_outlined,
            'Solicitudes de visita',
            'Consulta tus solicitudes',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const VisitRequestsScreen(advertiser: false),
              ),
            ),
          ),
        ],
        if (p.isAdvertiser)
          _menu(
            context,
            Icons.event_available_outlined,
            'Solicitudes recibidas',
            'Gestiona las visitas',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const VisitRequestsScreen(advertiser: true),
              ),
            ),
          ),
        if (p.isAdmin)
          _menu(
            context,
            Icons.map_outlined,
            'Servicios geográficos',
            'Configura los endpoints de mapas',
            () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const MapProvidersScreen(),
              ),
            ),
          ),
        _menu(
          context,
          Icons.info_outline,
          'Acerca de HouseFinder',
          'Datos de demostración almacenados localmente',
          () => showAboutDialog(
            context: context,
            applicationName: 'HouseFinder',
            applicationVersion: '1.0.0',
            children: const [
              Text(
                'Proyecto académico. Los anuncios y las imágenes precargados son referenciales y no representan ofertas verificadas.',
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => p.signOut(),
          icon: const Icon(Icons.logout_rounded),
          label: const Text('Cerrar sesión'),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.danger,
            minimumSize: const Size.fromHeight(48),
          ),
        ),
      ],
    );
  }

  Widget _menu(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(vertical: 3, horizontal: 2),
    leading: Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: AppColors.sage,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: AppColors.forest, size: 21),
    ),
    title: Text(
      title,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(color: AppColors.muted, fontSize: 11),
    ),
    trailing: const Icon(Icons.chevron_right, color: AppColors.muted),
  );

  Future<void> _editProfile(BuildContext context) async {
    final p = context.read<HouseProvider>();
    final name = TextEditingController(text: p.user!.name);
    final phone = TextEditingController(text: p.user!.phone ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar perfil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Teléfono'),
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) await p.updateProfile(name.text, phone.text);
    name.dispose();
    phone.dispose();
  }
}

class MapProvidersScreen extends StatefulWidget {
  const MapProvidersScreen({super.key});
  @override
  State<MapProvidersScreen> createState() => _MapProvidersScreenState();
}

class _MapProvidersScreenState extends State<MapProvidersScreen> {
  final _geocoder = TextEditingController(
    text: 'https://nominatim.openstreetmap.org',
  );
  final _tiles = TextEditingController(
    text: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
  );
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _geocoder.dispose();
    _tiles.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final repo = context.read<HouseProvider>().repository;
    _geocoder.text = await repo.setting('nominatim_base_url') ?? _geocoder.text;
    _tiles.text = await repo.setting('osm_tile_url') ?? _tiles.text;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Servicios geográficos')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Endpoints HTTPS',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 8),
        const Text(
          'La app usa Nominatim para geocodificar y teselas de OpenStreetMap para el mapa. Puedes cambiar ambos endpoints por servicios compatibles.',
          style: TextStyle(color: AppColors.muted, height: 1.45),
        ),
        const SizedBox(height: 20),
        TextField(
          controller: _geocoder,
          decoration: const InputDecoration(
            labelText: 'Base URL de geocodificación',
            helperText:
                'Debe exponer /search y /reverse. Se consulta solo cuando el usuario lo solicita.',
          ),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: _tiles,
          decoration: const InputDecoration(
            labelText: 'URL de teselas',
            helperText: 'La plantilla debe incluir {z}, {x} y {y}.',
          ),
        ),
        const SizedBox(height: 18),
        SizedBox(
          height: 50,
          child: FilledButton(
            onPressed: _saving ? null : _save,
            child: _saving
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('Guardar configuración'),
          ),
        ),
      ],
    ),
  );

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      if (!_tiles.text.contains('{z}') ||
          !_tiles.text.contains('{x}') ||
          !_tiles.text.contains('{y}')) {
        throw ArgumentError(
          'La plantilla de teselas debe incluir {z}, {x} y {y}.',
        );
      }
      final p = context.read<HouseProvider>();
      await p.repository.updateServiceSetting(
        p.user!.id,
        'nominatim_base_url',
        _geocoder.text,
      );
      await p.geocoder.setBaseUrl(p.user!.id, _geocoder.text);
      await p.repository.updateServiceSetting(
        p.user!.id,
        'osm_tile_url',
        _tiles.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Configuración guardada en SQLite.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Future<List<Map<String, Object?>>> _items;
  @override
  void initState() {
    super.initState();
    final p = context.read<HouseProvider>();
    _items = p.repository.notificationsFor(p.user!.id);
    p.repository.markNotificationsRead(p.user!.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Notificaciones')),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _items,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(child: Text('No tienes notificaciones todavía.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final item = snapshot.data![i];
            final date =
                DateTime.tryParse(item['created_at'] as String) ??
                DateTime.now();
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: AppColors.sage,
                child: Icon(
                  item['kind'] == 'request'
                      ? Icons.event_available_outlined
                      : Icons.info_outline,
                  color: AppColors.forest,
                ),
              ),
              title: Text(
                item['title'] as String,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '${item['body']}\n${DateFormat('d MMM, HH:mm', 'es_PE').format(date)}',
              ),
            );
          },
        );
      },
    ),
  );
}

class SearchHistoryScreen extends StatefulWidget {
  const SearchHistoryScreen({super.key});
  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  late Future<List<Map<String, Object?>>> _items;
  @override
  void initState() {
    super.initState();
    final p = context.read<HouseProvider>();
    _items = p.repository.db.query(
      'search_history',
      where: 'user_id = ?',
      whereArgs: [p.user!.id],
      orderBy: 'created_at DESC',
      limit: 50,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Historial de búsqueda')),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _items,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Tus búsquedas recientes aparecerán aquí.'),
          );
        }
        return ListView.separated(
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final row = snapshot.data![i];
            return ListTile(
              leading: const Icon(Icons.history, color: AppColors.forest),
              title: Text(row['query'] as String),
              trailing: const Icon(Icons.north_west, size: 17),
              onTap: () {
                final p = context.read<HouseProvider>();
                p.setSearch(row['query'] as String);
                p.setTab(1);
                Navigator.pop(context);
              },
            );
          },
        );
      },
    ),
  );
}

class ComparisonScreen extends StatefulWidget {
  const ComparisonScreen({super.key});
  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  final _name = TextEditingController(text: 'Mi comparación');
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<HouseProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Comparar propiedades'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const SavedComparisonsScreen(),
              ),
            ),
            icon: const Icon(Icons.history),
            tooltip: 'Comparaciones guardadas',
          ),
        ],
      ),
      body: p.comparison.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(30),
                child: Text(
                  'Añade propiedades al comparador desde Explorar. Puedes comparar hasta cuatro.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(19),
              children: [
                Text(
                  '${p.comparison.length} de 4 seleccionadas',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 14),
                ...p.comparison.map(
                  (property) => _comparisonTile(context, property, p),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Resumen',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
                ),
                const SizedBox(height: 10),
                _comparisonRow(
                  'Precio',
                  (x) => NumberFormat.currency(
                    locale: 'es_PE',
                    symbol: 'S/ ',
                    decimalDigits: 0,
                  ).format(x.price),
                  p.comparison,
                ),
                _comparisonRow(
                  'Precio por m²',
                  (x) => x.totalArea > 0
                      ? NumberFormat.currency(
                          locale: 'es_PE',
                          symbol: 'S/ ',
                          decimalDigits: 0,
                        ).format(x.price / x.totalArea)
                      : '—',
                  p.comparison,
                ),
                _comparisonRow('Tipo', (x) => x.type, p.comparison),
                _comparisonRow('Operación', (x) => x.operation, p.comparison),
                _comparisonRow('Ubicación', (x) => x.district, p.comparison),
                _comparisonRow(
                  'Dormitorios',
                  (x) => '${x.bedrooms}',
                  p.comparison,
                ),
                _comparisonRow('Baños', (x) => '${x.bathrooms}', p.comparison),
                _comparisonRow('Cochera', (x) => '${x.parking}', p.comparison),
                _comparisonRow(
                  'Área total',
                  (x) => '${x.totalArea.toStringAsFixed(0)} m²',
                  p.comparison,
                ),
                _comparisonRow(
                  'Antigüedad',
                  (x) => '${x.ageYears} años',
                  p.comparison,
                ),
                const SizedBox(height: 18),
                TextField(
                  controller: _name,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la comparación',
                  ),
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () async {
                    await p.repository.saveComparison(
                      p.user!.id,
                      _name.text.trim().isEmpty
                          ? 'Comparación'
                          : _name.text.trim(),
                      p.comparison.map((x) => x.id!).toList(),
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Comparación guardada en SQLite.'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.bookmark_add_outlined),
                  label: const Text('Guardar comparación'),
                ),
              ],
            ),
    );
  }

  Widget _comparisonTile(
    BuildContext context,
    Property property,
    HouseProvider p,
  ) => Container(
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.border),
    ),
    child: Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 65,
            height: 58,
            child: PropertyImage(path: property.imagePath),
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            property.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        IconButton(
          onPressed: () => p.toggleComparison(property),
          icon: const Icon(Icons.close, color: AppColors.muted),
        ),
      ],
    ),
  );

  Widget _comparisonRow(
    String label,
    String Function(Property) value,
    List<Property> properties,
  ) => Container(
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 11),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: AppColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppColors.muted),
        ),
        const SizedBox(height: 7),
        Row(
          children: properties
              .map(
                (p) => Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(right: 7),
                    child: Text(
                      value(p),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        ),
      ],
    ),
  );
}

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});
  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  late Future<List<Map<String, Object?>>> _collections;
  @override
  void initState() {
    super.initState();
    final p = context.read<HouseProvider>();
    _collections = p.repository.collections(p.user!.id);
  }

  void _reload() {
    setState(
      () => _collections = context.read<HouseProvider>().repository.collections(
        context.read<HouseProvider>().user!.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis colecciones'),
        actions: [
          IconButton(
            onPressed: _create,
            icon: const Icon(Icons.add),
            tooltip: 'Crear colección',
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, Object?>>>(
        future: _collections,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.data!.isEmpty) {
            return const Center(
              child: Text('Crea una colección para ordenar tus opciones.'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: snapshot.data!.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final collection = snapshot.data![i];
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.bookmark_outline,
                    color: AppColors.forest,
                  ),
                  title: Text(
                    collection['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(collection['note'] as String? ?? ''),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') _editCollection(collection);
                      if (action == 'delete') _deleteCollection(collection);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 'edit', child: Text('Editar')),
                      PopupMenuItem(value: 'delete', child: Text('Eliminar')),
                    ],
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => CollectionDetailScreen(
                        collectionId: collection['id'] as int,
                        name: collection['name'] as String,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _create() async {
    final p = context.read<HouseProvider>();
    final name = TextEditingController();
    final note = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nueva colección'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 9),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'Nota (opcional)'),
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
            child: const Text('Crear'),
          ),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty) {
      await p.repository.createCollection(
        p.user!.id,
        name.text,
        note: note.text,
      );
      _reload();
    }
    name.dispose();
    note.dispose();
  }

  Future<void> _editCollection(Map<String, Object?> collection) async {
    final p = context.read<HouseProvider>();
    final name = TextEditingController(text: collection['name'] as String);
    final note = TextEditingController(
      text: collection['note'] as String? ?? '',
    );
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar colección'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Nombre'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: note,
              decoration: const InputDecoration(labelText: 'Nota'),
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
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await p.repository.renameCollection(
        p.user!.id,
        collection['id'] as int,
        name.text,
        note: note.text,
      );
      _reload();
    }
    name.dispose();
    note.dispose();
  }

  Future<void> _deleteCollection(Map<String, Object?> collection) async {
    final p = context.read<HouseProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar colección'),
        content: Text('¿Eliminar “${collection['name']}”?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await p.repository.deleteCollection(p.user!.id, collection['id'] as int);
      _reload();
    }
  }
}

class CollectionDetailScreen extends StatefulWidget {
  const CollectionDetailScreen({
    super.key,
    required this.collectionId,
    required this.name,
  });
  final int collectionId;
  final String name;
  @override
  State<CollectionDetailScreen> createState() => _CollectionDetailScreenState();
}

class _CollectionDetailScreenState extends State<CollectionDetailScreen> {
  late Future<List<Map<String, Object?>>> _items;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final p = context.read<HouseProvider>();
    _items = p.repository.collectionItems(widget.collectionId, p.user!.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.name),
      actions: [
        IconButton(
          onPressed: _addFavorite,
          icon: const Icon(Icons.add),
          tooltip: 'Agregar favorito',
        ),
      ],
    ),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _items,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(
            child: Text('Colección vacía. Usa + para agregar un favorito.'),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final property = Property.fromMap(snapshot.data![i]);
            return Stack(
              children: [
                PropertyCard(
                  property: property,
                  onTap: () => openProperty(context, property),
                ),
                Positioned(
                  right: 5,
                  bottom: 7,
                  child: IconButton.filledTonal(
                    onPressed: () async {
                      final p = context.read<HouseProvider>();
                      await p.repository.removeFromCollection(
                        p.user!.id,
                        widget.collectionId,
                        property.id!,
                      );
                      setState(_reload);
                    },
                    icon: const Icon(Icons.bookmark_remove_outlined),
                    tooltip: 'Quitar de colección',
                  ),
                ),
              ],
            );
          },
        );
      },
    ),
  );

  Future<void> _addFavorite() async {
    final p = context.read<HouseProvider>();
    final chosen = await showModalBottomSheet<Property>(
      context: context,
      showDragHandle: true,
      builder: (ctx) => ListView(
        shrinkWrap: true,
        children: [
          const ListTile(
            title: Text(
              'Agregar un favorito',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
          ...p.favorites.map(
            (property) => ListTile(
              title: Text(property.title),
              subtitle: Text(property.district),
              onTap: () => Navigator.pop(ctx, property),
            ),
          ),
        ],
      ),
    );
    if (chosen != null) {
      await p.repository.addToCollection(
        widget.collectionId,
        p.user!.id,
        chosen.id!,
      );
      setState(_reload);
    }
  }
}

class SavedComparisonsScreen extends StatefulWidget {
  const SavedComparisonsScreen({super.key});
  @override
  State<SavedComparisonsScreen> createState() => _SavedComparisonsScreenState();
}

class _SavedComparisonsScreenState extends State<SavedComparisonsScreen> {
  late Future<List<Map<String, Object?>>> _items;
  @override
  void initState() {
    super.initState();
    final p = context.read<HouseProvider>();
    _items = p.repository.savedComparisons(p.user!.id);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Comparaciones guardadas')),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _items,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(child: Text('Aún no guardas comparaciones.'));
        }
        return ListView.separated(
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final item = snapshot.data![i];
            return ListTile(
              leading: const Icon(
                Icons.compare_arrows,
                color: AppColors.forest,
              ),
              title: Text(item['name'] as String),
              subtitle: Text(
                DateFormat(
                  'd MMM yyyy',
                  'es_PE',
                ).format(DateTime.parse(item['created_at'] as String)),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _open(item),
            );
          },
        );
      },
    ),
  );

  Future<void> _open(Map<String, Object?> item) async {
    final p = context.read<HouseProvider>();
    final properties = await p.repository.comparisonProperties(
      item['id'] as int,
      p.user!.id,
    );
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SizedBox(
        height: MediaQuery.sizeOf(context).height * .8,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              item['name'] as String,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            ...properties.map(
              (property) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PropertyCard(
                  property: property,
                  onTap: () {
                    Navigator.pop(context);
                    openProperty(context, property);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class VisitRequestsScreen extends StatefulWidget {
  const VisitRequestsScreen({super.key, required this.advertiser});
  final bool advertiser;
  @override
  State<VisitRequestsScreen> createState() => _VisitRequestsScreenState();
}

class _VisitRequestsScreenState extends State<VisitRequestsScreen> {
  late Future<List<Map<String, Object?>>> _requests;
  @override
  void initState() {
    super.initState();
    final p = context.read<HouseProvider>();
    _requests = p.repository.requestsFor(
      p.user!.id,
      advertiser: widget.advertiser,
    );
  }

  void _reload() => setState(() {
    final p = context.read<HouseProvider>();
    _requests = p.repository.requestsFor(
      p.user!.id,
      advertiser: widget.advertiser,
    );
  });
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.advertiser ? 'Solicitudes recibidas' : 'Solicitudes de visita',
      ),
    ),
    body: FutureBuilder<List<Map<String, Object?>>>(
      future: _requests,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.data!.isEmpty) {
          return const Center(child: Text('Todavía no hay solicitudes.'));
        }
        return ListView.separated(
          padding: const EdgeInsets.all(17),
          itemCount: snapshot.data!.length,
          separatorBuilder: (_, __) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            final row = snapshot.data![i];
            final status = row['status'] as String;
            final date =
                DateTime.tryParse(row['requested_at'] as String) ??
                DateTime.now();
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      row['title'] as String,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${row['district']} · ${DateFormat('d MMM yyyy, HH:mm', 'es_PE').format(date)}',
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${widget.advertiser ? 'Interesado' : 'Anunciante'}: ${row['contact_name']}  ·  ${row['contact_email']}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    if ((row['message'] as String).isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          '“${row['message']}”',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    const SizedBox(height: 7),
                    Chip(
                      label: Text(_status(status)),
                      visualDensity: VisualDensity.compact,
                      backgroundColor: status == 'accepted'
                          ? AppColors.sage
                          : const Color(0xFFF5F2EA),
                    ),
                    if (widget.advertiser && status == 'pending')
                      Row(
                        children: [
                          TextButton(
                            onPressed: () =>
                                _change(row['id'] as int, 'rejected'),
                            child: const Text('Rechazar'),
                          ),
                          const Spacer(),
                          FilledButton.tonal(
                            onPressed: () =>
                                _change(row['id'] as int, 'accepted'),
                            child: const Text('Aceptar'),
                          ),
                        ],
                      ),
                    if (widget.advertiser && status == 'accepted')
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              _change(row['id'] as int, 'completed'),
                          child: const Text('Marcar completada'),
                        ),
                      ),
                    if (!widget.advertiser && status == 'pending')
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () =>
                              _change(row['id'] as int, 'cancelled'),
                          child: const Text('Cancelar solicitud'),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );

  String _status(String value) => switch (value) {
    'pending' => 'Pendiente',
    'accepted' => 'Aceptada',
    'rejected' => 'Rechazada',
    'cancelled' => 'Cancelada',
    _ => 'Completada',
  };
  Future<void> _change(int id, String status) async {
    final p = context.read<HouseProvider>();
    await p.repository.updateRequestStatus(id, p.user!.id, status);
    _reload();
  }
}
