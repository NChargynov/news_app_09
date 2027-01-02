import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/domain/repo/auth_repo.dart';
import 'package:news_app/feature/auth/domain/usecase/check_auth_use_case.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'service_locator.config.dart';

final getIt = GetIt.instance;

@InjectableInit()
Future<void> setupServiceLocator() async => getIt.init();

@module
abstract class AppModule {
  @lazySingleton
  CheckAuthUseCase checkAuthUseCase(AuthRepo repo) => CheckAuthUseCase(repo);

  @singleton
  Talker get talker => TalkerFlutter.init();

  @lazySingleton
  FirebaseMessaging get firebaseMessaging => FirebaseMessaging.instance;

  @singleton
  FlutterLocalNotificationsPlugin get localNotifications =>
      FlutterLocalNotificationsPlugin();

  @singleton
  FlutterSecureStorage get flutterSecureStorage => FlutterSecureStorage();

  @singleton
  Dio dio() {
    final dio = Dio(
      BaseOptions(
        baseUrl: "https://newsapi.org/",
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
      ),
    );
    dio.interceptors.add(
      TalkerDioLogger(
        talker: getIt<Talker>(),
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
    return dio;
  }
}

// Future<void> setupServiceLocator() async {
// getIt.registerSingleton<Talker>(TalkerFlutter.init());

// getIt.registerLazySingleton<Dio>(() {
//   final dio = Dio(
//     BaseOptions(
//       baseUrl: "https://newsapi.org/",
//       connectTimeout: const Duration(seconds: 10),
//       receiveTimeout: const Duration(seconds: 10),
//     ),
//   );
//
//   dio.interceptors.add(
//     TalkerDioLogger(
//       talker: getIt<Talker>(),
//       settings: const TalkerDioLoggerSettings(
//         printRequestData: true,
//         printRequestHeaders: false,
//         printResponseData: true,
//         printResponseMessage: true,
//         printResponseHeaders: true,
//         printResponseTime: true,
//       ),
//     ),
//   );
//   return dio;
// });
//
// getIt.registerLazySingleton<NewsRemoteDataSource>(
//   () => NewsRemoteDataSourceImpl(dio: getIt<Dio>()),
// );
// getIt.registerLazySingleton<NewsRepo>(
//   () => NewsRepoImpl(dataSource: getIt<NewsRemoteDataSource>()),
// );
// getIt.registerLazySingleton<GetNewsArticlesUseCase>(
//   () => GetNewsArticlesUseCase(repo: getIt<NewsRepo>()),
// );
// getIt.registerFactory<NewsBloc>(
//   () => NewsBloc(getNewsArticlesUseCase: getIt<GetNewsArticlesUseCase>()),
// );
// }
