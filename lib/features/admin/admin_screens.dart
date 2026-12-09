import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/property_card.dart';
import '../../domain/property.dart';
import '../../providers/house_provider.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<HouseProvider>();
    return FutureBuilder<List<int>>(
      future: Future.wait([
        p.repository.dashboardCount('users'),
        p.repository.dashboardCount('users', where: "role = 'buyer'"),
        p.repository.dashboardCount('users', where: "role = 'advertiser'"),
        p.repository.dashboardCount('properties'),
        p.repository.dashboardCount(
          'properties',
          where: "publication_status = 'published'",
        ),
        p.repository.dashboardCount(
          'properties',
          where: "publication_status = 'pending'",
        ),
        p.repository.dashboardCount('requests'),
        p.repository.dashboardCount(
          'property_reports',
          where: "status = 'open'",
        ),
      ]),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final v = snapshot.data!;
        return RefreshIndicator(
          onRefresh: p.refresh,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 105),
            children: [
              const Text(
                'Administración',
                style: TextStyle(fontSize: 25, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 5),
              const Text(
                'Supervisión del catálogo y la comunidad.',
                style: TextStyle(color: AppColors.muted, fontSize: 13),
              ),
              const SizedBox(height: 17),
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.72,
                children: [
                  _tile('Usuarios', v[0], Icons.people_alt_outlined),
                  _tile('Compradores', v[1], Icons.person_search_outlined),
                  _tile('Anunciantes', v[2], Icons.business_outlined),
                  _tile('Propiedades', v[3], Icons.home_work_outlined),
                  _tile('Publicadas', v[4], Icons.check_circle_outline),
                  _tile('Pendientes', v[5], Icons.pending_actions),
                  _tile('Solicitudes', v[6], Icons.event_note_outlined),
                  _tile('Reportes abiertos', v[7], Icons.flag_outlined),
                ],
              ),
              const SizedBox(height: 18),
              Container(
                height: 180,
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
                      'Estado del catálogo',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: BarChart(
                        BarChartData(
                          maxY: (v[3] + 2).toDouble(),
                          minY: 0,
                          gridData: const FlGridData(show: false),
                          borderData: FlBorderData(show: false),
                          titlesData: const FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            rightTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            topTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: false),
                            ),
                          ),
                          barGroups: [
                            _group(0, v[4], AppColors.leaf),
                            _group(1, v[5], const Color(0xFFC58E36)),
                            _group(2, v[7], AppColors.danger),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  BarChartGroupData _group(int x, int count, Color color) => BarChartGroupData(
    x: x,
    barRods: [
      BarChartRodData(
        toY: count.toDouble(),
        width: 35,
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    ],
  );
  Widget _tile(String label, int value, IconData icon) => Container(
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
        Icon(icon, size: 19, color: AppColors.forest),
        Text(
          '$value',
          style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.muted, fontSize: 10),
        ),
      ],
    ),
  );
}

class AdminPropertiesScreen extends StatefulWidget {
  const AdminPropertiesScreen({super.key});
  @override
  State<AdminPropertiesScreen> createState() => _AdminPropertiesScreenState();
}

