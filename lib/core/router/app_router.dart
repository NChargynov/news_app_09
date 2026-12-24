import 'package:auto_route/auto_route.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/feature/auth/ui/page/login_page.dart';
import 'package:news_app/feature/news/ui/page/news_details_page.dart';
import 'package:news_app/feature/news/ui/page/news_page.dart';
import 'package:news_app/navigation/ui/page/favourites_page.dart';
import 'package:news_app/navigation/ui/page/main_tabs_page.dart';
import 'package:news_app/navigation/ui/page/menu_page.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
@lazySingleton
class AppRouter extends RootStackRouter {
  late final routerConfig = config(
    deepLinkBuilder: (link) {
      // The details page needs the article selected in the feed.
      if (link.matches.any((match) => match.name == NewsDetailsRoute.name)) {
        return DeepLink.defaultPath;
      }
      return link;
    },
  );

  @override
  List<AutoRoute> get routes => [
    AutoRoute(
      page: LoginRoute.page,
      path: LoginPage.routePath,
      initial: true,
      fullMatch: true,
    ),
    AutoRoute(
      page: MainTabsRoute.page,
      path: MainTabsPage.routePath,
      children: [
        AutoRoute(
          page: NewsRoute.page,
          path: NewsPage.routePath,
          initial: true,
        ),
        AutoRoute(page: FavouritesRoute.page, path: FavouritesPage.routePath),
        AutoRoute(page: MenuRoute.page, path: MenuPage.routePath),
      ],
    ),
    AutoRoute(page: NewsDetailsRoute.page, path: NewsDetailsPage.routePath),
  ];
}
