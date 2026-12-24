import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';
import 'package:news_app/feature/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:news_app/feature/news/data/model/news_article_model.dart';
import 'package:news_app/feature/news/domain/repo/news_repo.dart';

@LazySingleton(as: AuthRepo)
class AuthRepoImpl implements AuthRepo {
  const AuthRepoImpl({required this.dataSource});

  final AuthRemoteDataSource dataSource;

  @override
  Future<bool> auth(String login, String password) async {
    return dataSource.auth(login, password);
  }
}
