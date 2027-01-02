import 'package:flutter/material.dart';
import 'package:rive/rive.dart' as rive;

import 'example_card.dart';

class RiveRating extends StatefulWidget {
  const RiveRating({super.key});

  @override
  State<RiveRating> createState() => _RiveRatingState();
}

class _RiveRatingState extends State<RiveRating> {
  // Пример из пакета Rive. Реакция на касание задана внутри файла.
  final loader = rive.FileLoader.fromAsset(
    'assets/animation/rating.riv',
    riveFactory: rive.Factory.flutter,
  );

  @override
  void dispose() {
    loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ExampleCard(
      'Rive · Нажми на звезду',
      child: SizedBox(
        height: 104,
        width: 360,
        child: rive.RiveWidgetBuilder(
          fileLoader: loader,
          builder: (_, state) => switch (state) {
            rive.RiveLoading() => const Center(
              child: CircularProgressIndicator(),
            ),
            rive.RiveLoaded() => ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: rive.RiveWidget(
                controller: state.controller,
                fit: rive.Fit.cover,
              ),
            ),
            rive.RiveFailed() => const Center(
              child: Text('Не удалось загрузить рейтинг'),
            ),
          },
        ),
      ),
    );
  }
}
