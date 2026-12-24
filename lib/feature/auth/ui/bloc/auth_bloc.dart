import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/domain/usecase/login_use_case.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_event.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_state.dart';
import 'package:news_app/feature/news/domain/usecase/get_news_articles_use_case.dart';
import 'package:news_app/feature/news/ui/bloc/news_event.dart';
import 'package:news_app/feature/news/ui/bloc/news_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.loginUseCase}) : super(AuthInitial()) {
    on<LoginEvent>(_loginEvent);
  }

  final LoginUseCase loginUseCase;

  FutureOr<void> _loginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await loginUseCase.call(event.login, event.password);
      if (result) {
        emit(AuthSuccess(true));
      }else{
        emit(AuthFailure("Авторизация не пройдена"));
      }
    } catch (e) {
      emit(AuthFailure("Авторизация не пройдена ${e.toString()}"));
    }
  }
}
