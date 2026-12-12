import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/motion_widgets.dart';
import 'explore_screen.dart';
import 'favorites_screen.dart';
import 'home_screen.dart';
import 'shopping_list_screen.dart';

/// Kerangka utama aplikasi dengan navigasi bawah bergaya "Warm Culinary Editorial".
///
/// Menjaga semua halaman tetap hidup agar posisi gulir dan data tidak hilang.
class MainShell extends StatefulWidget {
  const MainShell({super.key, this.initialIndex = 0});

  final int initialIndex;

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

  late int _index = widget.initialIndex.clamp(0, _pages.length - 1);

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final animDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 180);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          for (var i = 0; i < _pages.length; i++)
            IgnorePointer(
              ignoring: i != _index,
              child: ExcludeFocus(
                excluding: i != _index,
                child: AnimatedOpacity(
                  opacity: i == _index ? 1.0 : 0.0,
                  duration: animDuration,
                  curve: Curves.easeOutCubic,
                  child: AnimatedSlide(
                    offset:
                        i == _index ? Offset.zero : const Offset(0, 0.012),
                    duration: animDuration,
                    curve: Curves.easeOutCubic,
                    child: TickerMode(
                      enabled: i == _index,
                      child: _pages[i],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: c.card,
          border: Border(top: BorderSide(color: c.border, width: 1)),
          boxShadow: [
            BoxShadow(
              color: c.shadowColor,
              blurRadius: 16,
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
              onDestinationSelected: (value) {
                if (value == _index) return;
                HapticFeedback.selectionClick();
                setState(() => _index = value);
              },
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
                  icon: _AnimatedNavBadge(
                    count: favorites,
                    color: c.terracotta,
                    textColor: c.onTerracotta,
                    child: const Icon(Icons.favorite_border_rounded),
                  ),
                  selectedIcon: _AnimatedNavBadge(
                    count: favorites,
                    color: c.terracotta,
                    textColor: c.onTerracotta,
                    child: const Icon(Icons.favorite_rounded),
                  ),
                  label: 'Favorit',
                ),
                NavigationDestination(
                  icon: _AnimatedNavBadge(
                    count: pending,
                    color: c.olive,
                    textColor: c.onOlive,
                    child: const Icon(Icons.shopping_basket_outlined),
                  ),
                  selectedIcon: _AnimatedNavBadge(
                    count: pending,
                    color: c.olive,
                    textColor: c.onOlive,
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

class _AnimatedNavBadge extends StatelessWidget {
  const _AnimatedNavBadge({
    required this.count,
    required this.color,
    required this.textColor,
    required this.child,
  });

  final int count;
  final Color color;
  final Color textColor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Badge(
      backgroundColor: color,
      textColor: textColor,
      isLabelVisible: count > 0,
      label: RollingNumber(
        value: count,
        text: '$count',
      ),
      child: child,
    );
  }
}
