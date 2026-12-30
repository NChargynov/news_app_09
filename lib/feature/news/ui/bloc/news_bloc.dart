import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/core/di/service_locator.dart';
import 'package:news_app/core/services/firebase_service/push_foreground.dart';
import 'package:news_app/feature/news/domain/usecase/get_news_articles_use_case.dart';
import 'package:news_app/feature/news/ui/bloc/news_event.dart';
import 'package:news_app/feature/news/ui/bloc/news_state.dart';

@injectable
class NewsBloc extends Bloc<NewsEvent, NewsState> {
  NewsBloc({required this.getNewsArticlesUseCase}) : super(NewsInitial()) {
    on<GetNewsEvent>(_getNewsEvent);
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      unawaited(_requestNotificationToken());
    }
  }

  final GetNewsArticlesUseCase getNewsArticlesUseCase;

  Future<void> _requestNotificationToken() async {
    if (Firebase.apps.isEmpty) return;
    try {
      final messaging = getIt<FirebaseMessaging>();
      var settings = await messaging.getNotificationSettings();
      if (isClosed) return;
      if (settings.authorizationStatus != AuthorizationStatus.authorized) {
        settings = await messaging.requestPermission();
      }
      if (isClosed ||
          settings.authorizationStatus != AuthorizationStatus.authorized) {
        return;
      }

      // ignore: deprecated_member_use
      final fcmToken = await messaging.getToken();
      if (kDebugMode && fcmToken != null) debugPrint('FCM fcmToken: $fcmToken');
      final pushForeground = getIt<PushForeground>();
      await pushForeground.initialize();
    } catch (error) {
      if (kDebugMode) debugPrint('FCM unavailable: ${error.runtimeType}');
    }
  }

  FutureOr<void> _getNewsEvent(
    GetNewsEvent event,
    Emitter<NewsState> emit,
  ) async {
    emit(NewsLoading());

    try {
      final list = await getNewsArticlesUseCase.call();
      emit(NewsSuccess(list));
    } catch (error) {
      emit(NewsFailure(error.toString()));
    }
  }
}
