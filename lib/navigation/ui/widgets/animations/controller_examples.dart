import 'dart:math';

import 'package:flutter/material.dart';

import 'controller_example.dart';

class ControllerExamples extends StatelessWidget {
  const ControllerExamples({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ControllerExample(
          'Bounce · Прыжок',
          builder: (t) => SizedBox(
            height: 100,
            child: Transform.translate(
              offset: Offset(0, 60 * Curves.bounceOut.transform(t)),
              child: const Align(
                alignment: Alignment.topCenter,
                child: Icon(
                  Icons.sports_basketball,
                  size: 40,
                  color: Colors.orange,
                ),
              ),
            ),
          ),
        ),
        ControllerExample(
          'Shake · Ошибка',
          builder: (t) => Transform.translate(
            // С каждым колебанием сдвиг уменьшается.
            offset: Offset(14 * sin(8 * pi * t) * (1 - t), 0),
            child: const InputDecorator(
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                errorText: 'Неверный пароль',
              ),
              child: Text('••••••••'),
            ),
          ),
        ),
        ControllerExample(
          'Pulse · Пульсация',
          builder: (t) => Transform.scale(
            scale: 1 + 0.25 * sin(4 * pi * t),
            child: const Icon(Icons.favorite, size: 52, color: Colors.pink),
          ),
        ),
        ControllerExample(
          'Staggered · По очереди',
          builder: (t) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // У каждой карточки свой отрезок времени внутри одной анимации.
              for (int i = 0; i < 3; i++)
                Opacity(
                  opacity: Interval(i * 0.3, i * 0.3 + 0.4).transform(t),
                  child: Card.filled(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text('${i + 1}'),
                    ),
                  ),
                ),
            ],
          ),
        ),
        ControllerExample(
          'Wave · Загрузка',
          builder: (t) => Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [for (int i = 0; i < 3; i++) _dot(i, t)],
          ),
        ),
      ],
    );
  }

  Widget _dot(int index, double t) {
    final start = index * 0.2;
    final progress = Interval(start, start + 0.6).transform(t);
    return Transform.translate(
      offset: Offset(0, -14 * sin(pi * progress)),
      child: const Icon(Icons.circle, size: 24, color: Colors.indigo),
    );
  }
}
