import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/core/services/secure_storage/secure_storage_service.dart';
import 'package:news_app/feature/auth/data/data_source/remote/api/auth_remote_data_source.dart';
import 'package:news_app/feature/news/data/data_source/remote/api/news_remote_data_source.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

abstract final class _ApiPath {
  static const String auth = "/auth";
}

abstract final class _Keys {
  static const String accessToken = "access_token";
  static const String refreshToken = "refresh_token";
}

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({
    required this.secureStorageService,
    required this.talker,
  });

  final SecureStorageService secureStorageService;
  final Talker talker;

  @override
  Future<bool> auth(String login, String password) async {
    final dio = Dio(BaseOptions(baseUrl: "https://geeks.free.beeceptor.com"));
    dio.interceptors.add(
      TalkerDioLogger(
        talker: talker,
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
    final response = await dio.post(
      _ApiPath.auth,
      data: {"login": login, "password": password},
    );
    if (response.statusCode == 200 && response.data != null) {
      final accessToken = response.data["accessToken"];
      final refreshToken = response.data["refreshToken"];
      await secureStorageService.write(_Keys.accessToken, accessToken);
      await secureStorageService.write(_Keys.refreshToken, refreshToken);

      print(
        "ololo accessToken ${await secureStorageService.read(_Keys.accessToken)}",
      );
      print(
        "ololo refreshToken ${await secureStorageService.read(_Keys.refreshToken)}",
      );

      return true;
    }
    return false;
  }
}
