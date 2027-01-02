import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';

class CheckAuthUseCase {
  const CheckAuthUseCase(this.repo);

  final AuthRepo repo;

  Future<bool> call() async {
    final token = await repo.readAccessToken();
    return token != null && token.trim().isNotEmpty;
  }
}
