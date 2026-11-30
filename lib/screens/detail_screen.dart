import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_image.dart';
import 'shopping_list_screen.dart';
import 'timer_screen.dart';

/// Halaman detail resep bergaya "Warm Culinary Editorial":
/// foto hidangan, metadata asli TheMealDB, daftar bahan dengan pop-up seleksi
/// belanja, langkah memasak berurutan, dan tautan video tutorial.
class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.title, required this.loader});

  final String title;
  final Future<Meal> Function() loader;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late Future<Meal> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.loader();
  }

  void _retry() {
    setState(() {
      _future = widget.loader();
    });
  }

  String _messageFrom(Object? error) {
    if (error is ApiException) return error.message;
    return 'Terjadi kesalahan yang tidak terduga.';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.title)),
      body: FutureBuilder<Meal>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingView(message: 'Memuat detail resep...');
          }
          if (snapshot.hasError) {
            return ErrorView(
              message: _messageFrom(snapshot.error),
              onRetry: _retry,
            );
          }
          final meal = snapshot.data;
          if (meal == null) {
            return ErrorView(
              message: 'Data resep tidak tersedia.',
              onRetry: _retry,
            );
          }
          return _MealDetailView(meal: meal);
        },
      ),
    );
  }
}

class _MealDetailView extends StatelessWidget {
  const _MealDetailView({required this.meal});

  final Meal meal;

  List<String> get _steps {
    final text = meal.instructions;
    if (text == null) return const [];
    return text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  Future<void> _copyLink(BuildContext context, String url) async {
    await Clipboard.setData(ClipboardData(text: url));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tautan video disalin.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final steps = _steps;
    final youtube = meal.youtubeUrl;

    return ListView(
      padding: const EdgeInsets.only(bottom: 36),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  MealImage(url: meal.thumbnail),
                  if (meal.area != null)
                    Positioned(
                      top: 12,
                      left: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: c.card.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.public_rounded,
                              size: 13,
                              color: c.terracotta,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              meal.area!.toUpperCase(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.6,
                                color: c.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                meal.name,
                style: theme.textTheme.headlineLarge?.copyWith(fontSize: 28),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  if (meal.category != null)
                    Chip(
                      avatar: Icon(
                        Icons.category_outlined,
                        size: 16,
                        color: c.terracotta,
                      ),
                      label: Text(meal.category!),
                    ),
                  if (meal.area != null)
                    Chip(
                      avatar: Icon(
                        Icons.public_rounded,
                        size: 16,
                        color: c.olive,
                      ),
                      label: Text(meal.area!),
                    ),
                  for (final tag in meal.tags) Chip(label: Text(tag)),
                ],
              ),
              const SizedBox(height: 16),
              // Strip Ringkasan Metadata Asli TheMealDB
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                decoration: BoxDecoration(
                  color: c.surfaceLow,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: c.border),
                ),
                child: Row(
                  children: [
                    _StatCell(
                      icon: Icons.egg_alt_outlined,
                      iconColor: c.terracotta,
                      value: '${meal.ingredients.length}',
                      label: 'Bahan',
                    ),
                    _StatDivider(color: c.border),
                    _StatCell(
                      icon: Icons.format_list_numbered_rounded,
                      iconColor: c.olive,
                      value: '${steps.length}',
                      label: 'Langkah',
                    ),
                    _StatDivider(color: c.border),
                    _StatCell(
                      icon: Icons.play_circle_outline_rounded,
                      iconColor: c.turmeric,
                      value: youtube != null ? 'Ada' : '-',
                      label: 'Video',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              _ActionRow(meal: meal),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Bahan-bahan (${meal.ingredients.length})',
                    style: theme.textTheme.headlineMedium,
                  ),
                  if (meal.ingredients.isNotEmpty)
                    TextButton.icon(
                      onPressed: () => _showAddShoppingSheet(context, meal),
                      icon: const Icon(Icons.tune_rounded, size: 16),
                      label: const Text('Pilih Bahan'),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              if (meal.ingredients.isEmpty)
                const Text('Data bahan tidak tersedia.')
              else
                Container(
                  decoration: BoxDecoration(
                    color: c.card,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: c.border),
                  ),
                  child: Column(
                    children: [
                      for (var i = 0; i < meal.ingredients.length; i++) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 22,
                                height: 22,
                                decoration: BoxDecoration(
                                  color: c.oliveTint,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Icon(
                                  Icons.check_rounded,
                                  size: 14,
                                  color: c.olive,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  meal.ingredients[i].name,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                meal.ingredients[i].measure,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: c.terracotta,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (i < meal.ingredients.length - 1)
                          Divider(height: 1, color: c.border),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: 26),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Cara Memasak', style: theme.textTheme.headlineMedium),
                  if (steps.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: c.oliveTint,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${steps.length} Langkah',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: c.olive,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (steps.isEmpty)
                const Text('Instruksi tidak tersedia.')
              else
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: c.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: c.border),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: c.terracotta,
                              shape: BoxShape.circle,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              steps[i],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              if (youtube != null) ...[
                const SizedBox(height: 12),
                Material(
                  color: c.surfaceLow,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(color: c.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: c.blushTint,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: c.terracotta,
                      ),
                    ),
                    title: const Text(
                      'Video Tutorial',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: SelectableText(
                      youtube,
                      style: TextStyle(fontSize: 12, color: c.textSecondary),
                    ),
                    trailing: IconButton(
                      tooltip: 'Salin tautan',
                      icon: Icon(Icons.copy_rounded, color: c.terracotta),
                      onPressed: () => _copyLink(context, youtube),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _StatCell extends StatelessWidget {
  const _StatCell({
    required this.icon,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: c.textPrimary,
            ),
          ),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: c.textMuted),
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 34, color: color);
  }
}

/// Membuka halaman detail resep berdasarkan id.
void openMealDetail(BuildContext context, MealApiService service, Meal meal) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => DetailScreen(
        title: meal.name,
        loader: () => service.fetchMealDetail(meal.id),
      ),
    ),
  );
}

/// Tombol aksi pada detail: favorit, tambah ke daftar belanja, dan timer.
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.meal});

  final Meal meal;

  Future<void> _addToShoppingDirect(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final added = await AppState.instance.addIngredientsFromMeal(meal);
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
    final state = AppState.instance;
    final c = context.culinary;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final fav = state.isFavorite(meal.id);
            return OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                backgroundColor: fav ? c.blushTint : c.card,
                foregroundColor: fav ? c.terracotta : c.textPrimary,
                side: BorderSide(
                  color: fav ? c.terracotta : c.border,
                ),
              ),
              onPressed: () => state.toggleFavorite(meal),
              icon: Icon(
                fav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                size: 18,
              ),
              label: Text(fav ? 'Favorit' : 'Simpan'),
            );
          },
        ),
        FilledButton.icon(
          onPressed: () => _addToShoppingDirect(context),
          icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
          label: const Text('Belanja'),
        ),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            backgroundColor: c.oliveTint.withValues(alpha: 0.45),
            foregroundColor: c.olive,
            side: BorderSide(color: c.olive.withValues(alpha: 0.3)),
          ),
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => TimerScreen(label: meal.name),
            ),
          ),
          icon: const Icon(Icons.timer_outlined, size: 18),
          label: const Text('Timer'),
        ),
      ],
    );
  }
}

