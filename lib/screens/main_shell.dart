import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'shopping_list_screen.dart';

/// Kerangka utama aplikasi dengan navigasi bawah bergaya "Warm Culinary Editorial".
///
/// Memakai [IndexedStack] sehingga posisi gulir dan data yang sudah dimuat
/// tetap terjaga saat pengguna berpindah tab.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final AppState _state = AppState.instance;
  final List<Widget> _pages = const [
    HomeScreen(),
    ExploreScreen(),
    FavoritesScreen(),
    ShoppingListScreen(),
  ];

  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.border, width: 1)),
          boxShadow: [
            BoxShadow(
              color: c.shadowColor,
              blurRadius: 18,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: ListenableBuilder(
          listenable: _state,
          builder: (context, _) {
            final favorites = _state.favorites.length;
            final pending = _state.pendingCount;
            return NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Beranda',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore_rounded),
                  label: 'Jelajah',
                ),
                NavigationDestination(
                  icon: Badge(
                    backgroundColor: c.terracotta,
                    textColor: Colors.white,
                    label: Text('$favorites'),
                    isLabelVisible: favorites > 0,
                    child: const Icon(Icons.favorite_border_rounded),
                  ),
                  selectedIcon: Badge(
                    backgroundColor: c.terracotta,
                    textColor: Colors.white,
                    label: Text('$favorites'),
                    isLabelVisible: favorites > 0,
                    child: const Icon(Icons.favorite_rounded),
                  ),
                  label: 'Favorit',
                ),
                NavigationDestination(
                  icon: Badge(
                    backgroundColor: c.olive,
                    textColor: Colors.white,
                    label: Text('$pending'),
                    isLabelVisible: pending > 0,
                    child: const Icon(Icons.shopping_basket_outlined),
                  ),
                  selectedIcon: Badge(
                    backgroundColor: c.olive,
                    textColor: Colors.white,
                    label: Text('$pending'),
                    isLabelVisible: pending > 0,
                    child: const Icon(Icons.shopping_basket_rounded),
                  ),
                  label: 'Belanja',
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
