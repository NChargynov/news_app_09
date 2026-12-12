import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:news_app/news/data/model/news_article_model.dart';

abstract final class _ApiPath {
  static const String news =
      "v2/everything?q=tesla&from=2026-11-12&sortBy=publishedAt";
  static const String apiKey = "9941da606ad2474c8a3c60939772cada";
}

@LazySingleton(as: NewsRemoteDataSource)
class NewsRemoteDataSourceImpl implements NewsRemoteDataSource {
  const NewsRemoteDataSourceImpl({required this.dio});

  final Dio dio;

  @override
  Future<List<NewsArticleModel>> getNewsArticles() async {
    final response = await dio.get(
      _ApiPath.news,
      queryParameters: {"apiKey": _ApiPath.apiKey},
    );

    return NewsArticleModel.fromJsonList(response.data["articles"]);
  }
}
