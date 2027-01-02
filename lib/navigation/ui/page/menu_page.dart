import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

@RoutePage()
class MenuPage extends StatelessWidget {
  const MenuPage({super.key});

  static const routePath = 'menu';

  @override
  Widget build(BuildContext context) {
    final tabs = TabsRouterScope.of(context, watch: true)?.controller;
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.only(bottom: 100),
        child: TickerMode(
          enabled: tabs == null || tabs.current == context.routeData,
          child: Center(
            child: Column(
              children: [
                const _CatAnimation(),
                Expanded(
                  child: Lottie.asset("assets/animation/champions.json"),
                ),
                Expanded(
                  child: Lottie.asset("assets/animation/cosmic_cat.json"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CatAnimation extends StatefulWidget {
  const _CatAnimation();

  @override
  State<_CatAnimation> createState() => _CatAnimationState();
}

class _CatAnimationState extends State<_CatAnimation>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status == AnimationStatus.completed) setState(() {});
    });

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.isCompleted) return const SizedBox.shrink();

    return Expanded(
      child: Lottie.asset(
        'assets/animation/cat_lottie.json',
        controller: _controller,
        onLoaded: (composition) => _controller
          ..duration = composition.duration
          ..forward(),
      ),
    );
  }
}
