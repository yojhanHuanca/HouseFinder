import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/services/cloud_property_service.dart';
import '../../core/services/nominatim_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/property_card.dart';
import '../../core/widgets/property_image.dart';
import '../../domain/property.dart';
import '../../providers/house_provider.dart';
import '../buyer/buyer_screens.dart';

class AdvertiserDashboardScreen extends StatelessWidget {
  const AdvertiserDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<HouseProvider>();
    final repo = p.repository;
    final userId = p.user!.id;
    return FutureBuilder<List<int>>(
      future: Future.wait([
        repo.dashboardCount(
          'properties',
          where: 'owner_id = ?',
          args: [userId],
        ),
        repo.dashboardCount(
          'properties',
          where: "owner_id = ? AND publication_status = 'published'",
          args: [userId],
        ),
        repo.dashboardCount(
          'properties',
          where: "owner_id = ? AND publication_status = 'pending'",
          args: [userId],
        ),
        repo.dashboardCount(
          'properties',
          where: "owner_id = ? AND publication_status = 'rejected'",
          args: [userId],
        ),
        repo.dashboardCount(
          'requests',
          where: 'advertiser_id = ?',
          args: [userId],
        ),
        repo.dashboardCount(
          'property_views',
          where:
              'property_id IN (SELECT id FROM properties WHERE owner_id = ?)',
          args: [userId],
        ),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final values = snapshot.data!;
        return RefreshIndicator(
          onRefresh: p.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 21, 20, 106),
            children: [
              const Text(
                'Panel del anunciante',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              const Text(
                'Un vistazo claro al estado de tus publicaciones.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 13),
              _CloudSyncStatus(ready: CloudPropertyService.isReady),
              const SizedBox(height: 17),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.52,
                children: [
                  _stat(
                    'Mis inmuebles',
                    values[0],
                    Icons.apartment_rounded,
                    AppColors.forest,
                  ),
                  _stat(
                    'Publicados',
                    values[1],
                    Icons.check_circle_outline,
                    AppColors.leaf,
                  ),
                  _stat(
                    'Pendientes',
                    values[2],
                    Icons.hourglass_top_rounded,
                    const Color(0xFFAE7622),
                  ),
                  _stat(
                    'Rechazados',
                    values[3],
                    Icons.info_outline,
                    AppColors.danger,
                  ),
                  _stat(
                    'Solicitudes',
                    values[4],
                    Icons.event_note_outlined,
                    AppColors.forest,
                  ),
                  _stat(
                    'Vistas registradas',
                    values[5],
                    Icons.visibility_outlined,
                    AppColors.leaf,
                  ),
                ],
              ),
              const SizedBox(height: 19),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Actividad de visitas',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Cada vista se registra al abrir el detalle.',
                      style: TextStyle(color: AppColors.muted, fontSize: 11),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 130,
                      child: FutureBuilder<List<Map<String, Object?>>>(
                        future: repo.viewsByOwner(userId),
                        builder: (context, views) {
                          final rows = views.data ?? const [];
                          final maxViews = rows
                              .map((e) => e['views'] as int)
                              .fold<int>(0, (a, b) => a > b ? a : b);
                          return BarChart(
                            BarChartData(
                              maxY: rows.isEmpty
                                  ? 2
                                  : (maxViews + 1).toDouble(),
                              titlesData: FlTitlesData(
                                leftTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                topTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                rightTitles: const AxisTitles(
                                  sideTitles: SideTitles(showTitles: false),
                                ),
                                bottomTitles: AxisTitles(
                                  sideTitles: SideTitles(
                                    showTitles: true,
                                    reservedSize: 25,
                                    getTitlesWidget: (value, meta) {
                                      final index = value.toInt();
                                      if (index >= rows.length) {
                                        return const SizedBox.shrink();
                                      }
                                      final title =
                                          rows[index]['title'] as String;
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 5),
                                        child: Text(
                                          title.length > 8
                                              ? '${title.substring(0, 8)}…'
                                              : title,
                                          style: const TextStyle(fontSize: 8),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                              borderData: FlBorderData(show: false),
                              gridData: const FlGridData(show: false),
                              barGroups: rows
                                  .asMap()
                                  .entries
                                  .map(
                                    (entry) => BarChartGroupData(
                                      x: entry.key,
                                      barRods: [
                                        BarChartRodData(
                                          toY: (entry.value['views'] as int)
                                              .toDouble(),
                                          color: AppColors.leaf,
                                          width: 17,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                  .toList(),
                              barTouchData: BarTouchData(enabled: true),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () => p.setTab(2),
                icon: const Icon(Icons.add_home_work_outlined),
                label: const Text('Publicar una propiedad'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _stat(String label, int value, IconData icon, Color color) =>
      Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(icon, color: color, size: 20),
            Text(
              '$value',
              style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppColors.muted),
            ),
          ],
        ),
      );
}

class _CloudSyncStatus extends StatelessWidget {
  const _CloudSyncStatus({required this.ready});

  final bool ready;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
    decoration: BoxDecoration(
      color: ready ? AppColors.sage : const Color(0xFFFFE6B5),
      borderRadius: BorderRadius.circular(13),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          ready ? Icons.cloud_done_outlined : Icons.cloud_off_outlined,
          size: 20,
          color: ready ? AppColors.forest : const Color(0xFF8A5B16),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                ready
                    ? 'Supabase conectado · PostgreSQL en la nube'
                    : 'Supabase sin configurar · modo local',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: ready ? AppColors.forest : const Color(0xFF704A13),
                ),
              ),
              const SizedBox(height: 3),
              Text(
                ready
                    ? '${CloudPropertyService.lastResultCount} filas · ${CloudPropertyService.lastOperation}'
                    : (CloudPropertyService.initializationError ??
                          'Los anuncios de muestra permanecen en el dispositivo.'),
                style: TextStyle(
                  fontSize: 10,
                  color: ready ? AppColors.forest : const Color(0xFF704A13),
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class MyPropertiesScreen extends StatelessWidget {
  const MyPropertiesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<HouseProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Mis propiedades',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 10),
              _CloudSyncStatus(ready: CloudPropertyService.isReady),
            ],
          ),
        ),
        Expanded(
          child: p.ownProperties.isEmpty
              ? const Center(child: Text('Aún no has publicado inmuebles.'))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 105),
                  itemCount: p.ownProperties.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final property = p.ownProperties[i];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PropertyCard(
                          property: property,
                          onTap: () => openProperty(context, property),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.vertical(
                              bottom: Radius.circular(15),
                            ),
                          ),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Publicación: ${_pubStatus(property.publicationStatus)} · ${_commercial(property.commercialStatus)}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Editar',
                                    onPressed: () => Navigator.push(
                                      context,
                                      MaterialPageRoute<void>(
                                        builder: (_) => PropertyFormScreen(
                                          property: property,
                                        ),
                                      ),
                                    ),
                                    icon: const Icon(
                                      Icons.edit_outlined,
                                      size: 19,
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    tooltip: 'Estado comercial',
                                    onSelected: (status) async {
                                      await p.repository.updateCommercialStatus(
                                        p.user!.id,
                                        property.id!,
                                        status,
                                      );
                                      await p.refresh();
                                    },
                                    itemBuilder: (_) => const [
                                      PopupMenuItem(
                                        value: 'available',
                                        child: Text('Disponible'),
                                      ),
                                      PopupMenuItem(
                                        value: 'reserved',
                                        child: Text('Reservada'),
                                      ),
                                      PopupMenuItem(
                                        value: 'sold',
                                        child: Text('Vendida'),
                                      ),
                                      PopupMenuItem(
                                        value: 'rented',
                                        child: Text('Alquilada'),
                                      ),
                                    ],
                                    icon: const Icon(
                                      Icons.sell_outlined,
                                      size: 19,
                                    ),
                                  ),
                                  if (property.publicationStatus == 'draft' ||
                                      property.publicationStatus == 'rejected')
                                    IconButton(
                                      tooltip: 'Enviar a revisión',
                                      onPressed: () =>
                                          _submit(context, p, property),
                                      icon: const Icon(
                                        Icons.send_outlined,
                                        size: 19,
                                        color: AppColors.forest,
                                      ),
                                    ),
                                  IconButton(
                                    tooltip: 'Eliminar',
                                    onPressed: () =>
                                        _delete(context, p, property),
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      size: 19,
                                      color: AppColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Row(
                                  children: [
                                    Icon(
                                      property.cloudId == null
                                          ? Icons.cloud_off_outlined
                                          : Icons.cloud_done_outlined,
                                      size: 13,
                                      color: property.cloudId == null
                                          ? AppColors.muted
                                          : AppColors.leaf,
                                    ),
                                    const SizedBox(width: 4),
                                    Expanded(
                                      child: Text(
                                        property.cloudId == null
                                            ? 'Pendiente de enviar a Supabase'
                                            : 'Registro Supabase · ${property.cloudId}',
                                        style: const TextStyle(
                                          fontSize: 9,
                                          color: AppColors.muted,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (property.rejectionReason?.isNotEmpty == true)
                          Text(
                            'Motivo: ${property.rejectionReason}',
                            style: const TextStyle(
                              color: AppColors.danger,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    );
                  },
                ),
        ),
      ],
    );
  }

  static String _pubStatus(String s) => switch (s) {
    'draft' => 'Borrador',
    'pending' => 'Pendiente de revisión',
    'published' => 'Publicada',
    'rejected' => 'Rechazada',
    _ => 'Oculta',
  };
  static String _commercial(String s) => switch (s) {
    'available' => 'Disponible',
    'reserved' => 'Reservada',
    'sold' => 'Vendida',
    _ => 'Alquilada',
  };

  Future<void> _delete(
    BuildContext context,
    HouseProvider p,
    Property property,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar publicación'),
        content: Text(
          '¿Eliminar “${property.title}”? Esta acción también retira sus datos relacionados.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await p.deleteProperty(property.id!);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Publicación eliminada.')));
      }
    }
  }

  Future<void> _submit(
    BuildContext context,
    HouseProvider p,
    Property property,
  ) async {
    try {
      await p.repository.submitForReview(property.id!, p.user!.id);
      await p.refresh();
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Enviada a revisión.')));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    }
  }
}

class PropertyFormScreen extends StatefulWidget {
  const PropertyFormScreen({super.key, this.property});
  final Property? property;
  @override
  State<PropertyFormScreen> createState() => _PropertyFormScreenState();
}

class _PropertyFormScreenState extends State<PropertyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title,
      _description,
      _price,
      _district,
      _address,
      _lat,
      _lon,
      _bedrooms,
      _bathrooms,
      _parking,
      _built,
      _total,
      _age;
  String _type = 'Departamento';
  String _operation = 'Venta';
  List<String> _imagePaths = [];
  bool _saving = false;
  bool _geocoding = false;
  String _geocodeStatus = 'Lista para buscar direcciones';
  final _picker = ImagePicker();

  Color get _geocodeStatusColor {
    if (_geocodeStatus.startsWith('API Nominatim respondió')) {
      return AppColors.leaf;
    }
    if (_geocodeStatus.startsWith('Ubicación recuperada del caché')) {
      return AppColors.locator;
    }
    if (_geocodeStatus.startsWith('No se pudo')) return AppColors.danger;
    return AppColors.muted;
  }

  @override
  void initState() {
    super.initState();
    final p = widget.property;
    _title = TextEditingController(text: p?.title ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _price = TextEditingController(text: p?.price.toStringAsFixed(0) ?? '');
    _district = TextEditingController(text: p?.district ?? 'Miraflores');
    _address = TextEditingController(text: p?.address ?? '');
    _lat = TextEditingController(text: p?.latitude.toString() ?? '-12.119');
    _lon = TextEditingController(text: p?.longitude.toString() ?? '-77.029');
    _bedrooms = TextEditingController(text: p?.bedrooms.toString() ?? '2');
    _bathrooms = TextEditingController(text: p?.bathrooms.toString() ?? '1');
    _parking = TextEditingController(text: p?.parking.toString() ?? '0');
    _built = TextEditingController(
      text: p?.builtArea.toStringAsFixed(0) ?? '70',
    );
    _total = TextEditingController(
      text: p?.totalArea.toStringAsFixed(0) ?? '75',
    );
    _age = TextEditingController(text: p?.ageYears.toString() ?? '0');
    _type = p?.type ?? 'Departamento';
    _operation = p?.operation ?? 'Venta';
    _imagePaths = p?.imagePath == null ? [] : [p!.imagePath!];
  }

  @override
  void dispose() {
    for (final c in [
      _title,
      _description,
      _price,
      _district,
      _address,
      _lat,
      _lon,
      _bedrooms,
      _bathrooms,
      _parking,
      _built,
      _total,
      _age,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.property == null ? 'Publicar inmueble' : 'Editar inmueble',
      ),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(19, 8, 19, 30),
        children: [
          const Text(
            'Información principal',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 13),
          _field(_title, 'Título del anuncio', required: true),
          const SizedBox(height: 11),
          _field(_description, 'Descripción', required: true, lines: 4),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Tipo de inmueble'),
            items: const [
              'Departamento',
              'Casa',
              'Terreno',
              'Local comercial',
            ].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (v) => setState(() => _type = v ?? _type),
          ),
          const SizedBox(height: 11),
          DropdownButtonFormField<String>(
            initialValue: _operation,
            decoration: const InputDecoration(labelText: 'Operación'),
            items: const [
              'Venta',
              'Alquiler',
            ].map((x) => DropdownMenuItem(value: x, child: Text(x))).toList(),
            onChanged: (v) => setState(() => _operation = v ?? _operation),
          ),
          const SizedBox(height: 11),
          _field(_price, 'Precio en soles', required: true, number: true),
          const SizedBox(height: 22),
          const Text(
            'Ubicación',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 13),
          _field(_district, 'Distrito', required: true),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(child: _field(_address, 'Dirección', required: true)),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: _geocoding ? null : _geocode,
                icon: _geocoding
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.location_searching),
                tooltip: 'Buscar coordenadas con Nominatim',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.forest.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.forest.withValues(alpha: 0.14),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.public, size: 18, color: AppColors.forest),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'API de ubicaciones: Nominatim · OpenStreetMap',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _geocodeStatus,
                        style: TextStyle(
                          fontSize: 11,
                          color: _geocodeStatusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: _field(_lat, 'Latitud', required: true, number: true),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _field(_lon, 'Longitud', required: true, number: true),
              ),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Características',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(child: _field(_bedrooms, 'Dormitorios', number: true)),
              const SizedBox(width: 10),
              Expanded(child: _field(_bathrooms, 'Baños', number: true)),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(child: _field(_parking, 'Cocheras', number: true)),
              const SizedBox(width: 10),
              Expanded(child: _field(_age, 'Antigüedad (años)', number: true)),
            ],
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(
                child: _field(_built, 'Área construida (m²)', number: true),
              ),
              const SizedBox(width: 10),
              Expanded(child: _field(_total, 'Área total (m²)', number: true)),
            ],
          ),
          const SizedBox(height: 22),
          const Text(
            'Fotografía principal',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
          ),
          const SizedBox(height: 11),
          InkWell(
            onTap: _chooseImage,
            borderRadius: BorderRadius.circular(17),
            child: Container(
              height: 155,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: AppColors.border),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  PropertyImage(
                    path: _imagePaths.isEmpty ? null : _imagePaths.first,
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Container(
                      height: 39,
                      color: Colors.black45,
                      alignment: Alignment.center,
                      child: const Text(
                        'Agregar fotos desde galería o cámara',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_imagePaths.isNotEmpty)
            SizedBox(
              height: 82,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(top: 9),
                itemCount: _imagePaths.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) => Stack(
                  children: [
                    GestureDetector(
                      onTap: () => setState(() {
                        final image = _imagePaths.removeAt(i);
                        _imagePaths.insert(0, image);
                      }),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(11),
                        child: SizedBox(
                          width: 76,
                          height: 72,
                          child: PropertyImage(path: _imagePaths[i]),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 2,
                      top: 2,
                      child: GestureDetector(
                        onTap: () => setState(() => _imagePaths.removeAt(i)),
                        child: const CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.white,
                          child: Icon(
                            Icons.close,
                            size: 13,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 7),
          Text(
            '${_imagePaths.length} foto(s) · La primera será la imagen principal. Los archivos se guardan como rutas locales.',
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 52,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      widget.property == null
                          ? 'Guardar y enviar a revisión'
                          : 'Guardar cambios',
                    ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    TextEditingController c,
    String label, {
    bool required = false,
    bool number = false,
    int lines = 1,
  }) => TextFormField(
    controller: c,
    keyboardType: number
        ? const TextInputType.numberWithOptions(decimal: true)
        : TextInputType.text,
    maxLines: lines,
    validator: (v) {
      if (required && (v == null || v.trim().isEmpty)) {
        return 'Este campo es obligatorio';
      }
      if (number &&
          v?.trim().isNotEmpty == true &&
          double.tryParse(v!) == null) {
        return 'Ingresa un número válido';
      }
      if (label == 'Precio en soles' && (double.tryParse(v ?? '') ?? 0) <= 0) {
        return 'El precio debe ser mayor que cero';
      }
      if ((label.startsWith('Latitud') &&
              ((double.tryParse(v ?? '') ?? 100) < -90 ||
                  (double.tryParse(v ?? '') ?? 100) > 90)) ||
          (label.startsWith('Longitud') &&
              ((double.tryParse(v ?? '') ?? 200) < -180 ||
                  (double.tryParse(v ?? '') ?? 200) > 180))) {
        return 'Coordenada fuera de rango';
      }
      return null;
    },
    decoration: InputDecoration(labelText: label),
  );

  Future<void> _chooseImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir varias de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Tomar una foto'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    if (source == ImageSource.gallery) {
      final files = await _picker.pickMultiImage(
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (files.isNotEmpty) {
        setState(() => _imagePaths = files.map((file) => file.path).toList());
      }
    } else {
      final file = await _picker.pickImage(
        source: source,
        imageQuality: 82,
        maxWidth: 1800,
      );
      if (file != null) setState(() => _imagePaths = [file.path]);
    }
  }

  Future<void> _geocode() async {
    final query = '${_address.text}, ${_district.text}, Lima, Peru';
    if (_address.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Escribe una dirección para buscar.')),
      );
      return;
    }
    setState(() {
      _geocoding = true;
      _geocodeStatus = 'Consultando la API de Nominatim…';
    });
    try {
      final result = await context.read<HouseProvider>().geocoder.search(query);
      if (result.isEmpty) {
        throw StateError(
          'No encontramos esa dirección. Puedes ingresar las coordenadas manualmente.',
        );
      }
      if (!mounted) return;
      final selected = result.length == 1
          ? result.first
          : await showModalBottomSheet<dynamic>(
              context: context,
              showDragHandle: true,
              builder: (ctx) => ListView(
                padding: const EdgeInsets.all(14),
                children: result
                    .map(
                      (r) => ListTile(
                        title: Text(
                          r.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.pop(ctx, r),
                      ),
                    )
                    .toList(),
              ),
            );
      if (selected is GeoResult) {
        setState(() {
          _lat.text = selected.latitude.toStringAsFixed(6);
          _lon.text = selected.longitude.toStringAsFixed(6);
          _address.text = selected.name.split(',').take(2).join(',');
          _geocodeStatus = selected.fromCache
              ? 'Ubicación recuperada del caché local de Nominatim'
              : 'API Nominatim respondió con coordenadas';
        });
      } else if (mounted) {
        setState(() => _geocodeStatus = 'Búsqueda cancelada');
      }
    } catch (e) {
      if (mounted) {
        setState(() => _geocodeStatus = 'No se pudo consultar Nominatim');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceFirst('Bad state: ', ''))),
        );
      }
    } finally {
      if (mounted) setState(() => _geocoding = false);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_imagePaths.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una fotografía principal antes de enviar.'),
        ),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      final p = context.read<HouseProvider>();
      final old = widget.property;
      final property = Property(
        id: old?.id,
        ownerId: p.user!.id,
        title: _title.text.trim(),
        description: _description.text.trim(),
        type: _type,
        operation: _operation,
        price: double.parse(_price.text),
        district: _district.text.trim(),
        address: _address.text.trim(),
        latitude: double.parse(_lat.text),
        longitude: double.parse(_lon.text),
        bedrooms: int.tryParse(_bedrooms.text) ?? 0,
        bathrooms: int.tryParse(_bathrooms.text) ?? 0,
        parking: int.tryParse(_parking.text) ?? 0,
        builtArea: double.tryParse(_built.text) ?? 0,
        totalArea: double.tryParse(_total.text) ?? 0,
        ageYears: int.tryParse(_age.text) ?? 0,
        publicationStatus: 'pending',
        commercialStatus: old?.commercialStatus ?? 'available',
        isDemo: false,
        imagePath: _imagePaths.first,
      );
      await p.savePropertyImages(property, _imagePaths);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            CloudPropertyService.isReady
                ? 'Guardada en Supabase y enviada a moderación.'
                : 'Guardada en modo local. Configura Supabase para usar la nube.',
          ),
        ),
      );
      _formKey.currentState!.reset();
      _title.clear();
      _description.clear();
      _price.clear();
      _address.clear();
      _imagePaths = [];
      await p.refresh();
      if (mounted) p.setTab(1);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('No se pudo guardar: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
