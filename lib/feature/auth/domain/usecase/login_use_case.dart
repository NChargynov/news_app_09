import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';
import 'package:news_app/feature/news/data/model/news_article_model.dart';
import 'package:news_app/feature/news/domain/entity/news_article_entity.dart';
import 'package:news_app/feature/news/domain/repo/news_repo.dart';

@LazySingleton()
class LoginUseCase {
  const LoginUseCase({required this.repo});

  final AuthRepo repo;

  Future<bool> call(String login, String password) async {
    return repo.auth(login, password);
  }
}
