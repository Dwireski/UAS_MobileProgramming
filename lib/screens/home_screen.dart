import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../models/meal_category.dart';
import '../services/meal_api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/meal_time.dart';
import '../widgets/editorial_header.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_card.dart';
import '../widgets/meal_image.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/timer_banner.dart';
import 'detail_screen.dart';

/// Halaman utama bertema "Warm Culinary Editorial":
/// pencarian, banner timer, saran waktu makan, filter kategori, resep unggulan,
/// dan grid daftar resep dari TheMealDB API.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const String _defaultCategory = 'Chicken';

  final MealApiService _service = MealApiService();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<MealCategory>> _categoriesFuture;
  late Future<List<Meal>> _mealsFuture;

  String? _selectedCategory = _defaultCategory;
  String _activeQuery = '';

  @override
  void initState() {
    super.initState();
    _categoriesFuture = _service.fetchCategories();
    _mealsFuture = _service.fetchMealsByCategory(_defaultCategory);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _service.dispose();
    super.dispose();
  }

  Future<List<Meal>> _loadMeals() {
    final category = _selectedCategory;
    if (category != null) return _service.fetchMealsByCategory(category);
    return _service.searchMeals(_activeQuery);
  }

  void _selectCategory(String category) {
    _searchController.clear();
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedCategory = category;
      _activeQuery = '';
      _mealsFuture = _loadMeals();
    });
  }

  void _submitSearch(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _selectedCategory = null;
      _activeQuery = query;
      _mealsFuture = _loadMeals();
    });
  }

  void _reload() {
    setState(() {
      _categoriesFuture = _service.fetchCategories();
      _mealsFuture = _loadMeals();
    });
  }

  Future<void> _refresh() async {
    setState(() {
      _mealsFuture = _loadMeals();
    });
    try {
      await _mealsFuture;
    } catch (_) {
      // Kesalahan ditampilkan oleh FutureBuilder.
    }
  }

  void _openDetail(Meal meal, {String? heroTag}) {
    openMealDetail(context, _service, meal, heroTag: heroTag);
  }

  void _openRandom() {
    Navigator.of(context).push(
      EditorialPageRoute<void>(
        builder: (_) => DetailScreen(
          title: 'Resep Acak',
          loader: _service.fetchRandomMeal,
        ),
      ),
    );
  }

  String _messageFrom(Object? error) {
    if (error is ApiException) return error.message;
    return 'Terjadi kesalahan yang tidak terduga.';
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Scaffold(
      appBar: EditorialHeader(
        subtitle: 'Beranda',
        onRandomTap: _openRandom,
      ),
      body: RefreshIndicator(
        color: c.terracotta,
        onRefresh: _refresh,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildSearchBar()),
            const SliverToBoxAdapter(child: TimerBanner()),
            SliverToBoxAdapter(child: _buildSuggestionCard()),
            SliverToBoxAdapter(child: _buildCategorySection()),
            ..._buildMealSlivers(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    final c = context.culinary;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
      child: Container(
        decoration: BoxDecoration(
          color: c.surfaceLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.shadowColor,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: TextField(
          controller: _searchController,
          textInputAction: TextInputAction.search,
          onSubmitted: _submitSearch,
          decoration: InputDecoration(
            hintText: 'Cari resep, misalnya pasta',
            hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
            prefixIcon: Icon(Icons.search_rounded, color: c.terracotta),
            suffixIcon: _activeQuery.isNotEmpty
                ? IconButton(
                    tooltip: 'Hapus pencarian',
                    icon: Icon(Icons.close_rounded, color: c.textMuted),
                    onPressed: () => _selectCategory(_defaultCategory),
                  )
                : null,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestionCard() {
    final c = context.culinary;
    final suggestion = MealTimeSuggestion.now();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: c.surfaceContainer,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.shadowColor,
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: c.oliveTint,
                shape: BoxShape.circle,
              ),
              child: Icon(suggestion.icon, color: c.olive, size: 21),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${suggestion.greeting}! Waktunya ${suggestion.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: c.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Saran kategori: ${suggestion.category}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: c.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: c.card,
              borderRadius: BorderRadius.circular(999),
              child: InkWell(
                borderRadius: BorderRadius.circular(999),
                onTap: () => _selectCategory(suggestion.category),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: c.border),
                  ),
                  child: Text(
                    'Lihat',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: c.terracotta,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection() {
    final c = context.culinary;
    final theme = Theme.of(context);
    return FutureBuilder<List<MealCategory>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
            child: LinearProgressIndicator(
              borderRadius: BorderRadius.circular(999),
              color: c.terracotta,
              backgroundColor: c.surfaceHigh,
            ),
          );
        }
        final categories = snapshot.data;
        if (snapshot.hasError || categories == null || categories.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              child: Text(
                'Kategori Masakan',
                style: theme.textTheme.headlineSmall,
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  return ChoiceChip(
                    label: Text(category.name),
                    selected: category.name == _selectedCategory,
                    onSelected: (_) => _selectCategory(category.name),
                  );
                },
              ),
            ),
            const SizedBox(height: 14),
          ],
        );
      },
    );
  }

  List<Widget> _buildMealSlivers() {
    return [
      SliverToBoxAdapter(
        child: FutureBuilder<List<Meal>>(
          future: _mealsFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 64),
                child: LoadingView(message: 'Memuat resep...'),
              );
            }
            if (snapshot.hasError) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: ErrorView(
                  message: _messageFrom(snapshot.error),
                  onRetry: _reload,
                ),
              );
            }

            final meals = snapshot.data ?? const <Meal>[];
            if (meals.isEmpty) {
              return _EmptyView(query: _activeQuery);
            }

            final label = _selectedCategory != null
                ? 'Kategori $_selectedCategory'
                : 'Hasil pencarian "$_activeQuery"';
            final featured = meals.first;
            final rest = meals.skip(1).toList();
            final c = context.culinary;
            final theme = Theme.of(context);

            final featuredHeroTag = 'home-featured-${featured.id}';
            return AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              switchInCurve: Curves.easeOutCubic,
              child: Column(
                key: ValueKey<String>(
                  '${_selectedCategory ?? _activeQuery}-${meals.length}',
                ),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'PILIHAN HARI INI',
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: c.olive,
                                  letterSpacing: 0.9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Resep Unggulan Hari Ini',
                                style: theme.textTheme.headlineMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: c.blushTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${meals.length} resep',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: c.terracotta,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: _FeaturedMealCard(
                      meal: featured,
                      heroTag: featuredHeroTag,
                      fallbackCategory: _selectedCategory,
                      onTap: () =>
                          _openDetail(featured, heroTag: featuredHeroTag),
                    ),
                  ),
                  if (rest.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Jelajahi Koleksi Resep',
                            style: theme.textTheme.headlineMedium,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Ketuk resep untuk melihat bahan, takaran, dan langkah memasak',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 12,
                        childAspectRatio: 0.74,
                      ),
                      itemCount: rest.length,
                      itemBuilder: (context, index) {
                        final meal = rest[index];
                        final gridTag = 'home-grid-${meal.id}';
                        return StaggeredEntrance(
                          key: ValueKey(gridTag),
                          delay: Duration(milliseconds: 35 * (index % 8)),
                          child: MealCard(
                            meal: meal,
                            heroTag: gridTag,
                            onTap: () => _openDetail(meal, heroTag: gridTag),
                          ),
                        );
                      },
                    ),
                  ] else
                    const SizedBox(height: 28),
                ],
              ),
            );
          },
        ),
      ),
    ];
  }
}

