import 'dart:async';

import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial_header.dart';
import '../widgets/meal_grid.dart';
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
  final Set<String> _loadingShoppingIds = <String>{};
  final Set<String> _exitingIds = <String>{};
  String? _selectedCategory;

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  void _startUnfavorite(Meal meal) {
    if (_exitingIds.contains(meal.id)) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _state.toggleFavorite(meal);
      return;
    }
    setState(() => _exitingIds.add(meal.id));
  }

  void _completeUnfavorite(Meal meal) {
    if (!_exitingIds.remove(meal.id)) return;
    if (mounted) setState(() {});
    if (_state.isFavorite(meal.id)) {
      _state.toggleFavorite(meal);
    }
  }

  Future<void> _addMealToShopping(Meal meal) async {
    if (_loadingShoppingIds.contains(meal.id)) return;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    Meal fullMeal = meal;
    if (fullMeal.ingredients.isEmpty) {
      setState(() => _loadingShoppingIds.add(meal.id));
      try {
        fullMeal = await _service.fetchMealDetail(meal.id);
      } catch (e) {
        if (!mounted) return;
        messenger.showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
        return;
      } finally {
        if (mounted) {
          setState(() => _loadingShoppingIds.remove(meal.id));
        }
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
            EditorialPageRoute<void>(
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
          final Widget body;
          if (favorites.isEmpty) {
            body = const _EmptyFavorites(key: ValueKey('favorites-empty'));
          } else {
            final categories = favorites
                .map((m) => m.category)
                .whereType<String>()
                .toSet()
                .toList()
              ..sort();

            final activeCategory = categories.contains(_selectedCategory)
                ? _selectedCategory
                : null;

            final filtered = activeCategory == null
                ? favorites
                : favorites
                    .where((m) => m.category == activeCategory)
                    .toList();

            body = Column(
              key: const ValueKey('favorites-content'),
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                  child: Row(
                    children: [
                      RollingNumber(
                        value: favorites.length,
                        text: '${favorites.length}',
                        alignment: Alignment.centerLeft,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        ' resep tersimpan',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: c.textSecondary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                EditorialAnimatedSize(
                  child: categories.isEmpty
                      ? const SizedBox.shrink()
                      : SizedBox(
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
                ),
                Expanded(
                  child: EditorialSwitcher(
                    child: LayoutBuilder(
                      key: ValueKey<String>(activeCategory ?? '__all__'),
                      builder: (context, constraints) {
                        final width = constraints.maxWidth.isFinite
                            ? constraints.maxWidth
                            : MediaQuery.sizeOf(context).width;
                        final columns = responsiveMealColumns(width);
                        final extent = responsiveMealCardExtent(
                          context,
                          maxWidth: width,
                          columns: columns,
                          extraFooterHeight: 72,
                        );

                        return GridView.builder(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            mainAxisSpacing: 14,
                            crossAxisSpacing: 12,
                            mainAxisExtent: extent,
                          ),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            final meal = filtered[index];
                            final heroTag = 'favorites-${meal.id}';
                            final exiting = _exitingIds.contains(meal.id);
                            return _FavoriteExitTile(
                              key: ValueKey(heroTag),
                              exiting: exiting,
                              onExitComplete: () => _completeUnfavorite(meal),
                              child: _FavoriteCard(
                                meal: meal,
                                heroTag: heroTag,
                                isFavorite: !exiting,
                                isAddingShopping:
                                    _loadingShoppingIds.contains(meal.id),
                                onTap: () => openMealDetail(
                                  context,
                                  _service,
                                  meal,
                                  heroTag: heroTag,
                                ),
                                onToggleFavorite: () => _startUnfavorite(meal),
                                onAddShopping: () => _addMealToShopping(meal),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            );
          }

          return EditorialSwitcher(child: body);
        },
      ),
    );
  }
}

class _FavoriteExitTile extends StatefulWidget {
  const _FavoriteExitTile({
    super.key,
    required this.exiting,
    required this.onExitComplete,
    required this.child,
  });

  final bool exiting;
  final VoidCallback onExitComplete;
  final Widget child;

  @override
  State<_FavoriteExitTile> createState() => _FavoriteExitTileState();
}

class _FavoriteExitTileState extends State<_FavoriteExitTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;
  bool _completed = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInCubic,
    );
    _opacity = Tween<double>(begin: 1.0, end: 0.0).animate(curved);
    _scale = Tween<double>(begin: 1.0, end: 0.88).animate(curved);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed && !_completed) {
        _completed = true;
        widget.onExitComplete();
      }
    });
    if (widget.exiting) {
      _triggerExit();
    }
  }

  @override
  void didUpdateWidget(covariant _FavoriteExitTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.exiting && !oldWidget.exiting) {
      _triggerExit();
    } else if (!widget.exiting && oldWidget.exiting) {
      _completed = false;
      _controller.reset();
    }
  }

  void _triggerExit() {
    if (MediaQuery.disableAnimationsOf(context)) {
      if (!_completed) {
        _completed = true;
        scheduleMicrotask(widget.onExitComplete);
      }
      return;
    }
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    if (widget.exiting && !_completed) {
      _completed = true;
      scheduleMicrotask(widget.onExitComplete);
    }
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: widget.exiting,
      child: FadeTransition(
        opacity: _opacity,
        child: ScaleTransition(
          scale: _scale,
          child: widget.child,
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    required this.meal,
    required this.heroTag,
    required this.isFavorite,
    required this.isAddingShopping,
    required this.onTap,
    required this.onToggleFavorite,
    required this.onAddShopping,
  });

  final Meal meal;
  final String heroTag;
  final bool isFavorite;
  final bool isAddingShopping;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;
  final VoidCallback onAddShopping;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return PressableScale(
      child: Material(
        color: c.card,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: c.border),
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
                    MealHero(
                      tag: heroTag,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(16),
                      ),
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
                            color: Colors.black.withValues(alpha: 0.72),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            meal.area!,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: AnimatedFavoriteButton(
                        isFavorite: isFavorite,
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
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: c.onOliveTint,
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 44),
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          backgroundColor: c.surfaceLow,
                          foregroundColor: c.terracotta,
                          side: BorderSide(color: c.border),
                        ),
                        onPressed: isAddingShopping ? null : onAddShopping,
                        icon: isAddingShopping
                            ? SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: c.terracotta,
                                ),
                              )
                            : const Icon(
                                Icons.add_shopping_cart_rounded,
                                size: 15,
                              ),
                        label: Text(
                          isAddingShopping ? 'Memuat...' : '+ Belanja Bahan',
                          style: const TextStyle(fontSize: 12),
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
  const _EmptyFavorites({super.key});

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
