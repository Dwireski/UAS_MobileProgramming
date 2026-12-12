import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/meal.dart';
import '../services/meal_api_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/error_view.dart';
import '../widgets/loading_view.dart';
import '../widgets/meal_image.dart';
import '../widgets/motion_widgets.dart';
import '../widgets/recipe_video_card.dart';
import 'shopping_list_screen.dart';
import 'timer_screen.dart';

/// Halaman detail resep bergaya "Warm Culinary Editorial":
/// foto hidangan dengan transisi Hero, daftar bahan dengan pop-up seleksi
/// belanja, langkah memasak interaktif, dan tautan video.
class DetailScreen extends StatefulWidget {
  const DetailScreen({
    super.key,
    required this.title,
    required this.loader,
    this.heroTag,
    this.initialMeal,
  });

  final String title;
  final Future<Meal> Function() loader;
  final String? heroTag;
  final Meal? initialMeal;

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
            final preview = widget.initialMeal;
            if (preview != null) {
              return ListView(
                padding: const EdgeInsets.only(bottom: 36),
                children: [
                  _MealHeroBanner(meal: preview, heroTag: widget.heroTag),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
                    child: Text(
                      preview.name,
                      style: Theme.of(context)
                          .textTheme
                          .headlineLarge
                          ?.copyWith(fontSize: 28),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: LoadingView(message: 'Memuat detail resep...'),
                  ),
                ],
              );
            }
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
          return _MealDetailView(meal: meal, heroTag: widget.heroTag);
        },
      ),
    );
  }
}

class _MealHeroBanner extends StatelessWidget {
  const _MealHeroBanner({required this.meal, this.heroTag});

  final Meal meal;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: MealHero(
          tag: heroTag,
          borderRadius: BorderRadius.circular(18),
          child: MealImage(url: meal.thumbnail),
        ),
      ),
    );
  }
}

class _MealDetailView extends StatefulWidget {
  const _MealDetailView({required this.meal, this.heroTag});

  final Meal meal;
  final String? heroTag;

  @override
  State<_MealDetailView> createState() => _MealDetailViewState();
}

class _MealDetailViewState extends State<_MealDetailView> {
  final Set<int> _completedSteps = <int>{};

  Meal get meal => widget.meal;

  List<String> get _steps {
    final text = meal.instructions;
    if (text == null) return const [];
    return text
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
  }

