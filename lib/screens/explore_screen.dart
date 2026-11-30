import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial_header.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_grid.dart';
import 'detail_screen.dart';

enum _ExploreMode { area, ingredient }

/// Halaman Jelajah bertema "Warm Culinary Editorial":
/// menelusuri resep berdasarkan negara asal atau bahan utama dari TheMealDB API.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  static const List<String> _quickIngredients = [
    'chicken',
    'beef',
    'egg',
    'salmon',
    'garlic',
    'pasta',
  ];

  // Hanya negara yang benar-benar memiliki daftar resep di TheMealDB API
  // (list.php?a=list mengembalikan 195 negara, sebagian besar masih kosong).
  static const Set<String> _areasWithRecipes = {
    'Algerian',
    'Australian',
    'British',
    'Canadian',
    'Chinese',
    'Croatian',
    'Egyptian',
    'Filipino',
    'Greek',
    'Irish',
    'Italian',
    'Jamaican',
    'Japanese',
    'Kenyan',
    'Malaysian',
    'Mexican',
    'Moroccan',
    'Polish',
    'Portuguese',
    'Russian',
    'Saudi Arabian',
    'Spanish',
    'Syrian',
    'Thai',
    'Tunisian',
    'Turkish',
    'Ukrainian',
    'Uruguayan',
    'Vietnamese',
  };

  final MealApiService _service = MealApiService();

  _ExploreMode _mode = _ExploreMode.area;

  late Future<List<String>> _areasFuture;
  late final Future<List<String>> _ingredientsFuture;
  Future<List<Meal>>? _areaMealsFuture;
  Future<List<Meal>>? _ingredientMealsFuture;
  String? _selectedArea;
  String _ingredientQuery = '';

  @override
  void initState() {
    super.initState();
    _areasFuture = _loadAreas();
    _ingredientsFuture = _service.fetchIngredientNames();
  }

  @override
  void dispose() {
    _service.dispose();
    super.dispose();
  }

  Future<List<String>> _loadAreas() async {
    final rawAreas = await _service.fetchAreas();
    final filtered = rawAreas.where(_areasWithRecipes.contains).toList()
      ..sort();
    final areas = filtered.isNotEmpty ? filtered : rawAreas;
    if (areas.isNotEmpty && _selectedArea == null) {
      const preferred = [
        'Malaysian',
        'Italian',
        'Japanese',
        'Thai',
        'Vietnamese',
        'Chinese',
        'British',
        'Canadian',
      ];
      final first = preferred.firstWhere(
        areas.contains,
        orElse: () => areas.first,
      );
      _selectedArea = first;
      _areaMealsFuture = _service.fetchMealsByArea(first);
    }
    return areas;
  }

  void _reloadAreas() {
    setState(() {
      _selectedArea = null;
      _areaMealsFuture = null;
      _areasFuture = _loadAreas();
    });
  }

  void _selectArea(String area) {
    setState(() {
      _selectedArea = area;
      _areaMealsFuture = _service.fetchMealsByArea(area);
    });
  }

  void _searchIngredient(String value) {
    final query = value.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _ingredientQuery = query;
      _ingredientMealsFuture = _service.fetchMealsByIngredient(query);
    });
  }

  String _messageFrom(Object? error) {
    if (error is ApiException) return error.message;
    return 'Terjadi kesalahan yang tidak terduga.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.culinary;

    return Scaffold(
      appBar: const EditorialHeader(subtitle: 'Jelajah'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Jelajah Kuliner Dunia',
                  style: theme.textTheme.headlineLarge?.copyWith(fontSize: 28),
                ),
                const SizedBox(height: 4),
                Text(
                  'Temukan resep autentik berdasarkan negara atau bahan utama di dapur Anda.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Container(
                  height: 48,
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: c.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: c.border),
                  ),
                  child: Stack(
                    children: [
                      AnimatedAlign(
                        alignment: _mode == _ExploreMode.area
                            ? Alignment.centerLeft
                            : Alignment.centerRight,
                        duration: const Duration(milliseconds: 240),
                        curve: Curves.easeOutCubic,
                        child: FractionallySizedBox(
                          widthFactor: 0.5,
                          heightFactor: 1,
                          child: Container(
                            decoration: BoxDecoration(
                              color: c.card,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: c.shadowColor,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: _ModePill(
                              label: 'Negara',
                              icon: Icons.public_rounded,
                              selected: _mode == _ExploreMode.area,
                              onTap: () {
                                if (_mode == _ExploreMode.area) return;
                                HapticFeedback.selectionClick();
                                setState(() => _mode = _ExploreMode.area);
                              },
                            ),
                          ),
                          Expanded(
                            child: _ModePill(
                              label: 'Bahan',
                              icon: Icons.kitchen_outlined,
                              selected: _mode == _ExploreMode.ingredient,
                              onTap: () {
                                if (_mode == _ExploreMode.ingredient) return;
                                HapticFeedback.selectionClick();
                                setState(() => _mode = _ExploreMode.ingredient);
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                IgnorePointer(
                  ignoring: _mode != _ExploreMode.area,
                  child: AnimatedOpacity(
                    opacity: _mode == _ExploreMode.area ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: AnimatedSlide(
                      offset: _mode == _ExploreMode.area
                          ? Offset.zero
                          : const Offset(-0.03, 0),
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: TickerMode(
                        enabled: _mode == _ExploreMode.area,
                        child: _buildAreaMode(),
                      ),
                    ),
                  ),
                ),
                IgnorePointer(
                  ignoring: _mode != _ExploreMode.ingredient,
                  child: AnimatedOpacity(
                    opacity: _mode == _ExploreMode.ingredient ? 1.0 : 0.0,
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOutCubic,
                    child: AnimatedSlide(
                      offset: _mode == _ExploreMode.ingredient
                          ? Offset.zero
                          : const Offset(0.03, 0),
                      duration: const Duration(milliseconds: 180),
                      curve: Curves.easeOutCubic,
                      child: TickerMode(
                        enabled: _mode == _ExploreMode.ingredient,
                        child: _buildIngredientMode(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaMode() {
    final c = context.culinary;
    return FutureBuilder<List<String>>(
      future: _areasFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingView(message: 'Memuat daftar negara...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: _messageFrom(snapshot.error),
            onRetry: _reloadAreas,
          );
        }
        final areas = snapshot.data ?? const <String>[];
        if (areas.isEmpty) {
          return const Center(child: Text('Daftar negara tidak tersedia.'));
        }
        return Column(
          children: [
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 2),
                itemCount: areas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final area = areas[index];
                  return ChoiceChip(
                    label: Text(area),
                    selected: area == _selectedArea,
                    onSelected: (_) => _selectArea(area),
                  );
                },
              ),
            ),
            if (_selectedArea != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [c.olive, c.terracottaDeep],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.16),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.travel_explore_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SOROTAN KULINER',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.9,
                                color: c.turmericTint,
                              ),
                            ),
                            const SizedBox(height: 2),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              transitionBuilder: (child, anim) =>
                                  FadeTransition(
                                opacity: anim,
                                child: child,
                              ),
                              child: Align(
                                key: ValueKey<String>(_selectedArea!),
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  'Resep Autentik $_selectedArea',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(color: Colors.white),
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
            Expanded(
              child: _buildResults(
                _areaMealsFuture,
                heroPrefix: 'explore-area',
                emptyMessage: 'Belum ada resep dari negara ini.',
                onRetry: () {
                  final area = _selectedArea;
                  if (area != null) _selectArea(area);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildIngredientMode() {
    final c = context.culinary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          child: FutureBuilder<List<String>>(
            future: _ingredientsFuture,
            builder: (context, snapshot) {
              final names = snapshot.data ?? const <String>[];
              return Autocomplete<String>(
                optionsBuilder: (TextEditingValue value) {
                  final query = value.text.trim().toLowerCase();
                  if (query.isEmpty) return const Iterable<String>.empty();
                  return names
                      .where((name) => name.toLowerCase().contains(query))
                      .take(8);
                },
                onSelected: _searchIngredient,
                fieldViewBuilder: (context, controller, focusNode, onSubmit) {
                  return Container(
                    decoration: BoxDecoration(
                      color: c.surfaceLow,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: c.border),
                    ),
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _searchIngredient,
                      decoration: InputDecoration(
                        hintText: 'Cari bahan, misalnya chicken',
                        hintStyle: TextStyle(color: c.textMuted, fontSize: 14),
                        prefixIcon: Icon(
                          Icons.kitchen_outlined,
                          color: c.terracotta,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: _quickIngredients.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final item = _quickIngredients[index];
              return ActionChip(
                label: Text(item),
                avatar: Icon(
                  Icons.local_dining_rounded,
                  size: 15,
                  color: c.terracotta,
                ),
                onPressed: () => _searchIngredient(item),
              );
            },
          ),
        ),
        const SizedBox(height: 6),
        Expanded(
          child: _ingredientMealsFuture == null
              ? const _IngredientHint()
              : _buildResults(
                  _ingredientMealsFuture,
                  heroPrefix: 'explore-ingredient',
                  emptyMessage:
                      'Tidak ada resep dengan bahan "$_ingredientQuery".',
                  onRetry: () => _searchIngredient(_ingredientQuery),
                ),
        ),
      ],
    );
  }

  Widget _buildResults(
    Future<List<Meal>>? future, {
    required String heroPrefix,
    required String emptyMessage,
    required VoidCallback onRetry,
  }) {
    if (future == null) return const SizedBox.shrink();
    final c = context.culinary;
    return FutureBuilder<List<Meal>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const LoadingView(message: 'Memuat resep...');
        }
        if (snapshot.hasError) {
          return ErrorView(
            message: _messageFrom(snapshot.error),
            onRetry: onRetry,
          );
        }
        final meals = snapshot.data ?? const <Meal>[];
        if (meals.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                emptyMessage,
                textAlign: TextAlign.center,
                style: TextStyle(color: c.textSecondary),
              ),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 2),
              child: Text(
                '${meals.length} resep ditemukan',
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: c.terracotta,
                    ),
              ),
            ),
            Expanded(
              child: MealGrid(
                meals: meals,
                heroPrefix: heroPrefix,
                onMealTap: (meal) => openMealDetail(
                  context,
                  _service,
                  meal,
                  heroTag: '$heroPrefix-${meal.id}',
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedScale(
              scale: selected ? 1.08 : 1.0,
              duration: const Duration(milliseconds: 180),
              child: Icon(
                icon,
                size: 18,
                color: selected ? c.terracotta : c.textSecondary,
              ),
            ),
            const SizedBox(width: 6),
            AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 180),
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? c.textPrimary : c.textSecondary,
              ),
              child: Text(label),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientHint extends StatelessWidget {
  const _IngredientHint();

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
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: c.oliveTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.kitchen_outlined,
                size: 36,
                color: c.olive,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Ketik nama bahan dalam bahasa Inggris,\nmisalnya chicken, egg, atau garlic.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
