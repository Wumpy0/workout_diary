# Карта провайдеров

Документ описывает текущую реализацию Riverpod в `lib/`. Провайдеры здесь одновременно выполняют две роли: собирают зависимости приложения и предоставляют UI данные/состояние.

## Общая схема

```mermaid
flowchart TD
    Root[ProviderScope<br/>main.dart] --> DB[databaseProvider<br/>AppDatabase]

    DB --> ExRepo[exerciseRepositoryProvider]
    DB --> UserRepo[userRepositoryProvider]
    DB --> WorkoutRepo[workoutRepositoryProvider]
    DB --> WorkoutExerciseRepo[workoutExerciseRepositoryProvider]
    DB --> SetRepo[setRepositoryProvider]

    ExRepo --> ExUseCases[Exercise use cases]
    ExUseCases --> ExUI[Exercise presentation providers]
    UserRepo --> ProfileUseCases[Profile use cases]
    ProfileUseCases --> ProfileUI[Profile presentation providers]
    UserRepo --> UserId[userIdProvider]
    WorkoutRepo --> WorkoutUseCases[Workout use cases]
    WorkoutExerciseRepo --> WorkoutUseCases
    SetRepo --> WorkoutUseCases
    WorkoutUseCases --> WorkoutUI[Workout presentation providers]
    UserId --> WorkoutUI
    WorkoutRepo --> HistoryUseCases[History use cases]
    HistoryUseCases --> HistoryUI[History presentation providers]
    ProfileUseCases --> HistoryUI
```

`ProviderScope` создаётся в `main.dart` и даёт приложению общий контейнер провайдеров. Провайдеры с обычным `Provider` лениво создают зависимости; `FutureProvider` и `StreamProvider` передают асинхронное состояние UI как `AsyncValue`.

## Инфраструктура и репозитории

| Провайдер | Что предоставляет |
| --- | --- |
| `databaseProvider` | Экземпляр `AppDatabase`. Общая зависимость для репозиториев. |
| `exerciseRepositoryProvider` (exercises) | `ExerciseRepositoryImpl`, связанный с базой. |
| `userRepositoryProvider` | `UserRepositoryImpl`, связанный с базой. |
| `workoutRepositoryProvider` | `WorkoutRepositoryImpl`, связанный с базой. |
| `workoutExerciseRepositoryProvider` | `WorkoutExerciseRepositoryImpl`, связанный с базой. |
| `setRepositoryProvider` | `SetRepositoryImpl`, связанный с базой. |

## Use case-провайдеры

Это тонкие фабрики: получают нужный репозиторий через `ref.watch(...)` и создают use case.

| Feature | Провайдеры |
| --- | --- |
| Exercises | `watchAllExercisesUseCaseProvider`, `getExerciseByIdUseCaseProvider`, `createExerciseUseCaseProvider` |
| Profile | `getCurrentUserUseCaseProvider`, `createUserProfileUseCaseProvider`, `updateUserProfileUseCaseProvider` |
| Workout | `getWorkoutByIdUseCaseProvider`, `getWorkoutWithDetailsUseCaseProvider`, `completeWorkoutUseCaseProvider`, `getActiveWorkoutUseCaseProvider`, `hasActiveWorkoutUseCaseProvider`, `watchUserWorkoutsUseCaseProvider` |
| History | `getCompletedWorkoutsUseCaseProvider` |

Сами use case-ы и бизнес-правила находятся в `domain/usecases`, а не в этих фабриках.

## Провайдеры состояния и данных для UI

### Exercises

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `exercisesStreamProvider` | `StreamProvider<List<ExerciseEntity>>` | Следит за списком упражнений через `watchAllExercisesUseCaseProvider`. |
| `getExerciseByIdProvider(id)` | `FutureProvider.autoDispose.family<ExerciseEntity?, int>` | Загружает одно упражнение по ID; экземпляр привязан к ID и может освобождаться, когда на него больше не подписаны. |

### Profile

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `currentUserProvider` | `FutureProvider<UserEntity?>` | Загружает текущего пользователя для профиля. |
| `userIdProvider` | `FutureProvider<int>` | Получает ID пользователя для связанных с пользователем запросов. Сейчас при отсутствии пользователя возвращает `-1`, а не `null`. |

