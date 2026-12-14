import 'package:flutter/material.dart';

class Item {
  const Item(this.name, this.note);
  final String name;
  final String note;
}

class ShoppingListDemo extends StatefulWidget {
  const ShoppingListDemo({super.key});

  @override
  State<ShoppingListDemo> createState() => _ShoppingListDemoState();
}

class _ShoppingListDemoState extends State<ShoppingListDemo> {
  final _listKey = GlobalKey<AnimatedListState>();
  final _controller = TextEditingController();
  final _items = <Item>[
    const Item('Milk', '2 litres'),
    const Item('Bread', 'whole wheat'),
    const Item('Rice', '1 kg'),
  ];
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _items.insert(0, Item(text, 'just added'));
    _listKey.currentState!
        .insertItem(0, duration: const Duration(milliseconds: 350));
    _controller.clear();
    setState(() {}); // refreshes the counter
  }

  void _remove(int index) {
    final removed = _items.removeAt(index);
    _listKey.currentState!.removeItem(
      index,
      (context, animation) => _buildTile(removed, animation, removing: true),
      duration: const Duration(milliseconds: 300),
    );
    setState(() {});
  }

  Future<void> _clearAll() async {
    if (_clearing) return;
    _clearing = true;
    try {
      while (_items.isNotEmpty) {
        _remove(0);
        await Future.delayed(const Duration(milliseconds: 80));
        if (!mounted) return;
      }
    } finally {
      _clearing = false;
    }
  }

  Widget _buildTile(Item item, Animation<double> animation,
      {bool removing = false}) {
    final tile = Card(
      child: ListTile(
        title: Text(item.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _remove(_items.indexOf(item)),
              ),
      ),
    );

    if (removing) {
      // leaves: fades and shrinks, no slide
      return SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: tile),
      );
    }
    // arrives: slides in from the right
    return SizeTransition(
      sizeFactor: animation,
      child: SlideTransition(
        position: animation.drive(
          Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
              .chain(CurveTween(curve: Curves.easeOut)),
        ),
        child: tile,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          TextButton(onPressed: _clearAll, child: const Text('Clear all')),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: 'Add an item…',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    onSubmitted: (_) => _add(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _add, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                AnimatedList(
                  key: _listKey,
                  initialItemCount: _items.length,
                  itemBuilder: (context, index, animation) =>
                      _buildTile(_items[index], animation),
                ),
                if (_items.isEmpty)
                  const Center(child: Text('Your list is empty. Add something above.')),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).colorScheme.primary),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '$n ${n == 1 ? 'item' : 'items'}',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}