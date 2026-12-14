# Сценарий демо (10 минут)

## До начала

- [ ] Установлен release APK, лента загружена, есть 2 коллекции, уведомления разрешены.
- [ ] Wi-Fi включён, «Daily artwork» включён, «Only on Wi-Fi» выключен.
- [ ] На ноутбуке открыт код и терминал, `flutter test` уже запускали.
- [ ] Запас: второе устройство и запись экрана.

## Показ

| # | Время | Делаем | Говорим | Требования |
|---|---|---|---|---|
| 1 | 0:00 | Открыть приложение | «ArtPocket — карманная галерея Чикагского института искусств. Написана на Flutter, работает офлайн». | запуск |
| 2 | 0:40 | Settings: Light, потом Dark | «Все цвета берутся из темы. Выбор сохраняется». | 3, 12 |
| 3 | 1:20 | Discover: прокрутить, обновить, открыть картину | «Обновление пишет в базу, лента читает из базы. Цвет страницы — от самой картины». | 1, 2, 4, 8, 10 |
| 4 | 2:30 | Add to collection: сначала пустое имя, потом «Monday» | «Проверка формы находится в контроллере, не в виджете». | 1, 7 |
| 5 | 3:30 | Search: быстро ввести «monet», потом «xyzxyz» | «Один запрос через 400 мс. Старые результаты остаются, пока грузятся новые». | 9, поиск |
| 6 | 4:20 | Авиарежим, закрыть и открыть приложение | «Сети нет, но лента и коллекции есть: они в локальной базе». | 12, offline-first |
| 7 | 5:20 | Повернуть телефон на странице картины | «Состояние хранится в Notifier, поэтому не теряется». | 6 |
| 8 | 5:50 | **Выключить авиарежим.** Свернуть и вернуться | «При сворачивании останавливаем таймер поиска. При возврате обновляем данные старше 5 минут». | 6 |
| 9 | 6:30 | Settings: показать переключатели, нажать Run now, открыть уведомление | «WorkManager делает это раз в день. Здесь задачу можно отменить или разрешить только по Wi-Fi». | 13, фоновая задача |
| 10 | 7:30 | Discover: новая картина дня. Добавить картину в коллекцию, показать счётчик | «Мы ничего не обновляли вручную. Экран следит за базой». | 12 |
| 11 | 8:20 | `flutter test test/unit/migration_test.dart` | «Тест создаёт базу версии 1, обновляет до версии 2 и проверяет, что данные целы». | тесты, миграция |
| 12 | 9:00 | Таблица в README | «Для каждого требования указаны файл и тест. Мы начали поздно, и даты в истории Git это честно показывают». | README |

**Если что-то сломалось**

| Проблема | Что делать |
|---|---|
| Нет интернета | Начать с шага 6, потом раздать интернет с телефона |
| Нет уведомления | Проверить разрешение, показать картину дня в Discover, потом запись экрана |
| Приложение упало | Продолжить на втором устройстве, причину объяснить честно |

## «Почему вы выбрали X?»

| Выбор | Ответ | Минус |
|---|---|---|
| **Flutter** | Изучали на курсе. Один язык для интерфейса, данных и тестов. | Для функций Android нужны плагины. |
| **Riverpod** | Состояние и DI в одном инструменте. В тестах легко подменить зависимость. | Сложнее, чем `setState`. |
| **go_router** | У каждой вкладки своя история, в маршруте есть id. | Больше настройки, чем у `Navigator`. |
| **dio + retrofit** | Описываем API как интерфейс, код запросов генерируется. | Нужна генерация кода. Для трёх запросов хватило бы и `http`. |
| **drift** | Данные связаны между собой. Запросы проверяет компилятор, и за ними можно следить через `watch()`. | Миграции пишем сами. |
| **shared_preferences** | Для нескольких простых настроек таблица не нужна. | Не подходит для связанных данных и паролей. |
| **workmanager** | Задача работает, когда приложение закрыто, и умеет ждать Wi-Fi. | Точное время не гарантировано. |
| **Offline-first** | Быстро, работает без сети, один источник правды. | Данные могут быть старыми, поэтому показываем сообщение. |
| **Sealed states** | Экран всегда в одном состоянии, компилятор проверяет все случаи. | Больше маленьких классов. |

## Разбор кода

Код ниже скопирован из проекта. Обычно спрашивают один фрагмент, но знать нужно все три.

### 1. Репозиторий: загрузка ленты

`lib/data/repositories/artwork_repository.dart`

```dart
Future<bool> fetchFeedPage(int page) async {
  final response = await _guard(
    () => _api.getHighlights(page: page, limit: feedPageSize),
  );
  final artworks = _suitable(response.data);
  final firstOrder = (page - 1) * feedPageSize;
  await _db.transaction(() async {
    if (page == 1) await _clearFeedOrder();
    for (final (index, dto) in artworks.indexed) {
      await _upsert(dto.toCompanion(feedOrder: firstOrder + index));
    }
  });
  return response.data.length == feedPageSize;
}

Future<T> _guard<T>(Future<T> Function() request) async {
  try {
    return await request();
  } on DioException catch (error) {
    throw _toFailure(error);
  } on TypeError {
    // The answer is not the JSON we expect, e.g. a Wi-Fi login page.
    throw const ServerFailure();
  }
}
```
- Картины идут в базу, а не в ответ метода. Он возвращает только `bool`: есть ли ещё страницы.
- `getHighlights` берёт избранное музея (`is_boosted`), а не весь каталог.
- `_guard` превращает ошибку dio в наш `AppFailure`. Если пришёл неправильный JSON, это тоже `ServerFailure`.
- `<T>` — generic: `_guard` подходит для любого запроса.
- `_suitable` убирает картины без изображения и с наготой (по тегам и тексту, `artwork_filter.dart`). Если музей её не описал, фильтр её не найдёт.
- `firstOrder` — номер первой картины страницы, чтобы порядок был как в API.
- Транзакция: сохраняется всё или ничего.
- На первой странице `_clearFeedOrder` сбрасывает старый порядок. Сами картины остаются в базе.
- `(index, dto)` — это record из Dart 3.
- `_upsert` добавляет картину или обновляет её, если такой id уже есть. Поэтому один id не повторяется. Одинаковые картинки с разными id убирает `watchFeed`.
- После записи `watchFeed()` сам отправит новый список на экран.

