import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'features/admin/admin_screens.dart';
import 'features/advertiser/advertiser_screens.dart';
import 'features/auth/login_screen.dart';
import 'features/buyer/buyer_screens.dart';
import 'features/shared/account_screens.dart';
import 'providers/house_provider.dart';

class HouseFinderApp extends StatelessWidget {
  const HouseFinderApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'HouseFinder',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    locale: const Locale('es', 'PE'),
    home: const _HouseRoot(),
  );
}

class _HouseRoot extends StatelessWidget {
  const _HouseRoot();
  @override
  Widget build(BuildContext context) => Consumer<HouseProvider>(
    builder: (context, provider, _) => AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: provider.user == null
          ? const LoginScreen(key: ValueKey('login'))
          : const _RoleShell(key: ValueKey('shell')),
    ),
  );
}

class _RoleShell extends StatelessWidget {
  const _RoleShell({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<HouseProvider>();
    final List<Widget> screens;
    final List<NavigationDestination> destinations;
    if (p.isBuyer) {
      screens = const [
        BuyerHomeScreen(),
        ExploreScreen(),
        MapScreen(),
        FavoritesScreen(),
        ProfileScreen(),
      ];
      destinations = const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Inicio',
        ),
        NavigationDestination(icon: Icon(Icons.search), label: 'Explorar'),
        NavigationDestination(icon: Icon(Icons.map_outlined), label: 'Mapa'),
        NavigationDestination(
          icon: Icon(Icons.favorite_border),
          selectedIcon: Icon(Icons.favorite),
          label: 'Favoritos',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ];
    } else if (p.isAdvertiser) {
      screens = const [
        AdvertiserDashboardScreen(),
        MyPropertiesScreen(),
        PropertyFormScreen(),
        VisitRequestsScreen(advertiser: true),
        ProfileScreen(),
      ];
      destinations = const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Panel',
        ),
        NavigationDestination(
          icon: Icon(Icons.apartment_outlined),
          selectedIcon: Icon(Icons.apartment),
          label: 'Inmuebles',
        ),
        NavigationDestination(
          icon: Icon(Icons.add_circle_outline),
          selectedIcon: Icon(Icons.add_circle),
          label: 'Publicar',
        ),
        NavigationDestination(
          icon: Icon(Icons.event_note_outlined),
          selectedIcon: Icon(Icons.event_note),
          label: 'Solicitudes',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ];
    } else {
      screens = const [
        AdminDashboardScreen(),
        AdminPropertiesScreen(),
        AdminUsersScreen(),
        AdminReportsScreen(),
        ProfileScreen(),
      ];
      destinations = const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Panel',
        ),
        NavigationDestination(
          icon: Icon(Icons.fact_check_outlined),
          selectedIcon: Icon(Icons.fact_check),
          label: 'Anuncios',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline),
          selectedIcon: Icon(Icons.people),
          label: 'Usuarios',
        ),
        NavigationDestination(
          icon: Icon(Icons.flag_outlined),
          selectedIcon: Icon(Icons.flag),
          label: 'Reportes',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Perfil',
        ),
      ];
    }
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: p.tabIndex.clamp(0, screens.length - 1),
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: p.tabIndex.clamp(0, destinations.length - 1),
        onDestinationSelected: p.setTab,
        destinations: destinations,
      ),
    );
  }
}