class _FeaturedMealCard extends StatelessWidget {
  const _FeaturedMealCard({
    required this.meal,
    required this.heroTag,
    required this.fallbackCategory,
    required this.onTap,
  });

  final Meal meal;
  final String heroTag;
  final String? fallbackCategory;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final categoryText = meal.category ?? fallbackCategory;

    return PressableScale(
      child: Container(
        decoration: BoxDecoration(
          color: c.card,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: c.border),
          boxShadow: [
            BoxShadow(
              color: c.shadowColor,
              blurRadius: 20,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(
                      tag: heroTag,
                      child: MealImage(url: meal.thumbnail),
                    ),
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.68),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.public_rounded,
                            size: 13,
                            color: c.turmericTint,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            meal.area ?? categoryText ?? 'Dapur Dunia',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: ListenableBuilder(
                      listenable: AppState.instance,
                      builder: (context, _) {
                        final fav = AppState.instance.isFavorite(meal.id);
                        return AnimatedFavoriteButton(
                          isFavorite: fav,
                          iconSize: 20,
                          padding: 8,
                          elevation: 0,
                          onTap: () => AppState.instance.toggleFavorite(meal),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    meal.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (categoryText != null)
                              _MetaTag(
                                icon: Icons.category_outlined,
                                label: categoryText,
                              ),
                            if (meal.area != null)
                              _MetaTag(
                                icon: Icons.place_outlined,
                                label: meal.area!,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Buka Resep',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.terracotta,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: c.terracotta,
                          ),
                        ],
                      ),
                    ],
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

class _MetaTag extends StatelessWidget {
  const _MetaTag({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: c.textSecondary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyView extends StatelessWidget {
  const _EmptyView({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final message = query.isEmpty
        ? 'Belum ada resep pada kategori ini.'
        : 'Tidak ada resep yang cocok dengan "$query".';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 64),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: c.blushTint,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.search_off_rounded, size: 36, color: c.terracotta),
          ),
          const SizedBox(height: 14),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: c.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}
