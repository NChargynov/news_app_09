abstract class AuthRepo {
  Future<bool> auth(String login, String password);
  Future<String?> readAccessToken();
}
