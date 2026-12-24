import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/navigation/ui/widgets/main_bottom_navigation.dart';

@RoutePage()
class MainTabsPage extends StatelessWidget {
  const MainTabsPage({super.key});

  static const routePath = '/home';

  @override
  Widget build(BuildContext context) {
    return AutoTabsRouter(
      homeIndex: 0,
      routes: const [NewsRoute(), FavouritesRoute(), MenuRoute()],
      builder: (context, child) {
        final tabsRouter = AutoTabsRouter.of(context);
        return Scaffold(
          backgroundColor: Colors.white,
          body: Stack(
            fit: StackFit.expand,
            children: [
              child,
              Align(
                alignment: Alignment.bottomCenter,
                child: MainBottomNavigation(
                  activeIndex: tabsRouter.activeIndex,
                  onSelected: (index) {
                    if (index == tabsRouter.activeIndex) return;
                    FocusManager.instance.primaryFocus?.unfocus();
                    tabsRouter.setActiveIndex(index);
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