  void _toggleStep(int index) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_completedSteps.add(index)) {
        _completedSteps.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final steps = _steps;
    final youtube = meal.youtubeUrl;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final stepAnimDuration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 200);

    return ListView(
      padding: const EdgeInsets.only(bottom: 36),
      children: [
        _MealHeroBanner(meal: meal, heroTag: widget.heroTag),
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
                                  color: c.onOliveTint,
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
                    AnimatedContainer(
                      duration: stepAnimDuration,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _completedSteps.length == steps.length
                            ? c.olive
                            : c.oliveTint,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: RollingNumber(
                        value: _completedSteps.length,
                        text: _completedSteps.isEmpty
                            ? '${steps.length} Langkah'
                            : '${_completedSteps.length}/${steps.length} Selesai',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _completedSteps.length == steps.length
                              ? c.onOlive
                              : c.onOliveTint,
                        ),
                      ),
                    ),
                ],
              ),
              if (steps.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  'Ketuk langkah untuk menandai yang sudah dikerjakan.',
                  style: theme.textTheme.bodySmall?.copyWith(color: c.textMuted),
                ),
              ],
              const SizedBox(height: 12),
              if (steps.isEmpty)
                const Text('Instruksi tidak tersedia.')
              else
                for (var i = 0; i < steps.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: PressableScale(
                      pressedScale: 0.985,
                      child: Material(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(16),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => _toggleStep(i),
                          child: AnimatedContainer(
                            duration: stepAnimDuration,
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: _completedSteps.contains(i)
                                  ? c.oliveTint.withValues(alpha: 0.45)
                                  : c.card,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: _completedSteps.contains(i)
                                    ? c.olive.withValues(alpha: 0.5)
                                    : c.border,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                AnimatedContainer(
                                  duration: stepAnimDuration,
                                  width: 28,
                                  height: 28,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _completedSteps.contains(i)
                                        ? c.olive
                                        : c.terracotta,
                                    shape: BoxShape.circle,
                                  ),
                                  child: AnimatedSwitcher(
                                    duration: stepAnimDuration,
                                    transitionBuilder: (child, anim) =>
                                        ScaleTransition(
                                      scale: anim,
                                      child: child,
                                    ),
                                    child: _completedSteps.contains(i)
                                        ? Icon(
                                            Icons.check_rounded,
                                            key: const ValueKey('done'),
                                            size: 16,
                                            color: c.onOlive,
                                          )
                                        : Text(
                                            '${i + 1}',
                                            key: ValueKey('step-$i'),
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                              color: c.onTerracotta,
                                            ),
                                          ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AnimatedOpacity(
                                    duration: stepAnimDuration,
                                    opacity:
                                        _completedSteps.contains(i) ? 0.72 : 1,
                                    child: Text(
                                      steps[i],
                                      style:
                                          theme.textTheme.bodyMedium?.copyWith(
                                        height: 1.5,
                                        decoration: _completedSteps.contains(i)
                                            ? TextDecoration.lineThrough
                                            : null,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              if (youtube != null) ...[
                const SizedBox(height: 12),
                RecipeVideoCard(youtubeUrl: youtube),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Membuka halaman detail resep berdasarkan id dengan transisi Hero opsional.
void openMealDetail(
  BuildContext context,
  MealApiService service,
  Meal meal, {
  String? heroTag,
}) {
  Navigator.of(context).push(
    EditorialPageRoute<void>(
      builder: (_) => DetailScreen(
        title: meal.name,
        heroTag: heroTag,
        initialMeal: meal,
        loader: () => service.fetchMealDetail(meal.id),
      ),
    ),
  );
}

/// Tombol aksi pada detail: favorit, tambah ke daftar belanja, dan timer.
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.meal});

  final Meal meal;

  @override
  Widget build(BuildContext context) {
    final state = AppState.instance;
    final c = context.culinary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        ListenableBuilder(
          listenable: state,
          builder: (context, _) {
            final fav = state.isFavorite(meal.id);
            return PressableScale(
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: fav ? c.blushTint : c.card,
                  foregroundColor: fav ? c.onBlushTint : c.textPrimary,
                  side: BorderSide(
                    color: fav ? c.terracotta : c.border,
                  ),
                ),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  state.toggleFavorite(meal);
                },
                icon: AnimatedSwitcher(
                  duration: reduceMotion
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  switchInCurve: CulinaryMotion.tactileCurve,
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: anim,
                    child: child,
                  ),
                  child: Icon(
                    fav
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    key: ValueKey<bool>(fav),
                    size: 18,
                  ),
                ),
                label: Text(fav ? 'Favorit' : 'Simpan'),
              ),
            );
          },
        ),
        _MorphShoppingButton(meal: meal),
        PressableScale(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              backgroundColor: c.oliveTint.withValues(alpha: 0.5),
              foregroundColor: c.onOliveTint,
              side: BorderSide(color: c.olive.withValues(alpha: 0.35)),
            ),
            onPressed: () => Navigator.of(context).push(
              EditorialPageRoute<void>(
                builder: (_) => TimerScreen(label: meal.name),
              ),
            ),
            icon: const Icon(Icons.timer_outlined, size: 18),
            label: const Text('Timer'),
          ),
        ),
      ],
    );
  }
}

/// Tombol Belanja yang bermorfosis halus ke status konfirmasi Olive setelah
/// bahan ditambahkan ke daftar belanja, lalu kembali ke wujud semula.
class _MorphShoppingButton extends StatefulWidget {
  const _MorphShoppingButton({required this.meal});

