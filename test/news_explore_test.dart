import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';
import 'package:news_app/feature/auth/ui/page/login_page.dart';
import 'package:news_app/feature/auth/ui/page/splash_page.dart';
import 'package:news_app/feature/news/data/model/news_article_model.dart';
import 'package:news_app/feature/news/domain/repo/news_repo.dart';
import 'package:news_app/feature/news/domain/usecase/get_news_articles_use_case.dart';
import 'package:news_app/feature/news/ui/bloc/news_bloc.dart';
import 'package:news_app/feature/news/ui/page/news_details_page.dart';
import 'package:news_app/feature/news/ui/page/news_page.dart';
import 'package:news_app/feature/news/ui/widgets/news_tile.dart';
import 'package:news_app/main.dart';
import 'package:news_app/navigation/ui/page/favourites_page.dart';
import 'package:news_app/navigation/ui/page/menu_page.dart';
import 'package:news_app/navigation/ui/widgets/main_bottom_navigation.dart';

class _NewsRepo implements NewsRepo {
  int requests = 0;

  @override
  Future<List<NewsArticleModel>> getNewsArticles() async {
    requests++;
    return List.generate(
      9,
      (index) => NewsArticleModel(
        title: 'Article ${index + 1}',
        author: 'Author ${index + 1}',
        description: 'Description ${index + 1}',
        content: 'Content ${index + 1}',
        url: 'https://example.com/articles/${index + 1}',
        publishedAt: '2026-12-19T14:30:00Z',
      ),
    );
  }
}

class _AuthRepo implements AuthRepo {
  @override
  Future<String?> readAccessToken() async => null;

  @override
  Future<bool> auth(String login, String password) async =>
      login == 'reader' && password == 'correct password';
}

