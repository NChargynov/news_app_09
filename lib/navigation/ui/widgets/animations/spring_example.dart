import 'package:flutter/material.dart';
import 'package:flutter/physics.dart';

import 'example_card.dart';

class SpringExample extends StatefulWidget {
  const SpringExample({super.key});

  @override
  State<SpringExample> createState() => _SpringExampleState();
}

class _SpringExampleState extends State<SpringExample>
    with SingleTickerProviderStateMixin {
  // Пружина может выходить за пределы от 0 до 1.
  late final controller = AnimationController.unbounded(vsync: this);

  void play() {
    const spring = SpringDescription(mass: 1, stiffness: 180, damping: 8);
    // Начальная позиция, конечная позиция, скорость.
    controller.animateWith(SpringSimulation(spring, -80, 0, 0));
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExampleCard(
      'SpringSimulation',
      onPlay: play,
      child: AnimatedBuilder(
        animation: controller,
        builder: (_, child) => Transform.translate(
          offset: Offset(controller.value, 0),
          child: child,
        ),
        child: const Icon(
          Icons.rocket_launch,
          size: 48,
          color: Colors.deepOrange,
        ),
      ),
    );
  }
}
