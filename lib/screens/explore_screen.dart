import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_grid.dart';
import 'detail_screen.dart';

enum _ExploreMode { area, ingredient }

/// Halaman Jelajah: menelusuri resep berdasarkan negara asal atau bahan utama.
///
/// Daftar negara dan daftar bahan diambil langsung dari API sehingga selalu
/// mengikuti data terbaru di server.
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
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

  /// Memuat daftar negara, lalu langsung memilih satu negara (Indonesian bila
  /// tersedia) agar halaman tidak kosong saat pertama dibuka.
  Future<List<String>> _loadAreas() async {
    final areas = await _service.fetchAreas();
    if (areas.isNotEmpty && _selectedArea == null) {
      final first = areas.contains('Indonesian') ? 'Indonesian' : areas.first;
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
    return Scaffold(
      appBar: AppBar(title: const Text('Jelajah Resep')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: SegmentedButton<_ExploreMode>(
              segments: const [
                ButtonSegment(
                  value: _ExploreMode.area,
                  label: Text('Negara'),
                  icon: Icon(Icons.public),
                ),
                ButtonSegment(
                  value: _ExploreMode.ingredient,
                  label: Text('Bahan'),
                  icon: Icon(Icons.kitchen_outlined),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (selection) {
                setState(() => _mode = selection.first);
              },
            ),
          ),
          Expanded(
            child: IndexedStack(
              index: _mode.index,
              children: [_buildAreaMode(), _buildIngredientMode()],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAreaMode() {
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
              height: 52,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
            Expanded(
              child: _buildResults(
                _areaMealsFuture,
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: FutureBuilder<List<String>>(
            future: _ingredientsFuture,
            builder: (context, snapshot) {
              // Saran bahan hanyalah pelengkap. Bila gagal dimuat, kolom tetap
              // dapat dipakai dengan mengetik nama bahan secara manual.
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
                  return TextField(
                    controller: controller,
                    focusNode: focusNode,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _searchIngredient,
                    decoration: InputDecoration(
                      hintText: 'Cari bahan, misalnya chicken',
                      prefixIcon: const Icon(Icons.kitchen_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                  );
                },
              );
            },
          ),
        ),
        Expanded(
          child: _ingredientMealsFuture == null
              ? const _IngredientHint()
              : _buildResults(
                  _ingredientMealsFuture,
                  emptyMessage: 'Tidak ada resep dengan bahan "$_ingredientQuery".',
                  onRetry: () => _searchIngredient(_ingredientQuery),
                ),
        ),
      ],
    );
  }

  Widget _buildResults(
    Future<List<Meal>>? future, {
    required String emptyMessage,
    required VoidCallback onRetry,
  }) {
    if (future == null) return const SizedBox.shrink();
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
              child: Text(emptyMessage, textAlign: TextAlign.center),
            ),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Text(
                '${meals.length} resep',
                style: Theme.of(context).textTheme.labelLarge,
              ),
            ),
            Expanded(
              child: MealGrid(
                meals: meals,
                onMealTap: (meal) => openMealDetail(context, _service, meal),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Petunjuk yang tampil sebelum pengguna mencari bahan.
class _IngredientHint extends StatelessWidget {
  const _IngredientHint();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.kitchen_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            const Text(
              'Ketik nama bahan dalam bahasa Inggris,\n'
              'misalnya chicken, egg, atau garlic.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
