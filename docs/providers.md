# Карта провайдеров Riverpod

[К проекту](../README.md) · [Архитектура](architecture.md) · [Тестирование](testing.md)

## Путь данных

```mermaid
flowchart TD
    DB[databaseProvider] --> Ex[exerciseRepositoryProvider]
    Ex --> Search[exerciseSearchProvider]
    Ex --> Recent[recentExercisesProvider]
    Ex --> Filters[Группы и типы]
    DB --> W[workoutRepositoryProvider]
    W --> Active[currentWorkoutWithDetailsProvider]
    W --> Calendar[workoutActivityProvider]
    W --> Volume[workoutVolumeProvider]
    W --> Intensity[workoutIntensityProvider]
    W --> Strength[strengthIndexProvider]
    Calc[strengthIndexCalculatorProvider] --> Strength
    W --> Day[dayWorkoutsProvider]
    W --> History[historyRepositoryProvider]
    DB --> History
    History --> Days[workoutDaysProvider]
    History --> Save[saveWorkoutEditsUseCaseProvider]
    DB --> User[userRepositoryProvider]
    User --> Profile[currentUserProvider]
    DB --> Sets[setRepositoryProvider]
    Sets --> Actions[Операции с подходами]
    DB --> Entries[workoutExerciseRepositoryProvider]
    Entries --> Finish[completeWorkoutUseCaseProvider]
    W --> Finish
    Theme[themeModeProvider] --> App[MyApp]
```

Стрелки показывают, кто получает данные от провайдера. Для краткости промежуточные сценарии вынесены в таблицу.

## Сценарии

| Модуль | Провайдеры |
| --- | --- |
| Home | `watchWorkoutActivityUseCaseProvider`, `watchStrengthIndexUseCaseProvider`, `watchWorkoutVolumeUseCaseProvider`, `watchWorkoutIntensityUseCaseProvider` |
| Exercises | `watchRecentExercisesUseCaseProvider`, `watchExerciseMuscleGroupsUseCaseProvider`, `watchExerciseTypesUseCaseProvider`, `watchExercisesByCriteriaUseCaseProvider`, `getExerciseByIdUseCaseProvider`, `createExerciseUseCaseProvider` |
| Profile | `getCurrentUserUseCaseProvider`, `createUserProfileUseCaseProvider`, `updateUserProfileUseCaseProvider` |
| Sets | `addSetUseCaseProvider`, `updateSetUseCaseProvider`, `deleteSetUseCaseProvider` |
| Workout | `addExerciseWithFirstSetUseCaseProvider`, `getWorkoutByIdUseCaseProvider`, `getWorkoutWithDetailsUseCaseProvider`, `watchActiveWorkoutWithDetailsUseCaseProvider`, `completeWorkoutUseCaseProvider`, `getActiveWorkoutUseCaseProvider`, `hasActiveWorkoutUseCaseProvider` |
| History | `watchWorkoutDaysUseCaseProvider`, `watchDayWorkoutsUseCaseProvider`, `saveWorkoutEditsUseCaseProvider` |

## Подписки и состояние экранов

[home_providers.dart](../lib/features/home/presentation/providers/home_providers.dart) объявляет четыре независимых потока с `autoDispose`.

| Провайдер | Данные |
|---|---|
| `workoutActivityProvider` | Даты за всю историю для расчёта серии недель |
| `strengthIndexProvider` | Все точки индекса силы из `strengthIndexCalculatorProvider` и репозитория тренировок |
| `workoutVolumeProvider` | Объём последних восьми завершённых тренировок |
| `workoutIntensityProvider` | Интенсивность за тот же период |

[Правила `WritePropagation`](../lib/core/database/app_database.dart) сообщают Drift об изменениях, которые [триггеры](database/triggers.md) внесли в связанные таблицы. После фиксации транзакции подписки получают обновлённые данные.

### [Каталог](../lib/features/exercises/presentation/providers/exercise_presentation_providers.dart)

| Провайдер | Назначение |
|---|---|
| `exerciseMuscleGroupsProvider` и `exerciseTypesProvider` | Два потока уникальных значений через `SELECT DISTINCT`. Запрос имени не сужает варианты фильтров |
| `recentExercisesProvider` | Уникальные упражнения из завершённых тренировок в порядке последнего использования. При отсутствии истории возвращает первые 10 позиций каталога |
| `exerciseSearchProvider((criteria: criteria, page: page))` | Семейство потоков. Ключ состоит из текста, группы, типа и номера страницы с нуля. Результат `ExercisePage` содержит `items` и `hasMore` |

[Список](../lib/features/exercises/presentation/widgets/exercise_results.dart) сохраняет подписки на загруженные страницы. Для страницы из 20 упражнений запрос читает до 21 строки, чтобы определить `hasMore`. При повторе после ошибки `ref.invalidate` сбрасывает только нужную страницу.

### Тренировка и история

| Провайдер | Назначение |
|---|---|
| `hasOngoingWorkoutProvider` | Разовая проверка активной тренировки при запуске |
| `currentWorkoutWithDetailsProvider` | Поток текущей тренировки с упражнениями и подходами. При отсутствии тренировки возвращает `null` |
| `getWorkoutByIdProvider(id)` | Разовое чтение по ID без подробностей |
| `workoutDaysProvider(monday)` | Дни с тренировками за неделю |
| `dayWorkoutsProvider(day)` | Завершённые тренировки за день с упражнениями и подходами |
| [`workoutEditProvider(original)`](../lib/features/history/presentation/providers/workout_edit_controller.dart) | Копия тренировки для редактирования. Временные ключи различают новые блоки одного упражнения до сохранения |

### Профиль и тема

[`currentUserProvider`](../lib/features/profile/presentation/providers/profile_presentation_providers.dart) возвращает `null` до заполнения профиля. После сохранения анкеты экран вызывает `ref.invalidate(currentUserProvider)`.

[`themeModeProvider`](../lib/core/providers/theme_provider.dart) обновляет `MyApp` сразу при переключении темы. Затем контроллер сохраняет выбор в `darkMode`.
