import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:news_app/feature/news/domain/usecase/get_news_articles_use_case.dart';
import 'package:news_app/feature/news/ui/bloc/news_event.dart';
import 'package:news_app/feature/news/ui/bloc/news_state.dart';

@injectable
class NewsBloc extends Bloc<NewsEvent, NewsState> {
  NewsBloc({required this.getNewsArticlesUseCase}) : super(NewsInitial()) {
    on<GetNewsEvent>(_getNewsEvent);
  }

  final GetNewsArticlesUseCase getNewsArticlesUseCase;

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
