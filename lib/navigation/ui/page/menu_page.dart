import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:news_app/navigation/ui/widgets/animations/controller_examples.dart';
import 'package:news_app/navigation/ui/widgets/animations/effect_examples.dart';
import 'package:news_app/navigation/ui/widgets/animations/widget_examples.dart';
import 'package:news_app/navigation/ui/widgets/wave_animation.dart';

@RoutePage()
class MenuPage extends StatefulWidget {
  const MenuPage({super.key});

  static const routePath = 'menu';

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  bool _animated = false;

  @override
  Widget build(BuildContext context) {
    final tabs = TabsRouterScope.of(context, watch: true)?.controller;
    return Scaffold(
      body: SafeArea(
        minimum: const EdgeInsets.only(bottom: 100),
        child: TickerMode(
          enabled: tabs == null || tabs.current == context.routeData,
          child: DefaultTabController(
            length: 4,
            child: Column(
              children: [
                const TabBar(
                  isScrollable: true,
                  tabAlignment: TabAlignment.start,
                  labelPadding: EdgeInsets.symmetric(horizontal: 8),
                  tabs: [
                    Tab(text: 'Основы'),
                    Tab(text: 'Виджеты'),
                    Tab(text: 'Контроллер'),
                    Tab(text: 'Эффекты'),
                  ],
                ),
                Expanded(
                  child: TabBarView(
                    children: [
                      _basics(),
                      const WidgetExamples(),
                      const ControllerExamples(),
                      const EffectExamples(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _basics() => SingleChildScrollView(
    child: Column(
      children: [
        SizedBox(
          height: 140,
          child: Lottie.asset("assets/animation/cosmic_cat.json"),
        ),
        ElevatedButton(
          onPressed: () {
            setState(() {
              _animated = !_animated;
            });
          },
          child: Text("Анимация"),
        ),
        const SizedBox(height: 10),
        WaveAnimation(raised: _animated),
        AnimatedAlign(
          curve: Curves.easeOutBack,
          alignment: _animated ? Alignment.centerLeft : Alignment.centerRight,
          duration: Duration(milliseconds: 800),
          child: Icon(Icons.open_with, size: 80),
        ),
        AnimatedContainer(
          width: _animated ? 110 : 50,
          height: _animated ? 50 : 110,
          duration: Duration(milliseconds: 800),
          decoration: BoxDecoration(
            color: _animated
                ? const Color(0xFF27AE60)
                : const Color(0xFFF2994A),
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        SizedBox(height: 10),
        AnimatedRotation(
          curve: Curves.easeOutCubic,
          turns: _animated ? 0.5 : 0,
          duration: Duration(milliseconds: 800),
          child: Container(
            color: Colors.red,
            width: 50,
            height: 40,
            child: Icon(Icons.auto_awesome),
          ),
        ),
        SizedBox(height: 10),
        AnimatedScale(
          curve: Curves.easeOutCubic,
          scale: _animated ? 1 : 0.5,
          duration: Duration(milliseconds: 800),
          child: Container(color: Colors.green, height: 100, width: 100),
        ),
        SizedBox(height: 10),
        AnimatedCrossFade(
          firstChild: Container(
            color: Color(0xFFEB5757),
            child: Icon(Icons.person_outline, size: 40),
          ),
          secondChild: Container(
            color: Color(0xFF56CCF2),
            child: Icon(Icons.check_circle_outline, size: 40),
          ),
          crossFadeState: _animated
              ? CrossFadeState.showFirst
              : CrossFadeState.showSecond,
          duration: Duration(milliseconds: 800),
        ),
        SizedBox(height: 10),
        AnimatedOpacity(
          opacity: _animated ? 1 : 0,
          duration: Duration(milliseconds: 800),
          child: Icon(Icons.visibility_outlined, size: 50),
        ),
      ],
    ),
  );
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
