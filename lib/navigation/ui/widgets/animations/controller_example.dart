import 'package:flutter/material.dart';

import 'example_card.dart';

// Каждый пример получает свой контроллер. При нажатии он идёт от 0 до 1.
class ControllerExample extends StatefulWidget {
  const ControllerExample(this.title, {super.key, required this.builder});

  final String title;
  final Widget Function(double progress) builder;

  @override
  State<ControllerExample> createState() => _ControllerExampleState();
}

class _ControllerExampleState extends State<ControllerExample>
    with SingleTickerProviderStateMixin {
  late final controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
    value: 1,
  );

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExampleCard(
      widget.title,
      onPlay: () => controller.forward(from: 0),
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, _) => widget.builder(controller.value),
      ),
    );
  }
}
