import 'package:flutter/material.dart';

import 'example_card.dart';

class AnimatedListExample extends StatefulWidget {
  const AnimatedListExample({super.key});

  @override
  State<AnimatedListExample> createState() => _AnimatedListExampleState();
}

class _AnimatedListExampleState extends State<AnimatedListExample> {
  final listKey = GlobalKey<AnimatedListState>();
  final items = ['Новость 1', 'Новость 2'];

  void addItem() {
    final index = items.length;
    setState(() => items.add('Новость ${index + 1}'));
    listKey.currentState!.insertItem(index);
  }

  void removeItem() {
    final index = items.length - 1;
    final title = items.last;
    setState(() => items.removeLast());
    listKey.currentState!.removeItem(
      index,
      (_, animation) => row(title, animation),
    );
  }

  Widget row(String title, Animation<double> animation) {
    return SizeTransition(
      sizeFactor: animation,
      child: ListTile(
        dense: true,
        leading: const Icon(Icons.article_outlined),
        title: Text(title),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ExampleCard(
      'AnimatedList',
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton.filledTonal(
                tooltip: 'Удалить новость',
                onPressed: items.isEmpty ? null : removeItem,
                icon: const Icon(Icons.remove),
              ),
              const SizedBox(width: 12),
              IconButton.filledTonal(
                tooltip: 'Добавить новость',
                onPressed: addItem,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          AnimatedList(
            key: listKey,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            initialItemCount: items.length,
            itemBuilder: (_, index, animation) => row(items[index], animation),
          ),
        ],
      ),
    );
  }
}