void main() {
  late AppRouter router;
  late _NewsRepo repo;

  setUp(() async {
    addTearDown(getIt.reset);
    FlutterSecureStorage.setMockInitialValues({});
    await setupServiceLocator();
    router = getIt<AppRouter>();
    expect(getIt<AppRouter>(), same(router));

    repo = _NewsRepo();
    await getIt.unregister<NewsBloc>();
    getIt.registerFactory(
      () =>
          NewsBloc(getNewsArticlesUseCase: GetNewsArticlesUseCase(repo: repo)),
    );
  });

  Future<void> pumpFeed(WidgetTester tester) async {
    FlutterSecureStorage.setMockInitialValues({'access_token': 'test-token'});
    await tester.pumpWidget(MyApp(router: router));
    await tester.pumpAndSettle();
  }

  testWidgets(
    'saved token opens the feed without keeping splash on the stack',
    (tester) async {
      await pumpFeed(tester);
      expect(router.topRoute.name, NewsRoute.name);
      expect(router.stack.single.routeData.name, MainTabsRoute.name);
      expect(find.byType(LoginPage), findsNothing);
    },
  );

  testWidgets('blank token cannot open the feed via a startup link', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'access_token': '   '});
    tester.platformDispatcher.defaultRouteNameTestValue = '/home';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);
    await tester.pumpWidget(MyApp(router: router));
    await tester.pumpAndSettle();
    expect(router.stack.single.routeData.name, LoginRoute.name);
    expect(repo.requests, 0);
  });

  testWidgets('splits the response and filters within the original sections', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 1360);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpFeed(tester);
    expect(router.topRoute.name, NewsRoute.name);

    final rows = find.byWidgetPredicate(
      (widget) =>
          widget is ListView && widget.scrollDirection == Axis.horizontal,
    );
    expect(rows, findsNWidgets(3));
    expect(find.text('Trending'), findsOneWidget);
    expect(find.text('New releases'), findsOneWidget);
    expect(find.text('Selected for you'), findsOneWidget);

    for (var index = 0; index < 3; index++) {
      final firstTile = tester.widget<NewsTile>(
        find
            .descendant(of: rows.at(index), matching: find.byType(NewsTile))
            .first,
      );
      expect(firstTile.article.title, 'Article ${index * 3 + 1}');
      expect(firstTile.featured, index == 0);
      expect(
        tester
            .getTopLeft(
              find
                  .descendant(
                    of: rows.at(index),
                    matching: find.byType(NewsCover),
                  )
                  .first,
            )
            .dy,
        [369, 689, 999][index],
      );
    }

    await tester.drag(rows.first, const Offset(-180, 0));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Article 3'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Article 5');
    await tester.pumpAndSettle();
    expect(rows, findsOneWidget);
    expect(find.text('New releases'), findsOneWidget);
    final article = find.descendant(
      of: find.byType(NewsTile),
      matching: find.text('Article 5'),
    );
    expect(article, findsOneWidget);

    tester.view.physicalSize = const Size(375, 812);
    await tester.pumpAndSettle();
    final sourceHero = tester.widget<Hero>(find.byType(Hero));
    await tester.tap(article);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final inFlightCover = find.byType(NewsCover);
    expect(inFlightCover, findsOneWidget);
    expect(tester.getSize(inFlightCover).width, inExclusiveRange(100, 200));
    await tester.pumpAndSettle();
    final details = find.byType(NewsDetailsPage);
    expect(router.current.name, NewsDetailsRoute.name);
    expect(find.byType(MainBottomNavigation), findsNothing);
    final detailHero = find.descendant(
      of: details,
      matching: find.byType(Hero),
    );
    expect(tester.widget<Hero>(detailHero).tag, sourceHero.tag);
    expect(tester.getTopLeft(detailHero), const Offset(87.5, 170));
    expect(tester.getSize(detailHero), const Size(200, 300));
    expect(find.text('Author 5'), findsOneWidget);
    expect(find.text('Description 5\n\nContent 5'), findsOneWidget);
    expect(find.text('Description 1'), findsNothing);
    expect(find.text('example.com'), findsOneWidget);
    expect(find.text('December 19'), findsOneWidget);
    expect(find.text('14:30'), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Close details'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    expect(inFlightCover, findsOneWidget);
    expect(tester.getSize(inFlightCover).width, inExclusiveRange(100, 200));
    await tester.pumpAndSettle();
    expect(router.topRoute.name, NewsRoute.name);
    expect(details, findsNothing);
    expect(article, findsOneWidget);
    expect(repo.requests, 1);
  });

  testWidgets('system back restores the feed scroll position', (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpFeed(tester);
    final feed = find.byType(CustomScrollView);
    await tester.drag(feed, const Offset(0, -450));
    await tester.pumpAndSettle();
    final title = find.text('Article 5');
    expect(title.hitTestable(), findsOneWidget);
    final previousPosition = tester.getTopLeft(title);

    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(router.current.name, NewsDetailsRoute.name);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(router.topRoute.name, NewsRoute.name);
    expect(tester.getTopLeft(title), previousPosition);
    expect(repo.requests, 1);
  });

  testWidgets('an incoming details URL without arguments opens login', (
    tester,
  ) async {
    tester.platformDispatcher.defaultRouteNameTestValue = '/news/details';
    addTearDown(tester.platformDispatcher.clearDefaultRouteNameTestValue);

    await tester.pumpWidget(MyApp(router: router));
    await tester.pumpAndSettle();

    expect(router.topRoute.name, LoginRoute.name);
    expect(find.byType(LoginPage), findsOneWidget);
    expect(find.byType(NewsDetailsPage), findsNothing);
  });

  testWidgets('login shows a failure and replaces the route on success', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.defaultRouteNameTestValue = '/';
    await getIt.unregister<AuthRepo>();
    getIt.registerSingleton<AuthRepo>(_AuthRepo());

    await tester.pumpWidget(MyApp(router: router));
    await tester.pump();
    expect(find.byType(SplashPage), findsOneWidget);
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    final submit = find.widgetWithText(FilledButton, 'Войти');
    expect(tester.getCenter(find.byType(Form)), const Offset(187.5, 406));

    await tester.enterText(fields.first, ' reader ');
    await tester.enterText(fields.last, 'wrong password');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Авторизация не пройдена'), findsOneWidget);
    expect(router.topRoute.name, LoginRoute.name);

    await tester.enterText(fields.last, 'correct password');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(router.topRoute.name, NewsRoute.name);
    expect(find.byType(LoginPage), findsNothing);
    expect(router.stack.map((page) => page.routeData.name), [
      MainTabsRoute.name,
    ]);
  });

  testWidgets('bottom navigation opens all tabs and keeps the feed search', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(375, 812);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpFeed(tester);

    final nav = find.byType(MainBottomNavigation);
    final explore = find.bySemanticsLabel('Explore');
    final favourite = find.bySemanticsLabel('Favourite');
    final menu = find.bySemanticsLabel('Menu');
    Finder iconIn(Finder item) =>
        find.descendant(of: item, matching: find.byType(SvgPicture));

    expect(tester.getRect(nav), const Rect.fromLTWH(0, 712, 375, 100));
    expect(tester.getRect(explore), const Rect.fromLTWH(30, 737, 155, 50));
    expect(
      tester.getRect(iconIn(explore)),
      const Rect.fromLTWH(50, 747, 30, 30),
    );

    await tester.enterText(find.byType(TextField), 'Article 5');
    await tester.pumpAndSettle();
    await tester.tap(favourite);
    await tester.pumpAndSettle();
    expect(router.topRoute.name, FavouritesRoute.name);
    expect(find.byType(FavouritesPage), findsOneWidget);
    expect(find.byType(NewsPage), findsNothing);
    expect(tester.getRect(favourite), const Rect.fromLTWH(110, 737, 164, 50));
    expect(
      tester.getRect(iconIn(favourite)),
      const Rect.fromLTWH(130, 747, 30, 30),
    );

    await tester.tap(menu);
    // The menu has a looping Lottie animation.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(router.topRoute.name, MenuRoute.name);
    expect(find.byType(MenuPage), findsOneWidget);
    expect(find.byType(FavouritesPage), findsNothing);
    expect(tester.getRect(menu), const Rect.fromLTWH(217, 737, 128, 50));
    expect(tester.getRect(iconIn(menu)), const Rect.fromLTWH(237, 747, 30, 30));

    await tester.tap(explore);
    await tester.pumpAndSettle();
    expect(router.topRoute.name, NewsRoute.name);
    expect(find.byType(NewsTile), findsOneWidget);
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      'Article 5',
    );
    expect(repo.requests, 1);
  });
}
