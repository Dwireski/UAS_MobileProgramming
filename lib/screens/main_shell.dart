import 'package:flutter/material.dart';

import '../state/app_state.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'shopping_list_screen.dart';

/// Kerangka utama aplikasi dengan navigasi bawah ke empat halaman.
///
/// Halaman memakai [IndexedStack] sehingga posisi gulir dan data yang sudah
/// dimuat tetap terjaga saat pengguna berpindah tab.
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
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: ListenableBuilder(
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
                selectedIcon: Icon(Icons.home),
                label: 'Beranda',
              ),
              const NavigationDestination(
                icon: Icon(Icons.public_outlined),
                selectedIcon: Icon(Icons.public),
                label: 'Jelajah',
              ),
              NavigationDestination(
                icon: Badge(
                  label: Text('$favorites'),
                  isLabelVisible: favorites > 0,
                  child: const Icon(Icons.favorite_border),
                ),
                selectedIcon: Badge(
                  label: Text('$favorites'),
                  isLabelVisible: favorites > 0,
                  child: const Icon(Icons.favorite),
                ),
                label: 'Favorit',
              ),
              NavigationDestination(
                icon: Badge(
                  label: Text('$pending'),
                  isLabelVisible: pending > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
                selectedIcon: Badge(
                  label: Text('$pending'),
                  isLabelVisible: pending > 0,
                  child: const Icon(Icons.shopping_cart),
                ),
                label: 'Belanja',
              ),
            ],
          );
        },
      ),
    );
  }
}
