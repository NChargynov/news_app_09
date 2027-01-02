import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/auth/domain/usecase/check_auth_use_case.dart';
import 'package:news_app/feature/auth/domain/usecase/login_use_case.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_event.dart';
import 'package:news_app/feature/auth/ui/bloc/auth_state.dart';

@injectable
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({required this.loginUseCase, required this.checkAuthUseCase})
    : super(const AuthInitial()) {
    on<CheckAuthEvent>(_checkAuth);
    on<LoginEvent>(_loginEvent);
  }

  final LoginUseCase loginUseCase;
  final CheckAuthUseCase checkAuthUseCase;

  Future<void> _checkAuth(CheckAuthEvent event, Emitter<AuthState> emit) async {
    try {
      emit(AuthSuccess(isAuth: await checkAuthUseCase()));
    } on Exception {
      emit(const AuthSuccess(isAuth: false));
    }
  }

  FutureOr<void> _loginEvent(LoginEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final result = await loginUseCase.call(event.login, event.password);
      if (result) {
        emit(AuthSuccess(isAuth : true));
      } else {
        emit(AuthFailure("Авторизация не пройдена"));
      }
    } catch (e) {
      emit(AuthFailure("Авторизация не пройдена"));
    }
  }
}
