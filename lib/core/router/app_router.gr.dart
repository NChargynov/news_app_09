// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:auto_route/auto_route.dart' as _i6;
import 'package:flutter/widgets.dart' as _i7;
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart'
    as _i8;
import 'package:news_app/feature/news/ui/page/news_details_page.dart' as _i4;
import 'package:news_app/feature/news/ui/page/news_page.dart' as _i5;
import 'package:news_app/navigation/ui/page/favourites_page.dart' as _i1;
import 'package:news_app/navigation/ui/page/main_tabs_page.dart' as _i2;
import 'package:news_app/navigation/ui/page/menu_page.dart' as _i3;

/// generated route for
/// [_i1.FavouritesPage]
class FavouritesRoute extends _i6.PageRouteInfo<void> {
  const FavouritesRoute({List<_i6.PageRouteInfo>? children})
    : super(FavouritesRoute.name, initialChildren: children);

  static const String name = 'FavouritesRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i1.FavouritesPage();
    },
  );
}

/// generated route for
/// [_i2.MainTabsPage]
class MainTabsRoute extends _i6.PageRouteInfo<void> {
  const MainTabsRoute({List<_i6.PageRouteInfo>? children})
    : super(MainTabsRoute.name, initialChildren: children);

  static const String name = 'MainTabsRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i2.MainTabsPage();
    },
  );
}

/// generated route for
/// [_i3.MenuPage]
class MenuRoute extends _i6.PageRouteInfo<void> {
  const MenuRoute({List<_i6.PageRouteInfo>? children})
    : super(MenuRoute.name, initialChildren: children);

  static const String name = 'MenuRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i3.MenuPage();
    },
  );
}

/// generated route for
/// [_i4.NewsDetailsPage]
class NewsDetailsRoute extends _i6.PageRouteInfo<NewsDetailsRouteArgs> {
  NewsDetailsRoute({
    _i7.Key? key,
    required _i8.NewsArticleEntity article,
    required Object coverTag,
    List<_i6.PageRouteInfo>? children,
  }) : super(
         NewsDetailsRoute.name,
         args: NewsDetailsRouteArgs(
           key: key,
           article: article,
           coverTag: coverTag,
         ),
         initialChildren: children,
       );

  static const String name = 'NewsDetailsRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<NewsDetailsRouteArgs>();
      return _i4.NewsDetailsPage(
        key: args.key,
        article: args.article,
        coverTag: args.coverTag,
      );
    },
  );
}

class NewsDetailsRouteArgs {
  const NewsDetailsRouteArgs({
    this.key,
    required this.article,
    required this.coverTag,
  });

  final _i7.Key? key;

  final _i8.NewsArticleEntity article;

  final Object coverTag;

  @override
  String toString() {
    return 'NewsDetailsRouteArgs{key: $key, article: $article, coverTag: $coverTag}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! NewsDetailsRouteArgs) return false;
    return key == other.key &&
        article == other.article &&
        coverTag == other.coverTag;
  }

  @override
  int get hashCode => key.hashCode ^ article.hashCode ^ coverTag.hashCode;
}

/// generated route for
/// [_i5.NewsPage]
class NewsRoute extends _i6.PageRouteInfo<void> {
  const NewsRoute({List<_i6.PageRouteInfo>? children})
    : super(NewsRoute.name, initialChildren: children);

  static const String name = 'NewsRoute';

  static _i6.PageInfo page = _i6.PageInfo(
    name,
    builder: (data) {
      return const _i5.NewsPage();
    },
  );
}