/// Pop-up seleksi bahan sebelum dimasukkan ke Daftar Belanja (sesuai desain Stitch).
Future<void> _showAddShoppingSheet(BuildContext context, Meal meal) async {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final added = await showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _AddShoppingBottomSheet(meal: meal),
  );
  if (added == null) return;
  messenger.showSnackBar(
    SnackBar(
      content: Text(
        added == 0
            ? 'Semua bahan terpilih sudah ada di daftar belanja.'
            : '$added bahan ditambahkan ke daftar belanja.',
      ),
      action: SnackBarAction(
        label: 'Lihat',
        onPressed: () => navigator.push(
          MaterialPageRoute<void>(builder: (_) => const ShoppingListScreen()),
        ),
      ),
    ),
  );
}

class _AddShoppingBottomSheet extends StatefulWidget {
  const _AddShoppingBottomSheet({required this.meal});

  final Meal meal;

  @override
  State<_AddShoppingBottomSheet> createState() =>
      _AddShoppingBottomSheetState();
}

class _AddShoppingBottomSheetState extends State<_AddShoppingBottomSheet> {
  static const List<String> _pantryKeywords = [
    'salt',
    'water',
    'oil',
    'sugar',
    'pepper',
    'garam',
    'air',
    'minyak',
    'gula',
  ];

  late final List<bool> _selected;
  bool _skipPantry = false;

  @override
  void initState() {
    super.initState();
    _selected = List<bool>.filled(widget.meal.ingredients.length, true);
  }

  bool _isPantryStaple(Ingredient item) {
    final lower = item.name.toLowerCase();
    return _pantryKeywords.any(lower.contains);
  }

  void _toggleSkipPantry(bool value) {
    setState(() {
      _skipPantry = value;
      for (var i = 0; i < widget.meal.ingredients.length; i++) {
        if (_isPantryStaple(widget.meal.ingredients[i])) {
          _selected[i] = !value;
        }
      }
    });
  }

  int get _selectedCount => _selected.where((v) => v).length;

  Future<void> _submit() async {
    final chosen = <Ingredient>[];
    for (var i = 0; i < widget.meal.ingredients.length; i++) {
      if (_selected[i]) chosen.add(widget.meal.ingredients[i]);
    }
    final added = await AppState.instance.addSelectedIngredientsFromMeal(
      widget.meal,
      chosen,
    );
    if (!mounted) return;
    Navigator.of(context).pop(added);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final maxH = MediaQuery.of(context).size.height * 0.82;

    return Container(
      constraints: BoxConstraints(maxHeight: maxH),
      decoration: BoxDecoration(
        color: c.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: c.border,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.shopping_bag_outlined,
                            size: 14,
                            color: c.terracotta,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'DAFTAR BELANJA CERDAS',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: c.terracotta,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Tambah ke Daftar Belanja',
                        style: theme.textTheme.headlineSmall,
                      ),
                      Text(
                        widget.meal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: c.terracotta,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: c.oliveTint.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(Icons.kitchen_outlined, size: 20, color: c.olive),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Filter Dapur Saya',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        Text(
                          'Abaikan garam, air, minyak & gula',
                          style: TextStyle(
                            fontSize: 11,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _skipPantry,
                    activeTrackColor: c.olive,
                    onChanged: _toggleSkipPantry,
                  ),
                ],
              ),
            ),
          ),
          Flexible(
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              itemCount: widget.meal.ingredients.length,
              separatorBuilder: (_, __) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final item = widget.meal.ingredients[index];
                final checked = _selected[index];
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selected[index] = !checked),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: checked ? c.surfaceLow : c.canvas,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.border),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          checked
                              ? Icons.check_box_rounded
                              : Icons.check_box_outline_blank_rounded,
                          color: checked ? c.terracotta : c.textMuted,
                          size: 22,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.name,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color:
                                  checked ? c.textPrimary : c.textMuted,
                            ),
                          ),
                        ),
                        Text(
                          item.measure,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 14),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _selectedCount == 0 ? null : _submit,
                  icon: const Icon(Icons.shopping_cart_checkout_rounded),
                  label: Text(
                    'Masukkan ke Daftar Belanja ($_selectedCount Bahan)',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