### 2. Notifier: поиск

`lib/ui/search/search_notifier.dart`

```dart
void onQueryChanged(String text) {
  if (!_changeQuery(text)) return;
  _debounce = Timer(searchDebounce, _search);
}

/// Returns true if there is something new to search for.
bool _changeQuery(String text) {
  final query = text.trim();
  if (query == _query) return false;
  _query = query;
  _debounce?.cancel();
  _requestId++;
  if (query.isEmpty) state = const SearchIdle();
  return query.isNotEmpty;
}

Future<void> _search() async {
  final requestId = ++_requestId;
  final query = _query;
  final previous = state.results;
  state = SearchLoading(previous: previous);
  try {
    final results = await ref.read(artworkRepositoryProvider).search(query);
    if (requestId != _requestId) return;
    state = results.isEmpty ? SearchEmpty(query) : SearchData(results);
  } on AppFailure catch (failure) {
    if (requestId != _requestId) return;
    state = SearchError(failure, previous: previous);
  }
}
```
- `_changeQuery` проверяет, изменился ли текст. Лишний пробел не запускает новый поиск.
- Каждое изменение отменяет старый таймер. Это и есть debounce.
- Пустой текст возвращает начальное состояние `SearchIdle`.
- Поиск начинается через 400 мс после последней буквы.
- `SearchLoading` хранит старые результаты, поэтому экран не мигает.
- Репозиторий получаем из провайдера, а не создаём сами.
- Если номер запроса изменился, ответ устарел и мы его не используем.
- Новое значение `state` перерисовывает экран.

### 3. Запрос drift: коллекции со счётчиком

`lib/data/repositories/collection_repository.dart`

```dart
Stream<List<Collection>> watchCollections() =>
    _collectionsWithArtworks().watch().map(_groupByCollection);

JoinedSelectStatement<HasResultSet, dynamic> _collectionsWithArtworks() =>
    _db.select(_db.collections).join([
      leftOuterJoin(
        _db.collectionItems,
        _db.collectionItems.collectionId.equalsExp(_db.collections.id),
      ),
      leftOuterJoin(
        _db.artworks,
        _db.artworks.id.equalsExp(_db.collectionItems.artworkId),
      ),
    ])..orderBy([
      OrderingTerm.desc(_db.collections.createdAt),
      OrderingTerm.desc(_db.collections.id),
      ..._newestItemFirst,
    ]);

List<Collection> _groupByCollection(List<TypedResult> rows) {
  final artworksByCollection = <CollectionRow, List<ArtworkRow>>{};
  for (final row in rows) {
    final artworks = artworksByCollection.putIfAbsent(
      row.readTable(_db.collections),
      () => [],
    );
    final artwork = row.readTableOrNull(_db.artworks);
    if (artwork != null) artworks.add(artwork);
  }
  return [
    for (final MapEntry(key: collection, value: artworks)
        in artworksByCollection.entries)
      Collection(
        id: collection.id,
        name: collection.name,
        description: collection.description,
        createdAt: collection.createdAt,
        itemCount: artworks.length,
        covers: [
          for (final artwork in artworks.take(_maxCovers)) artwork.toModel(),
        ],
      ),
  ];
}
```
- Возвращает `Stream`: экран получает каждое изменение.
- Один запрос соединяет три таблицы: коллекции, связи и картины.
- `leftOuterJoin` оставляет и пустые коллекции. Тогда картина равна `null`, и мы её не добавляем.
- `watch()` повторяет запрос, когда любая из этих таблиц меняется.
- SQL возвращает строку на каждую картину. `_groupByCollection` собирает их в коллекции.
- `itemCount` — длина списка картин. Отдельный `COUNT` не нужен: картины всё равно загружены для обложек.
- `covers` — только первые несколько картин для карточки.
- `toModel` превращает строку базы в нашу модель.

## Кто что рассказывает

Каждый показывает часть, которую писал **другой**. Так видно, что оба знают весь код.

| Часть | Рассказывает | Писал |
|---|---|---|
| Шаги 1-5: тема, лента, картина, форма, поиск | A | B |
| Шаги 6-12: офлайн, поворот, фоновая задача, база, тест | B | A |
| Код: репозиторий и запрос drift | B | A |
| Код: поиск | A | A (логика), B (экран) |

**Тренировка:** выбрать случайную строку из REQUIREMENTS_MAP.md, открыть файл и объяснить его за минуту без подсказок. Потом поменяться.

Если не знаете ответа, скажите честно, откройте файл и разберите код вслух.
