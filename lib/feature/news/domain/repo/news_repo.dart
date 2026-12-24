import 'package:news_app/feature/news/data/model/news_article_model.dart';

abstract class NewsRepo {
  Future<List<NewsArticleModel>> getNewsArticles();
}
