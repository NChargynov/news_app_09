import 'package:news_app/news/data/model/news_article_model.dart';

abstract class NewsRepo {
  Future<List<NewsArticleModel>> getNewsArticles();
}