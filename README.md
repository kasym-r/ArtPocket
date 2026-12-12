<div align="center">

<img src="design/reference/app_icon.svg" width="88" alt="Иконка ArtPocket">

# ArtPocket

**Карманная галерея: картины Чикагского института искусств в вашем телефоне**

![Flutter](https://img.shields.io/badge/Flutter-3.50-101418?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-101418?logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-101418?logo=android&logoColor=white)

<br>

<img src="design/screens/Discover.png" height="520" alt="Discover: картина дня и лента">
&nbsp;&nbsp;
<img src="design/screens/Detail%202.png" height="520" alt="Страница картины в её цветах">
&nbsp;&nbsp;
<img src="design/screens/Collections.png" height="520" alt="Личные коллекции">

<sub>Макеты дизайна</sub>

</div>

## Возможности

- **Discover.** Картина дня и лента работ из музея.
- **Страница картины.** Оформлена в главном цвете самой картины.
- **Поиск.** По художнику, названию или теме.
- **Коллекции.** Свои подборки с заметками к картинам.
- **Картина дня.** Раз в день приходит уведомление с новой работой.
- **Офлайн.** Всё, что уже загружено, хранится в локальной базе.

> **Статус:** данные, фоновая задача и логика экранов готовы. Интерфейс в работе.

## Как это устроено

```mermaid
flowchart LR
    API[Art Institute API] --> R[Repository]
    R --> DB[(База drift)]
    DB -->|Stream| N[Notifier]
    N --> UI[Экран]
```

База — единственный источник данных. Сеть только пополняет её, а экраны следят за базой. Поэтому без интернета приложение показывает то, что уже сохранено.

| Задача | Решение |
|---|---|
| Состояние и DI | Riverpod |
| Навигация | go_router |
| Сеть | dio, retrofit |
| База данных | drift (SQLite) |
| Фоновая задача | WorkManager |
| Тесты | flutter_test, mocktail |

```
lib/
  data/         API, база, модели, репозитории
  background/   задача «картина дня» и уведомления
  di/           граф зависимостей
  ui/           экраны и их логика
```

## Запуск

Нужны Flutter 3.50 и Android-телефон или эмулятор. Ключ API не нужен.

```bash
git clone https://github.com/kasym-r/ArtPocket.git
cd ArtPocket
flutter pub get
flutter run
```

Проверка кода:

```bash
flutter analyze
flutter test
```

## Документы

- [План работы](docs/PLAN.md)
- [Требования и где они выполнены](docs/REQUIREMENTS_MAP.md)
- [Сценарий демо](docs/DEMO.md)
- [Дизайн](design/DESIGN.md)

<div align="center">
<br>
<sub>Данные и изображения: <a href="https://api.artic.edu/docs/">Art Institute of Chicago API</a></sub>
</div>
