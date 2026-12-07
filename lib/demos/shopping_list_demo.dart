import 'package:material_ui/material_ui.dart';

class _ShoppingItem {
  const _ShoppingItem(this.name, this.note);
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
  final _gridKey = GlobalKey<AnimatedGridState>();
  final _controller = TextEditingController();

  final List<_ShoppingItem> _items = [
    const _ShoppingItem('Milk', '2 litres'),
    const _ShoppingItem('Bread', 'whole wheat'),
    const _ShoppingItem('Rice', '1 kg'),
  ];

  bool _useGrid = false;
  bool _clearing = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addItem() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    setState(() => _items.insert(0, _ShoppingItem(text, 'just added')));
    if (_useGrid) {
      _gridKey.currentState
          ?.insertItem(0, duration: const Duration(milliseconds: 300));
    } else {
      _listKey.currentState
          ?.insertItem(0, duration: const Duration(milliseconds: 300));
    }
  }

  void _removeItem(int index) {
    if (index < 0 || index >= _items.length) return;
    late _ShoppingItem removed;
    setState(() => removed = _items.removeAt(index));
    if (_useGrid) {
      _gridKey.currentState?.removeItem(
        index,
        (context, animation) =>
            _buildRow(removed, animation, removing: true),
        duration: const Duration(milliseconds: 260),
      );
    } else {
      _listKey.currentState?.removeItem(
        index,
        (context, animation) =>
            _buildRow(removed, animation, removing: true),
        duration: const Duration(milliseconds: 260),
      );
    }
  }

  Future<void> _clearAll() async {
    if (_clearing || _items.isEmpty) return;
    _clearing = true;
    while (mounted && _items.isNotEmpty) {
      _removeItem(0);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    _clearing = false;
  }

  Widget _buildRow(
    _ShoppingItem item,
    Animation<double> animation, {
    bool removing = false,
  }) {
    final card = Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: const Icon(Icons.radio_button_unchecked),
        title: Text(item.name),
        subtitle: Text(removing ? 'removing…' : item.note),
        trailing: removing
            ? null
            : IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => _removeItem(_items.indexOf(item)),
              ),
      ),
    );

    if (removing) {
      return SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: card),
      );
    }

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOut)),
      child: FadeTransition(opacity: animation, child: card),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _items.length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: _useGrid ? 'Switch to list' : 'Switch to 2-col grid',
            icon: Icon(_useGrid ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _useGrid = !_useGrid),
          ),
          TextButton(
            onPressed: count > 0 ? _clearAll : null,
            child: const Text('Clear all'),
          ),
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
                    onSubmitted: (_) => _addItem(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(onPressed: _addItem, child: const Text('Add')),
              ],
            ),
          ),
          Expanded(
            child: _useGrid
                ? AnimatedGrid(
                    key: _gridKey,
                    initialItemCount: _items.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 2.0,
                    ),
                    itemBuilder: (context, index, animation) =>
                        _buildRow(_items[index], animation),
                  )
                : AnimatedList(
                    key: _listKey,
                    initialItemCount: _items.length,
                    itemBuilder: (context, index, animation) =>
                        _buildRow(_items[index], animation),
                  ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(color: Theme.of(context).dividerColor),
              ),
            ),
            child: Text(
              count == 0
                  ? 'List is empty — add something above!'
                  : '$count ${count == 1 ? 'item' : 'items'}',
            ),
          ),
        ],
      ),
    );
  }
}
