# News App

Flutter-приложение для Android и iOS с лентой новостей о Tesla. При открытии экрана приложение запрашивает статьи у [NewsAPI](https://newsapi.org/docs/endpoints/everything) и показывает сначала самые свежие публикации.

Лента состоит из трёх горизонтальных подборок. В первой видны крупные изображения, в двух остальных под изображениями указаны заголовок и автор. Нажатие на карточку открывает описание статьи. Если изображение недоступно, на его месте появляется значок.

## Первый запуск

Понадобится Flutter с Dart `^3.13.2` согласно [pubspec.yaml](pubspec.yaml). Для Android нужны Android SDK и JDK 17, для iOS — macOS и Xcode. Минимальная версия iOS в проекте — 15.0.

### 1. Подготовьте проект

```bash
git clone https://github.com/NChargynov/news_app_09.git
cd news_app_09
flutter pub get
dart run build_runner build
```

Последняя команда создаёт `lib/core/di/service_locator.config.dart`. Этот файл исключён из Git и нужен для запуска приложения. Повторяйте генерацию после изменения регистраций `injectable`.

Навигацию ведёт AutoRoute. Маршруты описаны в [AppRouter](lib/core/router/app_router.dart), а сгенерированный `app_router.gr.dart` хранится в Git. После изменения маршрутов или аргументов экранов запустите `dart run build_runner build` и сохраните обновлённый файл вместе с исходниками.

### 2. Настройте NewsAPI

Для загрузки статей нужен [ключ NewsAPI](https://newsapi.org/register). В текущей версии ключ и параметры запроса заданы в классе `_ApiPath` в [news_remote_data_source_impl.dart](lib/feature/news/data/data_source/remote/impl/news_remote_data_source_impl.dart). Укажите свой ключ в `_ApiPath.apiKey` локально и не добавляйте его в коммит.

В `_ApiPath.news` задан запрос без ключа. При отправке Dio добавляет ключ отдельным параметром `apiKey`.

```http
GET https://newsapi.org/v2/everything?q=tesla&sortBy=publishedAt
```

Чтобы сменить тему, замените значение `q`. Глубину поиска определяет тариф NewsAPI.

### 3. Запустите приложение

Подключите телефон или запустите эмулятор Android либо симулятор iOS. В корне проекта выполните следующие команды.

```bash
flutter devices
flutter run
```

Если доступно несколько устройств, укажите нужное через `flutter run -d <device_id>`. Идентификатор выводит `flutter devices`.

## Как устроена загрузка новостей

[main.dart](lib/main.dart) инициализирует зависимости и открывает `NewsPage`. Экран создаёт `NewsBloc` и отправляет событие `GetNewsEvent`.

| Где смотреть | Что происходит |
| --- | --- |
| [lib/core/di](lib/core/di) | `injectable` регистрирует зависимости в `get_it`. Модуль `AppModule` настраивает Dio и журнал HTTP-запросов Talker. |
| [lib/feature/news/data](lib/feature/news/data) | `NewsRepoImpl` обращается к `NewsRemoteDataSourceImpl`. Источник выполняет GET-запрос и разбирает массив `articles` в список `NewsArticleModel`. |
| [lib/feature/news/domain](lib/feature/news/domain) | `GetNewsArticlesUseCase` получает модели через `NewsRepo`, заменяет отсутствующие значения и возвращает список `NewsArticleEntity`. |
| [lib/feature/news/ui](lib/feature/news/ui) | `NewsBloc` управляет состоянием экрана через `flutter_bloc`. `NewsPage` распределяет ответ по трём секциям, а `NewsTile` отображает отдельную статью. |

Во время запроса экран показывает индикатор загрузки (`NewsLoading`). При успехе (`NewsSuccess`) появляется лента или сообщение «Нет Данных», если список пуст. При ошибке (`NewsFailure`) пользователь видит сообщение «Ошибка запроса» с текстом исключения.

## Проверка и диагностика

После генерации зависимостей запустите статический анализ командой `flutter analyze`.

| Симптом | Что проверить |
| --- | --- |
| Не найден `service_locator.config.dart` | Выполните `dart run build_runner build` из каталога с `pubspec.yaml`. |
| NewsAPI возвращает `401` или `429` | При `401` проверьте ключ, при `429` дождитесь сброса лимита запросов. Подробнее в [справке NewsAPI](https://newsapi.org/docs/errors). |
