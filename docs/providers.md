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
    WorkoutRepo --> Activity[watchWorkoutActivityUseCaseProvider]
    Activity --> Home[workoutActivityProvider]
    WorkoutRepo --> Strength[watchStrengthIndexUseCaseProvider]
    Calculator[strengthIndexCalculatorProvider] --> Strength
    Strength --> Chart[strengthIndexProvider]
    WorkoutExerciseRepo --> WorkoutUseCases
    SetRepo --> WorkoutUseCases
    SetRepo --> SetUseCases[Set use cases]
    SetUseCases --> SetForm[Добавление, редактирование и удаление подходов]
    WorkoutUseCases --> WorkoutUI[Workout presentation providers]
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
| Home | `watchWorkoutActivityUseCaseProvider`, `watchStrengthIndexUseCaseProvider` |
| Exercises | `watchRecentExercisesUseCaseProvider`, `watchExerciseMuscleGroupsUseCaseProvider`, `watchExerciseTypesUseCaseProvider`, `watchExercisesByCriteriaUseCaseProvider`, `getExerciseByIdUseCaseProvider`, `createExerciseUseCaseProvider` |
| Profile | `getCurrentUserUseCaseProvider`, `createUserProfileUseCaseProvider`, `updateUserProfileUseCaseProvider` |
| Sets | `addSetUseCaseProvider`, `updateSetUseCaseProvider`, `deleteSetUseCaseProvider` |
| Workout | `addExerciseWithFirstSetUseCaseProvider`, `getWorkoutByIdUseCaseProvider`, `getWorkoutWithDetailsUseCaseProvider`, `completeWorkoutUseCaseProvider`, `getActiveWorkoutUseCaseProvider`, `hasActiveWorkoutUseCaseProvider`, `watchUserWorkoutsUseCaseProvider` |
| History | `getCompletedWorkoutsUseCaseProvider` |

Сами use case-ы и бизнес-правила находятся в `domain/usecases`, а не в этих фабриках.

## Провайдеры состояния и данных для UI

### Exercises

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `recentExercisesProvider` | `StreamProvider.autoDispose<List<ExerciseEntity>>` | Через `watchRecentExercisesUseCaseProvider` показывает уникальные упражнения из завершённых тренировок по убыванию даты завершения. Без истории возвращает первые 10 упражнений по названию. |
| `exerciseMuscleGroupsProvider` | `StreamProvider.autoDispose<List<String>>` | Уникальные группы мышц через `watchExerciseMuscleGroupsUseCaseProvider`. |
| `exerciseTypesProvider` | `StreamProvider.autoDispose<List<String>>` | Уникальные типы упражнений через `watchExerciseTypesUseCaseProvider`. |
| `exerciseSearchProvider(criteria)` | `StreamProvider.autoDispose.family<List<ExerciseEntity>, ExerciseSearchCriteria>` | Результаты поиска через `watchExercisesByCriteriaUseCaseProvider`. Фильтры получают варианты независимо от поиска. |
| `getExerciseByIdProvider(id)` | `FutureProvider.autoDispose.family<ExerciseEntity?, int>` | Загружает одно упражнение по ID; экземпляр привязан к ID и может освобождаться, когда на него больше не подписаны. |

### Profile

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `currentUserProvider` | `FutureProvider<UserEntity?>` | Загружает текущего пользователя для профиля. |
| `userIdProvider` | `FutureProvider<int>` | Получает ID пользователя для связанных с пользователем запросов. Сейчас при отсутствии пользователя возвращает `-1`, а не `null`. |

### Home

`strengthIndexProvider` возвращает поток точек по завершённым тренировкам. `watchStrengthIndexUseCaseProvider` объединяет данные `WorkoutRepository.watchWorkoutStrengthInputs()` и калькулятор из `strengthIndexCalculatorProvider`. Изменения тренировок, упражнений и подходов приводят к пересчёту истории. Виджет показывает последние восемь тренировок.

Для каждого упражнения калькулятор берёт лучший результат по Эпли среди подходов с положительным весом на 3–10 повторений. База равна среднему первых трёх сопоставимых результатов. С четвёртого выполнения индекс равен отношению результата к базе, умноженному на 100. Точка и изменение в пунктах усредняются по упражнениям с оценкой. Изменение сравнивает каждое упражнение с его предыдущим сопоставимым выполнением. Тренировки без оценки сохраняются с `index == null`.

`workoutActivityProvider` (`StreamProvider.autoDispose<WorkoutActivityEntity>`) наблюдает за завершёнными тренировками через `watchWorkoutActivityUseCaseProvider`. Календарь показывает текущую и 11 предыдущих недель по локальной дате начала тренировки. Серия учитывает всю историю и прерывается только после полностью пропущенной недели.

При смене дня провайдер обновляется по таймеру или при возврате в приложение. При завершении и удалении тренировки данные обновляет поток репозитория.

### Workout

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `userWorkoutsStreamProvider` | `StreamProvider<List<WorkoutEntity>>` | Следит за тренировками через `watchUserWorkoutsUseCaseProvider`. |
| `currentWorkoutWithDetailsProvider` | `FutureProvider<WorkoutEntity?>` | Загружает активную тренировку вместе с упражнениями и подходами. |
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