class _AdminPropertiesScreenState extends State<AdminPropertiesScreen> {
  late Future<List<Property>> _properties;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final p = context.read<HouseProvider>();
    _properties = p.repository.allPropertiesForAdmin(p.user!.id);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Text(
          'Moderación de anuncios',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Property>>(
          future: _properties,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final list = snapshot.data!;
            return RefreshIndicator(
              onRefresh: () async {
                setState(_reload);
                await _properties;
              },
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 103),
                itemCount: list.length,
                separatorBuilder: (_, __) => const SizedBox(height: 13),
                itemBuilder: (context, i) {
                  final property = list[i];
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      PropertyCard(
                        property: property,
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: Text(property.title),
                            content: SingleChildScrollView(
                              child: Text(
                                '${property.description}\n\n${property.address}, ${property.district}\nCoordenadas: ${property.latitude}, ${property.longitude}\nImagen: ${property.imagePath ?? 'sin imagen'}',
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cerrar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.fromLTRB(12, 0, 10, 8),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            bottom: Radius.circular(15),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Estado: ${_status(property.publicationStatus)}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.muted,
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
                            Wrap(
                              alignment: WrapAlignment.end,
                              children: [
                                if (property.publicationStatus != 'published')
                                  TextButton(
                                    onPressed: () =>
                                        _review(property, 'approved'),
                                    child: const Text('Aprobar'),
                                  ),
                                if (property.publicationStatus != 'rejected')
                                  TextButton(
                                    onPressed: () => _reject(property),
                                    child: const Text(
                                      'Rechazar',
                                      style: TextStyle(color: AppColors.danger),
                                    ),
                                  ),
                                if (property.publicationStatus == 'published')
                                  TextButton(
                                    onPressed: () =>
                                        _review(property, 'hidden'),
                                    child: const Text('Ocultar'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            );
          },
        ),
      ),
    ],
  );

  String _status(String s) => switch (s) {
    'draft' => 'Borrador',
    'pending' => 'Pendiente',
    'published' => 'Publicada',
    'rejected' => 'Rechazada',
    _ => 'Oculta',
  };
  Future<void> _review(
    Property property,
    String action, {
    String note = '',
  }) async {
    await context.read<HouseProvider>().moderate(property, action, note: note);
    if (mounted) setState(_reload);
  }

  Future<void> _reject(Property property) async {
    final note = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Motivo del rechazo'),
        content: TextField(
          controller: note,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Describe qué se debe corregir',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Rechazar'),
          ),
        ],
      ),
    );
    if (accepted == true && note.text.trim().isNotEmpty) {
      await _review(property, 'rejected', note: note.text.trim());
    }
    note.dispose();
  }
}

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});
  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final _search = TextEditingController();
  String _roleFilter = 'all';
  late Future<List<Map<String, Object?>>> _users;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final p = context.read<HouseProvider>();
    _users = p.repository.usersForAdmin(p.user!.id);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Usuarios',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Buscar por nombre o correo',
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              initialValue: _roleFilter,
              decoration: const InputDecoration(
                labelText: 'Filtrar por perfil',
                isDense: true,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'all',
                  child: Text('Todos los perfiles'),
                ),
                DropdownMenuItem(value: 'buyer', child: Text('Comprador')),
                DropdownMenuItem(
                  value: 'advertiser',
                  child: Text('Anunciante'),
                ),
                DropdownMenuItem(value: 'admin', child: Text('Administrador')),
              ],
              onChanged: (value) =>
                  setState(() => _roleFilter = value ?? 'all'),
            ),
          ],
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Map<String, Object?>>>(
          future: _users,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final query = _search.text.toLowerCase();
            final users = snapshot.data!
                .where(
                  (u) =>
                      '${u['name']} ${u['email']}'.toLowerCase().contains(
                        query,
                      ) &&
                      (_roleFilter == 'all' || u['role'] == _roleFilter),
                )
                .toList();
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 100),
              itemCount: users.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, i) {
                final user = users[i];
                final p = context.read<HouseProvider>();
                final active = user['is_active'] == 1;
                final role = switch (user['role']) {
                  'admin' => 'Administrador',
                  'advertiser' => 'Anunciante',
                  _ => 'Comprador',
                };
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.sage,
                    child: Text(
                      (user['name'] as String).characters.first.toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.forest,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  title: Text(
                    user['name'] as String,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${user['email']} · $role\n${active ? 'Cuenta activa' : 'Cuenta desactivada'}',
                    style: const TextStyle(fontSize: 11),
                  ),
                  isThreeLine: true,
                  trailing: Switch(
                    value: active,
                    onChanged: user['id'] == p.user!.id
                        ? null
                        : (value) async {
                            await p.repository.setUserActive(
                              p.user!.id,
                              user['id'] as int,
                              value,
                            );
                            setState(_reload);
                          },
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );
}

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});
  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  late Future<List<Map<String, Object?>>> _reports;
  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    final p = context.read<HouseProvider>();
    _reports = p.repository.reportsForAdmin(p.user!.id);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(20, 18, 20, 12),
        child: Text(
          'Reportes',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
        ),
      ),
      Expanded(
        child: FutureBuilder<List<Map<String, Object?>>>(
          future: _reports,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.data!.isEmpty) {
              return const Center(child: Text('No hay reportes por ahora.'));
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(17, 0, 17, 100),
              itemCount: snapshot.data!.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final row = snapshot.data![i];
                final open = row['status'] == 'open';
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          row['title'] as String,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Motivo: ${row['reason']} · ${row['reporter_name']}',
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 7),
                        Text(
                          row['detail'] as String? ?? '',
                          style: const TextStyle(fontSize: 13),
                        ),
                        if (!open)
                          Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              'Resuelto: ${row['admin_note'] ?? row['status']}',
                              style: const TextStyle(
                                color: AppColors.muted,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        if (open)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => _resolve(row, 'dismissed'),
                                child: const Text('Descartar'),
                              ),
                              FilledButton.tonal(
                                onPressed: () => _resolve(row, 'resolved'),
                                child: const Text('Resolver'),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    ],
  );
  Future<void> _resolve(Map<String, Object?> row, String status) async {
    final p = context.read<HouseProvider>();
    await p.repository.resolveReport(
      p.user!.id,
      row['id'] as int,
      status,
      status == 'resolved'
          ? 'Revisado por administración'
          : 'Reporte descartado tras revisión.',
    );
    if (mounted) setState(_reload);
  }
}
