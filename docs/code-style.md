# Соглашения по коду Workout Diary

[К проекту](../README.md) · [Архитектура](architecture.md) · [Провайдеры](providers.md) · [Тестирование](testing.md)

Здесь собраны правила оформления нового кода на Dart. В выборе каталога и распределении обязанностей поможет описание [архитектуры](architecture.md).

## Именование

Идентификаторы пишем по-английски, текст интерфейса, комментарии и названия тестовых сценариев — по-русски.

| Элемент | Соглашение | Пример |
|---|---|---|
| Файлы и каталоги | `snake_case` | `watch_strength_index_use_case.dart` |
| Классы, перечисления, типы | `UpperCamelCase` | `StrengthPointEntity` |
| Методы, поля, переменные и константы | `lowerCamelCase` | `workoutExerciseId` |
| Приватные поля, методы и классы | Префикс `_` | `_setRepository`, `_buildFooter`, `_ExerciseProgress` |
| Провайдеры | Суффикс `Provider` | `addSetUseCaseProvider` |
| Экраны | Суффикс `Screen` | `SetFormScreen` |
| Реализации репозиториев | Суффикс `RepositoryImpl` | `SetRepositoryImpl` |
| Доменные сущности | Суффикс `Entity` | `SetEntity` |
| Сценарии | Глагол в начале и суффикс `UseCase` | `AddSetUseCase`, `WatchWorkoutActivityUseCase` |
| Файлы тестов | Суффикс `_test.dart` | `workout_session_screen_test.dart` |

В именах асинхронных операций `get` обозначает разовое чтение, а `watch` — подписку на изменения.

## Импорты и форматирование

Импорты делим на три группы и отделяем их пустой строкой. Сначала идут библиотеки `dart:`, затем пакеты `package:`, после них локальные файлы. В `lib/` используем относительные пути. В тестах импортируем код приложения через `package:workout_app/...`.

- Для строк используем одинарные кавычки.
- В многострочных списках аргументов ставим завершающую запятую.
- У публичных методов и полей явно указываем тип. Для локальных переменных обычно достаточно вывода типов.
- Для значений, которые известны при компиляции, используем `const`. Если значение определяется во время выполнения и переменная не переназначается, используем `final`.

Отступы и переносы строк задаёт `dart format`.

## Методы и конструкторы

Для публичных и приватных методов классов используем блочное тело. Если метод возвращает значение, пишем явный `return`. Стрелочную запись `=>` оставляем для простых геттеров и коротких анонимных функций, например в `map` и `where`.

```dart
bool get hasScore => index != null;

List<double> scores(List<StrengthPointEntity> points) {
  return points.map((point) => point.index).whereType<double>().toList();
}
```

В конструкторах сущностей и сценариев используем именованные параметры. Обязательные аргументы отмечаем `required`. Зависимости сценария храним в приватных полях `final`, а его основную операцию называем `call()`.

```dart
class WatchWorkoutActivityUseCase {
  final WorkoutRepository _workoutRepository;

  WatchWorkoutActivityUseCase({
    required WorkoutRepository workoutRepository,
  }) : _workoutRepository = workoutRepository;

  Stream<WorkoutActivityEntity> call() {
    return _workoutRepository.watchCompletedWorkoutDates().map((dates) {
      return WorkoutActivityEntity.fromDates(dates, DateTime.now());
    });
  }
}
```

*В примере для краткости опущена [обработка ошибок потока](../lib/features/home/domain/usecases/watch_workout_activity_use_case.dart).*

Каждый публичный сценарий занимает отдельный файл и экспортируется через общий файл модуля, например [home_use_cases.dart](../lib/features/home/domain/usecases/home_use_cases.dart).

## Неизменяемые данные и `null`

Поля сущностей объявляем через `final`. Для частичного изменения объекта используем `copyWith`. Если обновление затрагивает вычисляемое поле, его значение должно соответствовать новым данным. Например, при изменении веса [SetEntity.copyWith](../lib/features/sets/domain/entities/set_entity.dart) пересчитывает объём, а при изменении заметки сохраняет его.

Для нескольких связанных значений без собственного поведения подходит запись Dart с именованными полями.

```dart
typedef SetFormData = ({
  double weight,
  int reps,
  int restTime,
  String notes,
});
```

У каждого поля, допускающего `null`, должен быть однозначный смысл. Например, у нового подхода `setId == null` означает, что база ещё не назначила идентификатор. Для списка упражнений различаем два случая.

| Значение | Смысл |
|---|---|
| `workoutExercises == null` | Подробности тренировки не загружены |
| `workoutExercises.isEmpty` после проверки на `null` | Список загружен, упражнений нет |

## Riverpod и Flutter

Фабрики провайдеров оформляем блочной функцией. Тип результата указываем в параметре `Provider<T>`. Зависимости получаем в отдельных локальных переменных и передаём в конструктор по имени.

```dart
final addSetUseCaseProvider = Provider<AddSetUseCase>((ref) {
  final setRepo = ref.watch(setRepositoryProvider);
  return AddSetUseCase(setRepository: setRepo);
});
```

В `build()` и фабриках провайдеров для подписки используем `ref.watch`. В обработчиках разовых действий, например при нажатии кнопки сохранения, — `ref.read`.

- После `await` перед обращением к контексту проверяем `context.mounted`, перед вызовом `setState` — `mounted`.
- Контроллеры и `FocusNode`, созданные виджетом, освобождаем в `dispose()`. Для таймеров и слушателей провайдера используем `ref.onDispose`.
- Цвета берём из [палитры приложения](../lib/core/theme/app_colors.dart) через `context.themeColors`. В `CustomPainter` передаём цвета из виджета и учитываем смену темы в `shouldRepaint`.
- Для общих размеров, отступов и длительностей используем [AppConstants](../lib/core/constants/app_constants.dart). Значения, которые нужны только одному компоненту, объявляем рядом с ним как приватные константы.

## Ошибки и комментарии

Исключения модуля собраны в файлах с суффиксом `_exception.dart`. Для повторной передачи исключения используем `rethrow`. При замене исключения на доменное сохраняем исходный стек через `Error.throwWithStackTrace`. Ошибки, которые приходят после подписки на поток, обрабатываем через `handleError` или `try` с `await for`.

В сообщении на экране объясняем, какая операция не удалась и как её повторить. Технические сведения об ошибке передаём в `developer.log` через параметры `error` и `stackTrace`.

Для документации публичного контракта используем `///`. Внутри метода комментарий `//` уместен, когда причина решения неочевидна из кода.