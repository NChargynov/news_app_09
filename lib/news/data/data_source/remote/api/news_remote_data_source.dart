import 'package:news_app/news/data/model/news_article_model.dart';

abstract class NewsRemoteDataSource {
  Future<List<NewsArticleModel>> getNewsArticles();
}