### Workout

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `userWorkoutsStreamProvider` | `StreamProvider<List<WorkoutEntity>>` | Следит за тренировками пользователя через `userIdProvider` и use case наблюдения тренировок. |
| `currentWorkoutProvider` | `FutureProvider<WorkoutEntity?>` | Загружает активную тренировку текущего пользователя. |
| `getWorkoutByIdProvider(id)` | `FutureProvider.autoDispose.family<WorkoutEntity?, int>` | Загружает тренировку по ID. |
| `hasOngoingWorkoutProvider` | `FutureProvider<bool>` | Проверяет наличие активной тренировки; используется, в частности, на splash-экране. |

`features/home/presentation/providers/home_providers.dart` экспортирует `hasOngoingWorkoutProvider` из workout feature; сейчас его читает `SplashScreen`, чтобы выбрать начальный экран приложения.

### History

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `selectedMonthProvider` | `StateProvider<DateTime>` | Выбранный месяц; начальное значение — первый день текущего месяца. |
| `workoutsByMonthProvider` | `FutureProvider<Map<DateTime, List<WorkoutEntity>>>` | Загружает завершённые тренировки за месяц, группирует по дню и сортирует дни от новых к старым. Зависит от выбранного месяца. |
| `dateFormatterProvider` | `Provider<DateFormat>` | Формат даты `d MMMM` для русской локали. |
| `monthFormatterProvider` | `Provider<DateFormat>` | Формат месяца `MMMM yyyy` для русской локали. |

`workoutsByMonthProvider` заново вычисляется при изменении `selectedMonthProvider`, поскольку читает его через `ref.watch`.

## Как читать их в коде

- `ref.watch(provider)` подписывает виджет или другой provider на значение. Изменение зависимости запускает перестроение/пересчёт.
- `ref.read(provider)` получает значение без подписки. Для состояния обычно используется в callback, чтобы изменить его, например `ref.read(selectedMonthProvider.notifier).state = ...`.
- `ref.invalidate(provider)` сбрасывает кэш provider и приводит к повторной загрузке при следующем чтении/подписке.
- Асинхронные providers дают `AsyncValue`: UI обычно обрабатывает состояния `loading`, `error` и `data`.
- `.family` добавляет аргумент к provider (например, ID сущности); `.autoDispose` позволяет очищать его после окончания использования.

## На что обратить внимание

- `userIdProvider` объявлен как `FutureProvider<int>` и возвращает `-1`, если пользователя нет. Поэтому проверка `userId == null` в `userWorkoutsStreamProvider` не соответствует типу и не отсекает этот случай. Провайдеры активной тренировки также передают полученный ID дальше. Это текущее поведение, а не гарантия корректной обработки отсутствующего пользователя.
- `userWorkoutsStreamProvider` преобразует состояния загрузки и ошибки `userIdProvider` в пустой stream; ошибка в этом месте не попадёт в UI как ошибка `AsyncValue`.
- `getCompletedWorkoutsUseCaseProvider` в feature истории использует `workoutRepositoryProvider` из workout data-слоя. Так история не создаёт отдельный экземпляр `WorkoutRepositoryImpl`, но напрямую зависит от data-слоя workout.
- `add_workout_screen.dart` местами читает `databaseProvider` и `userIdProvider` напрямую. Это обход слоя use case; в качестве ориентира для нового кода предпочтительнее вызывать presentation provider/use case, а не обращаться к БД из экрана.
- `workoutsByMonthProvider` группирует тренировки по `createdAt`, хотя грузит завершённые тренировки. Если в предметной логике датой истории должна быть дата завершения, это место стоит отдельно сверить.

## Где искать исходники

- Общая БД: `lib/core/providers/database_providers.dart`
- Exercises: `lib/features/exercises/{data,domain,presentation}/providers/`
- Profile: `lib/features/profile/{data,domain,presentation}/providers/`
- Workout: `lib/features/workout/{data,domain,presentation}/providers/`
- History: `lib/features/history/domain/providers/`, `lib/features/history/presentation/providers/`; use case истории использует репозиторий из `lib/features/workout/data/providers/`
- Корневой `ProviderScope`: `lib/main.dart`
