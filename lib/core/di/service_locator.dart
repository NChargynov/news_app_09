import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:news_app/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:news_app/news/data/data_source/remote/impl/news_remote_data_source_impl.dart';
import 'package:news_app/news/data/repo_impl/news_repo_impl.dart';
import 'package:news_app/news/domain/repo/news_repo.dart';
import 'package:news_app/news/domain/usecase/get_news_articles_use_case.dart';
import 'package:news_app/news/ui/bloc/news_bloc.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  getIt.registerSingleton<Talker>(TalkerFlutter.init());

  getIt.registerLazySingleton<Dio>(() {
    final dio = Dio(
      BaseOptions(
        baseUrl: "https://newsapi.org/",
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );

    dio.interceptors.add(
      TalkerDioLogger(
        talker: getIt<Talker>(),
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
    return dio;
  });

  getIt.registerLazySingleton<NewsRemoteDataSource>(
    () => NewsRemoteDataSourceImpl(dio: getIt<Dio>()),
  );
  getIt.registerLazySingleton<NewsRepo>(
    () => NewsRepoImpl(dataSource: getIt<NewsRemoteDataSource>()),
  );
  getIt.registerLazySingleton<GetNewsArticlesUseCase>(
    () => GetNewsArticlesUseCase(repo: getIt<NewsRepo>()),
  );
  getIt.registerFactory<NewsBloc>(
    () => NewsBloc(getNewsArticlesUseCase: getIt<GetNewsArticlesUseCase>()),
  );
}
