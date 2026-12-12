import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/shopping_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/editorial_header.dart';
import '../widgets/motion_widgets.dart';

enum _ShoppingMenu { clearBought, clearAll }

/// Halaman daftar belanja bergaya "Warm Culinary Editorial":
/// bahan dari resep dan catatan manual, ceklis, indikator kemajuan, geser
/// untuk menghapus, serta pembersihan massal.
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen>
    with SingleTickerProviderStateMixin {
  final AppState _state = AppState.instance;
  final TextEditingController _controller = TextEditingController();
  late final AnimationController _clearController;
  late final CurvedAnimation _clearCurve;
  late final Animation<double> _clearExitFactor;
  Set<String> _exitingIds = const <String>{};

  @override
  void initState() {
    super.initState();
    _clearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );
    _clearCurve = CurvedAnimation(
      parent: _clearController,
      curve: Curves.easeOutCubic,
    );
    _clearExitFactor = ReverseAnimation(_clearCurve);
  }

  @override
  void dispose() {
    _clearCurve.dispose();
    _clearController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addManual() async {
    final text = _controller.text;
    _controller.clear();
    await _state.addManualItem(text);
  }

  Future<void> _clearBoughtWithAnimation() async {
    if (_exitingIds.isNotEmpty) return;
    final boughtIds = _state.shoppingItems
        .where((item) => item.bought)
        .map((item) => item.id)
        .toSet();
    if (boughtIds.isEmpty) return;

    if (MediaQuery.disableAnimationsOf(context)) {
      await _state.clearBought();
      return;
    }

    setState(() => _exitingIds = boughtIds);
    await _clearController.forward(from: 0);
    if (!mounted) return;
    await _state.clearBought();
    if (!mounted) return;
    _clearController.reset();
    setState(() => _exitingIds = const <String>{});
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kosongkan daftar belanja?'),
        content: const Text('Semua item akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Kosongkan'),
          ),
        ],
      ),
    );
    if (confirmed == true) await _state.clearShopping();
  }

  void _onMenuSelected(_ShoppingMenu menu) {
    switch (menu) {
      case _ShoppingMenu.clearBought:
        _clearBoughtWithAnimation();
      case _ShoppingMenu.clearAll:
        _confirmClearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      appBar: EditorialHeader(
        subtitle: 'Belanja',
        extraActions: [
          PopupMenuButton<_ShoppingMenu>(
            tooltip: 'Menu daftar belanja',
            onSelected: _onMenuSelected,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _ShoppingMenu.clearBought,
                child: Text('Hapus yang sudah dibeli'),
              ),
              PopupMenuItem(
                value: _ShoppingMenu.clearAll,
                child: Text('Kosongkan semua'),
              ),
            ],
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _state,
        builder: (context, _) {
          final items = _state.shoppingItems;
          final bought = items.where((item) => item.bought).length;
          final progress = items.isEmpty ? 0.0 : bought / items.length;

          final groups = <String, List<ShoppingItem>>{};
          for (final item in items) {
            groups
                .putIfAbsent(item.mealName ?? 'Tambahan Manual', () => [])
                .add(item);
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _addManual(),
                        decoration: InputDecoration(
                          hintText: 'Tambah kebutuhan dapur...',
                          prefixIcon: Icon(
                            Icons.add_shopping_cart_rounded,
                            color: c.terracotta,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      tooltip: 'Tambah ke daftar belanja',
                      style: IconButton.styleFrom(
                        backgroundColor: c.terracotta,
                        foregroundColor: c.onTerracotta,
                        minimumSize: const Size(48, 48),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: _addManual,
                      icon: const Icon(Icons.add_rounded),
                    ),
                  ],
                ),
              ),
              EditorialAnimatedSize(
                child: items.isEmpty
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 12),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.card,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: c.border),
                          ),
                          child: TweenAnimationBuilder<double>(
                            tween: Tween<double>(end: progress),
                            duration: reduceMotion
                                ? Duration.zero
                                : const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            builder: (context, animatedProgress, _) {
                              final animPct = (animatedProgress * 100).round();
                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Row(
                                          children: [
                                            RollingNumber(
                                              value: bought,
                                              text: '$bought',
                                              alignment: Alignment.centerLeft,
                                              style: theme.textTheme.titleSmall,
                                            ),
                                            Flexible(
                                              child: Text(
                                                ' dari ${items.length} item sudah dibeli',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style:
                                                    theme.textTheme.titleSmall,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '$animPct%',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: c.olive,
                                          fontFeatures: const [
                                            FontFeature.tabularFigures(),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: animatedProgress,
                                      minHeight: 7,
                                      backgroundColor: c.surfaceContainer,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        c.olive,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
              ),
              Expanded(
                child: EditorialSwitcher(
                  child: items.isEmpty
                      ? const _EmptyShopping(key: ValueKey('shopping-empty'))
                      : ListView(
                          key: const ValueKey('shopping-list'),
                          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                          children: [
                            for (final entry in groups.entries)
                              _buildGroup(
                                context,
                                entry.key,
                                entry.value,
                              ),
                          ],
                        ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildGroup(
    BuildContext context,
    String title,
    List<ShoppingItem> groupItems,
  ) {
    final c = context.culinary;
    final theme = Theme.of(context);
    final groupExiting =
        groupItems.every((item) => _exitingIds.contains(item.id));
    final activeCount =
        groupItems.where((item) => !_exitingIds.contains(item.id)).length;

    final groupContent = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Icon(
                      title == 'Tambahan Manual'
                          ? Icons.edit_note_rounded
                          : Icons.restaurant_rounded,
                      size: 17,
                      color: c.terracotta,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: c.blushTint,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: RollingNumber(
                  value: activeCount,
                  text: '$activeCount bahan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: c.onBlushTint,
                  ),
                ),
              ),
            ],
          ),
        ),
        Material(
          color: c.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(color: c.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < groupItems.length; i++) ...[
                if (i > 0)
                  _maybeCollapse(
                    exiting: !groupExiting &&
                        (_exitingIds.contains(groupItems[i].id) ||
                            !groupItems
                                .take(i)
                                .any((it) => !_exitingIds.contains(it.id))),
                    child: Divider(height: 1, color: c.border),
                  ),
                _maybeCollapse(
                  exiting: !groupExiting &&
                      _exitingIds.contains(groupItems[i].id),
                  child: _ShoppingTile(
                    item: groupItems[i],
                    state: _state,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    return KeyedSubtree(
      key: ValueKey<String>('group-$title'),
      child: _maybeCollapse(exiting: groupExiting, child: groupContent),
    );
  }

  Widget _maybeCollapse({required bool exiting, required Widget child}) {
    if (!exiting) return child;
    return IgnorePointer(
      child: FadeTransition(
        opacity: _clearExitFactor,
        child: SizeTransition(
          sizeFactor: _clearExitFactor,
          alignment: Alignment.topCenter,
          child: child,
        ),
      ),
    );
  }
}

class _ShoppingTile extends StatelessWidget {
  const _ShoppingTile({required this.item, required this.state});

  final ShoppingItem item;
  final AppState state;

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final scheme = Theme.of(context).colorScheme;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration =
        reduceMotion ? Duration.zero : const Duration(milliseconds: 180);

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete_outline_rounded, color: scheme.onError),
      ),
      onDismissed: (_) => state.removeItem(item.id),
      child: CheckboxListTile(
        value: item.bought,
        onChanged: (_) {
          HapticFeedback.selectionClick();
          state.toggleBought(item.id);
        },
        controlAffinity: ListTileControlAffinity.leading,
        activeColor: c.olive,
        checkColor: c.onOlive,
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        title: AnimatedDefaultTextStyle(
          duration: duration,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            decoration: item.bought ? TextDecoration.lineThrough : null,
            color: item.bought ? c.textMuted : c.textPrimary,
          ),
          child: Text(item.name),
        ),
        subtitle: item.measure.isEmpty
            ? null
            : AnimatedOpacity(
                duration: duration,
                opacity: item.bought ? 0.72 : 1.0,
                child: Text(
                  item.measure,
                  style: TextStyle(
                    fontSize: 12,
                    color: item.bought ? c.textMuted : c.textSecondary,
                  ),
                ),
              ),
      ),
    );
  }
}

class _EmptyShopping extends StatelessWidget {
  const _EmptyShopping({super.key});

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
                color: c.oliveTint,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.shopping_basket_outlined,
                size: 36,
                color: c.onOliveTint,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Daftar belanja masih kosong.\n'
              'Tambahkan bahan dari halaman detail resep\n'
              'atau ketik kebutuhan Anda di atas.',
              textAlign: TextAlign.center,
              style: TextStyle(color: c.textSecondary, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}
