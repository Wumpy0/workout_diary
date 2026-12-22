# Проверка приложения

[К проекту](../README.md) · [Архитектура](architecture.md) · [Правила для изменений](code-style.md)

## Запуск тестов

После [подготовки проекта](../README.md) для запуска тестов можно вывести результаты всех тестов или запустить отдельный файл:

```sh
flutter test --no-pub --reporter expanded
flutter test --no-pub test/workout_metrics_database_test.dart
```

## Что проверяют тесты

| Уровень | Пример | Что проверяется |
|---|---|---|
| Доменные расчёты | [Объём](../test/features/workout/domain/services/workout_metrics_calculator_test.dart), [индекс силы](../test/features/home/domain/services/strength_index_calculator_test.dart) | Пересчёт при замене подхода, выбор базы, сравнение с прошлым выполнением |
| Даты и профиль | [Календарь](../test/features/home/workout_activity_test.dart), [длительность](../test/workout_duration_test.dart), [валидация](../test/features/profile/domain/user_validator_test.dart) | Переход через Новый год, локальная дата, неполные минуты, недопустимые значения |
| SQLite и Drift | [Показатели](../test/workout_metrics_database_test.dart), [объём подхода](../test/set_volume_test.dart), [детали тренировки](../test/features/workout/workout_details_test.dart) | Порядок при одинаковых датах, повторы упражнений, пересчёт при удалении, откат транзакции |
| Каталог | [Начальное заполнение и поиск](../test/single_profile_database_test.dart), [пагинация](../test/features/exercises/data/exercise_pagination_test.dart), [фильтры](../test/features/exercises/data/exercise_filters_test.dart) | Потерянные или повторяющиеся строки, регистр, «е» и «ё», порядок фрагментов, лишняя страница |
| Интерфейс | [Выбор упражнения](../test/select_exercise_screen_test.dart), [форма подхода](../test/features/sets/set_form_test.dart), [история](../test/features/history/history_test.dart) | Потеря запроса, повтор загрузки, отмена правок и удаление пустой тренировки |
| Тема и аналитика | [Переключение темы](../test/features/profile/profile_theme_test.dart), [главный экран](../test/features/home/home_screen_test.dart), [поток силы](../test/features/home/strength_stream_test.dart) | Независимость графиков, пропуски на линии, смена темы, обновление после правок |

## Изоляция тестов

- `AppDatabase.inMemory()` создаёт отдельную базу для теста. `addTearDown(db.close)` закрывает её после проверки.
- В тестах виджетов `ProviderScope` позволяет подменить только базу через `databaseProvider.overrideWithValue(db)` и оставить реальные репозитории.
- В [тесте фильтров](../test/features/exercises/data/exercise_filters_test.dart) один `StreamIterator` читает исходное значение и следующее событие после записи. Так проверяется обновление действующей подписки.

## Проверка на телефоне

Для оценки плавности интерфейса следует использовать режим `flutter run --profile`.

| Действие | Ожидаемый результат |
|---|---|
| Ввести `жим лёжа`, прокрутить каталог, сменить фильтр | Видны названия со вставленными словами, новая выдача начинается с первой страницы |
| Записать 60 кг × 10 и добавить заметку | В сессии виден подход со значком заметки. Объём равен 600 кг |
| Перезапустить приложение до завершения | Открывается текущая тренировка с сохранённым подходом |
| Завершить тренировку и открыть её в истории | Запись относится ко дню начала, заметка читается без редактирования |
| В редакторе изменить 10 повторений на 8 и вернуться назад | Сохраняется исходное значение 10 |
| Повторить правку и нажать галочку | Объём этого подхода становится 480 кг. Общий объём уменьшается на 120 кг |
| Сменить тему в профиле и перезапустить приложение | Сохраняется выбранная тема |
