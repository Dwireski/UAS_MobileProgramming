import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial_header.dart';
import '../widgets/meal_image.dart';
import '../widgets/motion_widgets.dart';
import 'detail_screen.dart';
import 'shopping_list_screen.dart';

/// Halaman resep favorit bergaya "Warm Culinary Editorial".
/// Data tersimpan permanen di perangkat menggunakan SharedPreferences.
class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final MealApiService _service = MealApiService();
  final AppState _state = AppState.instance;
  String? _selectedCategory;

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<void> _addMealToShopping(Meal meal) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    Meal fullMeal = meal;
    if (fullMeal.ingredients.isEmpty) {
      try {
        fullMeal = await _service.fetchMealDetail(meal.id);
      } catch (e) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
        return;
      }
    }

    final added = await _state.addIngredientsFromMeal(fullMeal);
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          added == 0
              ? 'Semua bahan sudah ada di daftar belanja.'
              : '$added bahan ditambahkan ke daftar belanja.',
        ),
        action: SnackBarAction(
          label: 'Lihat',
          onPressed: () => navigator.push(
            MaterialPageRoute<void>(
              builder: (_) => const ShoppingListScreen(),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.culinary;

    return Scaffold(
      appBar: const EditorialHeader(subtitle: 'Favorit'),
      body: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final favorites = _state.favorites;
          if (favorites.isEmpty) return const _EmptyFavorites();

          final categories = favorites
              .map((m) => m.category)
              .whereType<String>()
              .toSet()
              .toList()
            ..sort();

          final activeCategory =
              categories.contains(_selectedCategory) ? _selectedCategory : null;

          final filtered = activeCategory == null
              ? favorites
              : favorites.where((m) => m.category == activeCategory).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Koleksi Favorit',
                      style:
                          theme.textTheme.headlineLarge?.copyWith(fontSize: 28),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${favorites.length} resep tersimpan',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: c.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (categories.isNotEmpty)
                SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      ChoiceChip(
                        label: Text('Semua (${favorites.length})'),
                        selected: activeCategory == null,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = null),
                      ),
                      for (final cat in categories) ...[
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: Text(cat),
                          selected: activeCategory == cat,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        ),
                      ],
                    ],
                  ),
                ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 14,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.66,
                  ),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final meal = filtered[index];
                    final heroTag = 'favorites-${meal.id}';
                    return StaggeredEntrance(
                      key: ValueKey(heroTag),
                      delay: Duration(milliseconds: 35 * (index % 8)),
                      child: _FavoriteCard(
                        meal: meal,
                        heroTag: heroTag,
                        onTap: () => openMealDetail(
                          context,
                          _service,
                          meal,
                          heroTag: heroTag,
                        ),
                        onToggleFavorite: () => _state.toggleFavorite(meal),
                        onAddShopping: () => _addMealToShopping(meal),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.meal,
    required this.heroTag,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onAddShopping,
  });

  final Meal meal;
  final String heroTag;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddShopping;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return PressableScale(
      child: Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.shadowColor,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: MealImage(url: meal.thumbnail),
                    ),
                    if (meal.area != null)
                      Positioned(
                        left: 8,
                        bottom: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: c.card.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            meal.area!,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: AnimatedFavoriteButton(
                        isFavorite: true,
                        onTap: onToggleFavorite,
                        padding: 6,
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 15,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (meal.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: c.oliveTint,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        meal.category!,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: c.olive,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 34),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        backgroundColor: c.surfaceLow,
                        foregroundColor: c.terracotta,
                        side: BorderSide(color: c.border),
                      ),
                      onPressed: onAddShopping,
                      icon: const Icon(Icons.add_shopping_cart_rounded,
                          size: 14),
                      label: const Text(
                        '+ Belanja Bahan',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}

class _EmptyFavorites extends StatelessWidget {
  const _EmptyFavorites();

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: c.blushTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite_border_rounded,
                size: 36,
                color: c.terracotta,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Belum ada resep favorit.\n'
              'Tekan ikon hati pada resep untuk menyimpannya.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
