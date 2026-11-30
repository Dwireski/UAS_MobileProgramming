import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/shopping_item.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';

enum _ShoppingMenu { clearBought, clearAll }

/// Halaman daftar belanja bergaya "Warm Culinary Editorial":
/// bahan dari resep dan catatan manual, ceklis, indikator kemajuan, geser
/// untuk menghapus, serta pembersihan massal.
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final AppState _state = AppState.instance;
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _addManual() async {
    final text = _controller.text;
    _controller.clear();
    await _state.addManualItem(text);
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
        _state.clearBought();
      case _ShoppingMenu.clearAll:
        _confirmClearAll();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.culinary;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Belanja'),
        actions: [
          PopupMenuButton<_ShoppingMenu>(
            tooltip: 'Menu',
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
                child: Container(
                  padding: const EdgeInsets.only(left: 14, right: 6),
                  decoration: BoxDecoration(
                    color: c.surfaceLow,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: c.border),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_shopping_cart_rounded,
                        color: c.terracotta,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => _addManual(),
                          decoration: InputDecoration(
                            hintText: 'Tambah kebutuhan dapur...',
                            hintStyle: TextStyle(
                              color: c.textMuted,
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                          ),
                        ),
                      ),
                      Material(
                        color: c.terracotta,
                        shape: const CircleBorder(),
                        child: IconButton(
                          tooltip: 'Tambah',
                          icon: const Icon(Icons.add_rounded,
                              color: Colors.white),
                          onPressed: _addManual,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (items.isNotEmpty)
                Padding(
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
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      builder: (context, animatedProgress, _) {
                        final animPct = (animatedProgress * 100).round();
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  '$bought dari ${items.length} item sudah dibeli',
                                  style: theme.textTheme.titleSmall,
                                ),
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
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: animatedProgress,
                                minHeight: 7,
                                backgroundColor: c.surfaceContainer,
                                valueColor:
                                    AlwaysStoppedAnimation<Color>(c.olive),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? const _EmptyShopping()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                        children: [
                          for (final entry in groups.entries) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(2, 12, 2, 8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(
                                          entry.key == 'Tambahan Manual'
                                              ? Icons.edit_note_rounded
                                              : Icons.restaurant_rounded,
                                          size: 17,
                                          color: c.terracotta,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            entry.key,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.headlineSmall
                                                ?.copyWith(fontSize: 17),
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
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      '${entry.value.length} bahan',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: c.terracotta,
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
                                  for (var i = 0;
                                      i < entry.value.length;
                                      i++) ...[
                                    _ShoppingTile(
                                      item: entry.value[i],
                                      state: _state,
                                    ),
                                    if (i < entry.value.length - 1)
                                      Divider(height: 1, color: c.border),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
            ],
          );
        },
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
        checkboxShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(6),
        ),
        title: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 200),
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
                duration: const Duration(milliseconds: 200),
                opacity: item.bought ? 0.65 : 1.0,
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
  const _EmptyShopping();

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
                color: c.olive,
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
