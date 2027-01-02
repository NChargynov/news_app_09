abstract class AuthRemoteDataSource {
  Future<bool> auth(String login, String password);
  Future<String?> readAccessToken();
}
