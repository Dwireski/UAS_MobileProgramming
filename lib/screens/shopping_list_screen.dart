import 'package:flutter/material.dart';

import '../models/shopping_item.dart';
import '../state/app_state.dart';

enum _ShoppingMenu { clearBought, clearAll }

/// Halaman daftar belanja: bahan dari resep dan catatan manual, dengan
/// ceklis, indikator kemajuan, geser untuk menghapus, dan pembersihan massal.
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

          // Kelompokkan item berdasarkan resep asalnya.
          final groups = <String, List<ShoppingItem>>{};
          for (final item in items) {
            groups
                .putIfAbsent(item.mealName ?? 'Tambahan Manual', () => [])
                .add(item);
          }

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _addManual(),
                  decoration: InputDecoration(
                    hintText: 'Tambah kebutuhan dapur...',
                    prefixIcon: const Icon(Icons.add_shopping_cart),
                    suffixIcon: IconButton(
                      tooltip: 'Tambah',
                      icon: const Icon(Icons.add),
                      onPressed: _addManual,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(28),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
              ),
              if (items.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$bought dari ${items.length} item sudah dibeli',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 6),
                      LinearProgressIndicator(value: bought / items.length),
                    ],
                  ),
                ),
              Expanded(
                child: items.isEmpty
                    ? const _EmptyShopping()
                    : ListView(
                        children: [
                          for (final entry in groups.entries) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                              child: Text(
                                entry.key,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleSmall
                                    ?.copyWith(
                                      color:
                                          Theme.of(context).colorScheme.primary,
                                    ),
                              ),
                            ),
                            for (final item in entry.value)
                              _ShoppingTile(item: item, state: _state),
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
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: Icon(Icons.delete_outline, color: scheme.onError),
      ),
      onDismissed: (_) => state.removeItem(item.id),
      child: CheckboxListTile(
        value: item.bought,
        onChanged: (_) => state.toggleBought(item.id),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          item.name,
          style: TextStyle(
            decoration: item.bought ? TextDecoration.lineThrough : null,
            color: item.bought ? Theme.of(context).disabledColor : null,
          ),
        ),
        subtitle: item.measure.isEmpty ? null : Text(item.measure),
      ),
    );
  }
}

class _EmptyShopping extends StatelessWidget {
  const _EmptyShopping();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 12),
            const Text(
              'Daftar belanja masih kosong.\n'
              'Tambahkan bahan dari halaman detail resep\n'
              'atau ketik kebutuhan Anda di atas.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
