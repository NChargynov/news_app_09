import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/news/ui/bloc/news_bloc.dart';
import 'package:news_app/news/ui/bloc/news_event.dart';
import 'package:news_app/news/ui/bloc/news_state.dart';
import 'package:news_app/news/ui/widgets/news_tile.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<NewsBloc>()..add(GetNewsEvent()),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<NewsBloc, NewsState>(
            builder: (context, state) {
              if (state is NewsLoading) {
                return Center(child: CircularProgressIndicator());
              }

              if (state is NewsFailure) {
                return Center(
                  child: Text(
                    "Ошибка запроса ${state.message}",
                    style: TextStyle(fontSize: 22, color: Colors.red),
                  ),
                );
              }

              if (state is NewsSuccess) {
                final list = state.news;

                if (list.isEmpty) {
                  return Center(
                    child: Text(
                      "Нет Данных",
                      style: TextStyle(fontSize: 22, color: Colors.black),
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, pos) {
                    final news = list[pos];

                    return NewsTile(article: news);
                  },
                );
              }

              return SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
