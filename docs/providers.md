# Карта провайдеров

Документ описывает текущую реализацию Riverpod в `lib/`. Провайдеры здесь одновременно выполняют две роли: собирают зависимости приложения и предоставляют UI данные/состояние.

`themeModeProvider` управляет темой приложения. До запуска `MyApp` контроллер читает настройку из `SharedPreferencesAsync`. По умолчанию используется тёмная тема. Кнопка в профиле переключает тему и сохраняет выбор на устройстве.

## Общая схема

```mermaid
flowchart TD
    Root[ProviderScope<br/>main.dart] --> DB[databaseProvider<br/>AppDatabase]

    Root --> Theme[themeModeProvider]
    Theme --> App[MyApp]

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
    WorkoutRepo --> Volume[watchWorkoutVolumeUseCaseProvider]
    Volume --> VolumeChart[workoutVolumeProvider]

    WorkoutRepo --> Intensity[watchWorkoutIntensityUseCaseProvider]
    Intensity --> IntensityChart[workoutIntensityProvider]
    Strength --> Chart[strengthIndexProvider]
    WorkoutExerciseRepo --> WorkoutUseCases
    SetRepo --> SetUseCases[Set use cases]
    SetUseCases --> SetForm[Добавление, редактирование и удаление подходов]
    WorkoutUseCases --> WorkoutUI[Workout presentation providers]
    DB --> HistoryRepo[historyRepositoryProvider]
    WorkoutRepo --> HistoryRepo
    WorkoutRepo --> HistoryUseCases
    HistoryRepo --> HistoryUseCases[History use cases]
    HistoryUseCases --> HistoryUI[History presentation providers]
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
| `historyRepositoryProvider` | `HistoryRepositoryImpl` для календаря и сохранения изменений. |
| `setRepositoryProvider` | `SetRepositoryImpl`, связанный с базой. |

## Use case-провайдеры

Это тонкие фабрики: получают нужный репозиторий через `ref.watch(...)` и создают use case.

| Feature | Провайдеры |
| --- | --- |
| Home | `watchWorkoutActivityUseCaseProvider`, `watchStrengthIndexUseCaseProvider`, `watchWorkoutVolumeUseCaseProvider`, `watchWorkoutIntensityUseCaseProvider` |
| Exercises | `watchRecentExercisesUseCaseProvider`, `watchExerciseMuscleGroupsUseCaseProvider`, `watchExerciseTypesUseCaseProvider`, `watchExercisesByCriteriaUseCaseProvider`, `getExerciseByIdUseCaseProvider`, `createExerciseUseCaseProvider` |
| Profile | `getCurrentUserUseCaseProvider`, `createUserProfileUseCaseProvider`, `updateUserProfileUseCaseProvider` |
| Sets | `addSetUseCaseProvider`, `updateSetUseCaseProvider`, `deleteSetUseCaseProvider` |
| Workout | `addExerciseWithFirstSetUseCaseProvider`, `getWorkoutByIdUseCaseProvider`, `getWorkoutWithDetailsUseCaseProvider`, `watchActiveWorkoutWithDetailsUseCaseProvider`, `completeWorkoutUseCaseProvider`, `getActiveWorkoutUseCaseProvider`, `hasActiveWorkoutUseCaseProvider` |
| History | `watchWorkoutDaysUseCaseProvider`, `watchDayWorkoutsUseCaseProvider`, `saveWorkoutEditsUseCaseProvider` |

Сами use case-ы и бизнес-правила находятся в `domain/usecases`, а не в этих фабриках.

## Провайдеры состояния и данных для UI

### Exercises

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `recentExercisesProvider` | `StreamProvider.autoDispose<List<ExerciseEntity>>` | Через `watchRecentExercisesUseCaseProvider` показывает уникальные упражнения из завершённых тренировок по убыванию даты завершения. Без истории возвращает первые 10 упражнений по названию. |
| `exerciseMuscleGroupsProvider` | `StreamProvider.autoDispose<List<String>>` | Уникальные группы мышц через `watchExerciseMuscleGroupsUseCaseProvider`. |
| `exerciseTypesProvider` | `StreamProvider.autoDispose<List<String>>` | Уникальные типы упражнений через `watchExerciseTypesUseCaseProvider`. |
| `exerciseSearchProvider((criteria: …, page: …))` | `StreamProvider.autoDispose.family` | Возвращает страницу из 20 упражнений и признак `hasMore`. Подписка на следующую страницу создаётся при прокрутке. Фильтры получают варианты независимо от поиска. |

### Profile

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `currentUserProvider` | `FutureProvider<UserEntity?>` | Загружает текущего пользователя для профиля. |
| `userIdProvider` | `FutureProvider<int>` | Получает ID пользователя для связанных с пользователем запросов. Сейчас при отсутствии пользователя возвращает `-1`, а не `null`. |

### Home

`workoutVolumeProvider` и `workoutIntensityProvider` независимо подписываются на данные восьми последних завершённых тренировок. Каждый запрос выбирает дату и только свой показатель. Когда виджет убран, `autoDispose` освобождает его подписку. Нулевая интенсивность в БД означает отсутствие оценки.

`strengthIndexProvider` возвращает поток точек по завершённым тренировкам. `watchStrengthIndexUseCaseProvider` объединяет данные `WorkoutRepository.watchWorkoutStrengthInputs()` и калькулятор из `strengthIndexCalculatorProvider`. Изменения тренировок, упражнений и подходов приводят к пересчёту истории. Виджет показывает последние восемь тренировок.

SQLite передаёт калькулятору один лучший 1ПМ на упражнение за тренировку. Учитываются подходы с положительным весом на 1–10 повторений. База равна среднему первых трёх сопоставимых результатов. С четвёртого выполнения индекс равен отношению результата к базе, умноженному на 100. Точка и изменение в пунктах усредняются по упражнениям с оценкой. Изменение сравнивает каждое упражнение с его предыдущим сопоставимым выполнением. Тренировки без оценки сохраняются с `index == null`.

`workoutActivityProvider` (`StreamProvider.autoDispose<WorkoutActivityEntity>`) получает только даты начала завершённых тренировок через `watchWorkoutActivityUseCaseProvider`. Календарь показывает текущую и 11 предыдущих недель по локальной дате начала тренировки. Серия учитывает всю историю и прерывается только после полностью пропущенной недели.

При смене дня провайдер обновляется по таймеру или при возврате в приложение. При завершении и удалении тренировки данные обновляет поток репозитория.

### Workout

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `currentWorkoutWithDetailsProvider` | `StreamProvider.autoDispose<WorkoutEntity?>` | Следит за активной тренировкой, упражнениями и подходами через общий JOIN в Drift. |
| `getWorkoutByIdProvider(id)` | `FutureProvider.autoDispose.family<WorkoutEntity?, int>` | Загружает тренировку по ID. |
| `hasOngoingWorkoutProvider` | `FutureProvider<bool>` | Проверяет наличие активной тренировки; используется, в частности, на splash-экране. |

`features/home/presentation/providers/home_providers.dart` экспортирует `hasOngoingWorkoutProvider` из workout feature; сейчас его читает `SplashScreen`, чтобы выбрать начальный экран приложения.

### History

| Провайдер | Тип / результат | Для чего |
| --- | --- | --- |
| `workoutDaysProvider(monday)` | `StreamProvider.autoDispose.family` | Дни с завершёнными тренировками за неделю с понедельника. |
| `dayWorkoutsProvider(day)` | `StreamProvider.autoDispose.family` | Завершённые тренировки за локальный день по времени начала, затем по ID. |
| `workoutEditProvider(original)` | `NotifierProvider.autoDispose.family` | Редактируемая копия `WorkoutEntity` со списками упражнений и подходов. Галочка сохраняет изменения одной транзакцией. Пустой список упражнений удаляет тренировку. |

Календарь получает даты через `historyRepositoryProvider`, а список тренировок за день — через `workoutRepositoryProvider`. При сохранении история повторно читает тренировку через `WorkoutRepository` внутри транзакции. Дата хранится на экране истории. Редактор открывается с неизменяемым снимком выбранной тренировки. При выходе без сохранения копия освобождается.

## Как читать их в коде

- `ref.watch(provider)` подписывает виджет или другой provider на значение. Изменение зависимости запускает перестроение/пересчёт.
- `ref.read(provider)` получает значение без подписки. Для состояния обычно используется в callback, чтобы изменить его.
- `ref.invalidate(provider)` сбрасывает кэш provider и приводит к повторной загрузке при следующем чтении/подписке.
- Асинхронные providers дают `AsyncValue`: UI обычно обрабатывает состояния `loading`, `error` и `data`.
- `.family` добавляет аргумент к provider (например, ID сущности); `.autoDispose` позволяет очищать его после окончания использования.

## На что обратить внимание

- `WorkoutScreen` выбирает `WorkoutExercisesScreen` или `WorkoutSessionScreen` по значению `currentWorkoutWithDetailsProvider` и передаёт обработчики действий.

## Где искать исходники

- Общая БД: `lib/core/providers/database_providers.dart`
- Exercises: `lib/features/exercises/{data,domain,presentation}/providers/`
- Profile: `lib/features/profile/{data,domain,presentation}/providers/`
- Workout: `lib/features/workout/{data,domain,presentation}/providers/`
- History — `lib/features/history/{data,domain,presentation}/providers/`
- Корневой `ProviderScope`: `lib/main.dart`
