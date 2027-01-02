import 'package:flutter/material.dart';

import 'controller_example.dart';
import 'progress_painter.dart';
import 'rive_rating.dart';
import 'spring_example.dart';

class EffectExamples extends StatelessWidget {
  const EffectExamples({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ControllerExample(
          'CustomPainter',
          builder: (t) => CustomPaint(
            painter: ProgressPainter(t),
            child: SizedBox.square(
              dimension: 108,
              child: Center(
                child: Text(
                  '${(100 * t).round()}%',
                  style: const TextStyle(fontSize: 21),
                ),
              ),
            ),
          ),
        ),
        const SpringExample(),
        ControllerExample(
          'Shimmer · Загрузка',
          builder: (t) => ShaderMask(
            blendMode: BlendMode.srcIn,
            // Светлая полоса проходит слева направо.
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment(-3 + 4 * t, 0),
              end: Alignment(-1 + 4 * t, 0),
              colors: const [
                Color(0xFFC3CDDE),
                Colors.white,
                Color(0xFFC3CDDE),
              ],
            ).createShader(bounds),
            child: const ListTile(
              leading: Icon(Icons.image, size: 48),
              title: Divider(height: 24, thickness: 12),
              subtitle: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: 0.65,
                child: Divider(height: 24, thickness: 12),
              ),
            ),
          ),
        ),
        const RiveRating(),
      ],
    );
  }
}
