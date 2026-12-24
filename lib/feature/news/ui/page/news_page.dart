import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/router/app_router.gr.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/ui/bloc/news_bloc.dart';
import 'package:news_app/feature/news/ui/bloc/news_event.dart';
import 'package:news_app/feature/news/ui/bloc/news_state.dart';
import 'package:news_app/feature/news/ui/widgets/news_tile.dart';

const _ink = Color(0xFF232323);
const _gutter = 30.0;
const _sectionTitles = ['Trending', 'New releases', 'Selected for you'];

double _lineHeight(BuildContext context, double fontSize, double height) {
  return MediaQuery.textScalerOf(context).scale(fontSize) * height / fontSize;
}

@RoutePage()
class NewsPage extends StatelessWidget {
  const NewsPage({super.key});

  static const routePath = '';

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NewsBloc>()..add(const GetNewsEvent()),
      child: const _ExploreNews(),
    );
  }
}

class _ExploreNews extends StatefulWidget {
  const _ExploreNews();

  @override
  State<_ExploreNews> createState() => _ExploreNewsState();
}

class _ExploreNewsState extends State<_ExploreNews> {
  String _query = '';

  bool _matchesSearch(NewsArticleEntity article) {
    return _query.isEmpty ||
        article.title.toLowerCase().contains(_query) ||
        article.author.toLowerCase().contains(_query) ||
        article.description.toLowerCase().contains(_query);
  }

  void _openArticle(NewsArticleEntity article, Object coverTag) {
    FocusScope.of(context).unfocus();
    context.router.root.push(
      NewsDetailsRoute(article: article, coverTag: coverTag),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme
            .apply(fontFamily: 'Montserrat', letterSpacingFactor: 0),
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          minimum: const EdgeInsets.only(top: 60),
          child: CustomScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: _gutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 50,
                        child: TextField(
                          onChanged: (value) => setState(
                            () => _query = value.trim().toLowerCase(),
                          ),
                          textInputAction: TextInputAction.search,
                          style: const TextStyle(
                            fontSize: 14,
                            color: _ink,
                            fontWeight: FontWeight.w400,
                          ),
                          textAlignVertical: TextAlignVertical.center,
                          decoration: InputDecoration(
                            hintText: 'Search here...',
                            hintStyle: const TextStyle(
                              color: Color(0xFF9F9F9F),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFEDEDED),
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(50),
                              ),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                            ),
                            suffixIcon: Padding(
                              padding: const EdgeInsets.only(right: 20),
                              child: SvgPicture.asset(
                                'assets/icons/search.svg',
                              ),
                            ),
                            suffixIconConstraints:
                                const BoxConstraints.tightFor(
                                  width: 44,
                                  height: 24,
                                ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 92),
                      SizedBox(
                        height: _lineHeight(context, 30, 37),
                        child: const Text(
                          'Hi Jorge,',
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.w700,
                            color: _ink,
                            height: 37 / 30,
                          ),
                        ),
                      ),
                      const SizedBox(height: 5),
                      SizedBox(
                        height: _lineHeight(context, 16, 20),
                        child: const Text(
                          'Let’s find something new...',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: _ink,
                            height: 20 / 16,
                          ),
                        ),
                      ),
                      const SizedBox(height: 45),
                    ],
                  ),
                ),
              ),
              BlocBuilder<NewsBloc, NewsState>(
                builder: (context, state) {
                  if (state is NewsSuccess && state.news.isNotEmpty) {
                    final articles = state.news;
                    var offset = 0;
                    final sections = <Widget>[];

                    for (var i = 0; i < _sectionTitles.length; i++) {
                      final count =
                          articles.length ~/ _sectionTitles.length +
                          (i < articles.length % _sectionTitles.length ? 1 : 0);
                      final items = articles
                          .getRange(offset, offset + count)
                          .where(_matchesSearch)
                          .toList();
                      offset += count;

                      if (items.isEmpty) continue;
                      sections.add(
                        _NewsSection(
                          title: _sectionTitles[i],
                          featured: i == 0,
                          articles: items,
                          onTap: _openArticle,
                        ),
                      );
                    }

                    if (sections.isNotEmpty) {
                      return SliverList.list(
                        children: [...sections, const SizedBox(height: 111)],
                      );
                    }
                  }

                  return SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(_gutter),
                        child: switch (state) {
                          NewsFailure() => const Text(
                            'Не удалось загрузить новости',
                            textAlign: TextAlign.center,
                          ),
                          NewsSuccess() => Text(
                            _query.isEmpty ? 'Нет данных' : 'Ничего не найдено',
                          ),
                          _ => const CircularProgressIndicator(),
                        },
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewsSection extends StatelessWidget {
  const _NewsSection({
    required this.title,
    required this.featured,
    required this.articles,
    required this.onTap,
  });

  final String title;
  final bool featured;
  final List<NewsArticleEntity> articles;
  final void Function(NewsArticleEntity, Object) onTap;

  @override
  Widget build(BuildContext context) {
    final extraTextHeight =
        (MediaQuery.textScalerOf(context).scale(12) - 12).clamp(
          0.0,
          double.infinity,
        ) *
        2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _gutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Divider(height: 1, thickness: 1, color: Color(0xFFDCDCDC)),
              const SizedBox(height: 20),
              SizedBox(
                height: _lineHeight(context, 14, 18),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                    height: 18 / 14,
                  ),
                ),
              ),
              const SizedBox(height: 9),
            ],
          ),
        ),
        SizedBox(
          height: featured ? 272 : 262 + extraTextHeight,
          child: ListView.separated(
            primary: false,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(_gutter, 12, _gutter, 40),
            itemCount: articles.length,
            separatorBuilder: (_, _) => const SizedBox(width: 30),
            itemBuilder: (context, index) {
              final article = articles[index];
              final coverTag = (title, index, article);
              return NewsTile(
                article: article,
                coverTag: coverTag,
                featured: featured,
                onTap: () => onTap(article, coverTag),
              );
            },
          ),
        ),
      ],
    );
  }
}
