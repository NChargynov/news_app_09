import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:news_app/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:news_app/news/data/data_source/remote/impl/news_remote_data_source_impl.dart';
import 'package:news_app/news/data/repo_impl/news_repo_impl.dart';
import 'package:news_app/news/domain/repo/news_repo.dart';
import 'package:news_app/news/domain/usecase/get_news_articles_use_case.dart';
import 'package:news_app/news/ui/bloc/news_bloc.dart';
import 'package:news_app/news/ui/page/news_page.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  final dio = Dio(
    BaseOptions(
      baseUrl: "https://newsapi.org/",
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
    ),
  );

  final talker = TalkerFlutter.init();

  dio.interceptors.add(
    TalkerDioLogger(
      talker: talker,
      settings: const TalkerDioLoggerSettings(
        printRequestData: true,
        printRequestHeaders: false,
        printResponseData: true,
        printResponseMessage: true,
        printResponseHeaders: true,
        printResponseTime: true,
      ),
    ),
  );


  final NewsRemoteDataSource dataSource = NewsRemoteDataSourceImpl(dio: dio);
  final NewsRepo repo = NewsRepoImpl(dataSource: dataSource);
  final GetNewsArticlesUseCase useCase = GetNewsArticlesUseCase(repo: repo);
  final NewsBloc bloc = NewsBloc(getNewsArticlesUseCase: useCase);

  runApp(MyApp(bloc: bloc));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key, required this.bloc});

  final NewsBloc bloc;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: NewsPage(newsBloc: bloc),
    );
  }
}