  final Meal meal;

  @override
  State<_MorphShoppingButton> createState() => _MorphShoppingButtonState();
}

class _MorphShoppingButtonState extends State<_MorphShoppingButton> {
  bool _confirmed = false;
  int _lastAdded = 0;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _onPressed() async {
    HapticFeedback.lightImpact();
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final added = await AppState.instance.addIngredientsFromMeal(widget.meal);
    if (!mounted) return;

    _resetTimer?.cancel();
    setState(() {
      _confirmed = true;
      _lastAdded = added;
    });
    _resetTimer = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _confirmed = false);
    });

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
    final c = context.culinary;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 240);

    final bgColor = _confirmed
        ? (_lastAdded > 0 ? c.olive : c.oliveTint)
        : c.terracotta;
    final fgColor = _confirmed
        ? (_lastAdded > 0 ? c.onOlive : c.onOliveTint)
        : c.onTerracotta;
    final labelText = _confirmed
        ? (_lastAdded > 0 ? '+$_lastAdded Ditambahkan' : 'Sudah Lengkap')
        : 'Belanja';

    return PressableScale(
      child: Semantics(
        button: true,
        label: labelText,
        child: AnimatedContainer(
          duration: duration,
          curve: CulinaryMotion.segmentCurve,
          decoration: ShapeDecoration(
            color: bgColor,
            shape: const StadiumBorder(),
          ),
          child: Material(
            type: MaterialType.transparency,
            shape: const StadiumBorder(),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: const StadiumBorder(),
              onTap: _onPressed,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 46),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: AnimatedSize(
                    duration: duration,
                    curve: CulinaryMotion.segmentCurve,
                    child: AnimatedSwitcher(
                      duration: duration,
                      switchInCurve: CulinaryMotion.segmentCurve,
                      switchOutCurve: Curves.easeIn,
                      transitionBuilder: (child, anim) => FadeTransition(
                        opacity: anim,
                        child: ScaleTransition(
                          scale: Tween<double>(begin: 0.92, end: 1.0)
                              .animate(anim),
                          child: child,
                        ),
                      ),
                      child: Row(
                        key: ValueKey<String>(
                          _confirmed ? 'done-$_lastAdded' : 'idle',
                        ),
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _confirmed
                                ? Icons.check_rounded
                                : Icons.add_shopping_cart_rounded,
                            size: 18,
                            color: fgColor,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            labelText,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: fgColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pop-up seleksi bahan sebelum dimasukkan ke Daftar Belanja.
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
          EditorialPageRoute<void>(builder: (_) => const ShoppingListScreen()),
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
              borderRadius: BorderRadius.circular(4),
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
                      Text(
                        'Tambah ke Daftar Belanja',
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 2),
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
                  tooltip: 'Tutup pilihan bahan',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: c.oliveTint.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(Icons.kitchen_outlined, size: 20, color: c.onOliveTint),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Lewati bahan pokok dapur',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: c.textPrimary,
                          ),
                        ),
                        Text(
                          'Abaikan garam, air, minyak, dan gula',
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
                return Material(
                  color: checked ? c.surfaceLow : c.canvas,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(color: c.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: CheckboxListTile(
                    value: checked,
                    onChanged: (value) {
                      setState(() => _selected[index] = value ?? !checked);
                    },
                    controlAffinity: ListTileControlAffinity.leading,
                    activeColor: c.terracotta,
                    checkColor: c.onTerracotta,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 2,
                    ),
                    title: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: checked ? c.textPrimary : c.textMuted,
                      ),
                    ),
                    secondary: Text(
                      item.measure,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: c.textSecondary,
                      ),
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
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Masukkan ke Daftar Belanja ('),
                        RollingNumber(
                          value: _selectedCount,
                          text: '$_selectedCount',
                        ),
                        const Text(' Bahan)'),
                      ],
                    ),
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
