import 'package:flutter/material.dart';

import '../services/meal_api_service.dart';
import '../state/app_state.dart';
import '../widgets/meal_grid.dart';
import 'detail_screen.dart';

/// Halaman resep favorit. Data tersimpan permanen di perangkat.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final MealApiService _service = MealApiService();
  final AppState _state = AppState.instance;

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resep Favorit')),
      body: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final favorites = _state.favorites;
          if (favorites.isEmpty) return const _EmptyFavorites();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Text(
                  '${favorites.length} resep tersimpan',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              Expanded(
                child: MealGrid(
                  meals: favorites,
                  onMealTap: (meal) => openMealDetail(context, _service, meal),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.favorite_border,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum ada resep favorit.\n'
              'Tekan ikon hati pada resep untuk menyimpannya.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
