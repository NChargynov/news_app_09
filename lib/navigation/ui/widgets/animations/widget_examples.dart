import 'package:flutter/material.dart';

import 'animated_list_example.dart';
import 'example_card.dart';

class WidgetExamples extends StatefulWidget {
  const WidgetExamples({super.key});

  @override
  State<WidgetExamples> createState() => _WidgetExamplesState();
}

class _WidgetExamplesState extends State<WidgetExamples>
    with SingleTickerProviderStateMixin {
  static const duration = Duration(milliseconds: 600);
  late final menuIcon = AnimationController(vsync: this, duration: duration);
  int count = 0;
  bool expanded = false;
  bool shifted = false;
  bool padded = false;
  bool highlighted = false;
  bool complete = false;

  @override
  void dispose() {
    menuIcon.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ExampleCard(
          'AnimatedSwitcher',
          onPlay: () => setState(() => count++),
          child: AnimatedSwitcher(
            duration: duration,
            // Новый ключ сообщает Flutter, что число нужно заменить.
            child: Text(
              '$count',
              key: ValueKey(count),
              style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        ExampleCard(
          'AnimatedSize',
          onPlay: () => setState(() => expanded = !expanded),
          child: AnimatedSize(
            alignment: Alignment.topCenter,
            duration: duration,
            child: Text(
              expanded
                  ? 'Подробнее о новости\n\nЗдесь появляется полный текст. Высота блока плавно меняется вместе с содержимым.'
                  : 'Подробнее о новости',
            ),
          ),
        ),
        ExampleCard(
          'AnimatedSlide',
          onPlay: () => setState(() => shifted = !shifted),
          child: AnimatedSlide(
            duration: duration,
            curve: Curves.easeOut,
            offset: Offset(shifted ? 0.45 : -0.45, 0),
            child: const Card.filled(
              child: Padding(
                padding: EdgeInsets.all(12),
                child: Text('Новости'),
              ),
            ),
          ),
        ),
        ExampleCard(
          'AnimatedPadding',
          onPlay: () => setState(() => padded = !padded),
          child: ColoredBox(
            color: const Color(0xFFDDEBFF),
            child: AnimatedPadding(
              padding: EdgeInsets.all(padded ? 24 : 6),
              duration: duration,
              child: const Icon(Icons.photo, color: Colors.blue, size: 40),
            ),
          ),
        ),
        ExampleCard(
          'AnimatedDefaultTextStyle',
          onPlay: () => setState(() => highlighted = !highlighted),
          child: AnimatedDefaultTextStyle(
            duration: duration,
            style: TextStyle(
              fontFamily: 'Montserrat',
              fontSize: highlighted ? 32 : 18,
              color: highlighted ? Colors.deepPurple : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
            child: const Text('Привет!'),
          ),
        ),
        ExampleCard(
          'AnimatedIcon',
          onPlay: () {
            if (menuIcon.isCompleted) {
              menuIcon.reverse();
            } else {
              menuIcon.forward();
            }
          },
          child: AnimatedIcon(
            icon: AnimatedIcons.menu_close,
            progress: menuIcon,
            size: 40,
          ),
        ),
        const AnimatedListExample(),
        ExampleCard(
          'TweenAnimationBuilder',
          onPlay: () => setState(() => complete = !complete),
          child: TweenAnimationBuilder<double>(
            duration: const Duration(seconds: 1),
            tween: Tween(end: complete ? 100.0 : 50.0),
            builder: (_, value, _) => Text(
              '${value.round()}%',
              style: const TextStyle(fontSize: 32, color: Colors.teal),
            ),
          ),
        ),
      ],
    );
  }
}
