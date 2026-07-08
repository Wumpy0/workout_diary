# Архитектура типовой feature

Документ описывает рекомендуемую структуру и соглашения для одной feature в приложении (пример: `workout`, `profile`, `exercises`). Цель — четко разделить ответственность между слоями, упростить тестирование и поддержку.

---

## Краткий обзор слоев
- Domain — чистая бизнес-логика, независимая от платформы и фреймворков.
- Data — реализация доступа к данным (API, БД, кэш), модели и преобразования в доменные объекты.
- Presentation — UI, экраны, виджеты, state-management (провайдеры/менеджеры состояний).
- Common — общий код, который используется разными feature (shared providers, виджеты, константы).

Направление зависимостей: Presentation -> Domain -> Data (реализация Data зависит только от Domain через интерфейсы).

---

## Рекомендуемая структура папок внутри feature

feature_name/
- data/
  - models/            # DTO / структуры для хранения/парсинга (JSON, sqlite и т.д.)
  - datasources/       # remote/local data sources (API, local db, shared prefs)
    - remote/
    - local/
  - repositories/      # реализации интерфейсов репозиториев (repository_impl.dart)
  - mappers/           # преобразования между моделями и сущностями
  - exceptions/        # ошибки специфичные для источников данных
- domain/
  - entities/          # доменные модели (чистые объекты, без сериализации)
  - repositories/      # интерфейсы (абстракции) репозиториев
  - usecases/          # юзкейсы / интеракторы — операции над сущностями
  - value_objects/     # (опционально) типы для валидации/специальные значения
- presentation/
  - pages/             # экраны (screens)
  - widgets/           # локальные виджеты, используемые только внутри feature
  - providers/         # state management (Riverpod/Provider/Bloc и т.п.)
  - models/            # presentation models / view models (опционально)
- README.md or docs/   # (опционально) краткая документация по фиче

Пример: `lib/features/workout/data/models/workout_model.dart`, `lib/features/workout/domain/entities/workout_entity.dart`.

---

## Подробно: что и где хранить

### Domain
- entities: чистые структуры с логическими полями, методы должны содержать бизнес-логику (валидация/агрегация).
- repositories: абстрактные классы/интерфейсы, которые описывают, какие операции нужны (без реализации).
- usecases: классы или функции, представляющие одну бизнес-операцию (например `SaveWorkout`, `GetWorkouts`).

Почему: Domain должен быть максимально независим от платформы и внешних библиотек — это упрощает тестирование.

Пример интерфейса:

```dart
// lib/features/workout/domain/repositories/workout_repository.dart
abstract class WorkoutRepository {
  Future<void> saveWorkout(WorkoutEntity workout);
  Future<List<WorkoutEntity>> fetchAllWorkouts();
}
```

### Data
- models: классы, которые соответствуют формату API/БД (с `fromJson` / `toJson`). Они НЕ должны попадать в UI напрямую.
- datasources: низкоуровневый код взаимодействия с API/локальной БД. Разделение на `remote` и `local` упрощает тестирование и кэширование.
- repositories (impl): реализация интерфейсов из domain, здесь выполняется преобразование `Model <-> Entity` и обработка ошибок/кэша.
- mappers: функции/классы для преобразования между моделями и сущностями.

Пример реализации (схематично):

```dart
// lib/features/workout/data/repositories/workout_repository.dart
class WorkoutRepositoryImpl implements WorkoutRepository {
  final WorkoutRemoteDataSource remote;
  final WorkoutLocalDataSource local;

  WorkoutRepositoryImpl({required this.remote, required this.local});

  @override
  Future<void> saveWorkout(WorkoutEntity workout) async {
    final model = WorkoutModel.fromEntity(workout);
    await local.insertWorkout(model);
  }

  @override
  Future<List<WorkoutEntity>> fetchAllWorkouts() async {
    final models = await local.getAll();
    return models.map((m) => m.toEntity()).toList();
  }
}
```

### Presentation
- pages: экраны — только построение UI и вызов провайдеров/методов управления состоянием.
- widgets: переиспользуемые UI-компоненты, не содержащие бизнес-логики.
- providers: управление состоянием — хранит состояние экрана, вызывает `usecases` из domain.
- presentation/models: mappers для отображения (ViewModel), если нужно трансформировать данные специально для UI.

Правило: провайдеры должны зависеть от `usecases`, а не напрямую от `data`-datasources.

Пример потока (UI -> Provider -> Usecase -> Repo интерфейс -> Repo impl -> DataSource):

```mermaid
flowchart LR
  UI[UI / Page / Widget] --> Provider[Provider / StateNotifier]
  Provider --> Usecase[Usecase]
  Usecase --> RepoInterface[Repository (domain interface)]
  RepoInterface --> RepoImpl[RepositoryImpl (data)]
  RepoImpl --> DataSource[DataSource (remote/local)]
  DataSource --> External[(API / DB / SharedPrefs)]
```

---

## Именования и соглашения
- Интерфейс репозитория: `feature_repository.dart` (в `domain/repositories`).
- Реализация: `feature_repository_impl.dart` (в `data/repositories`).
- Модель для API/БД: `feature_model.dart` (в `data/models`).
- DataSource: `feature_remote_data_source.dart`, `feature_local_data_source.dart`.
- Usecase: `get_feature.dart`, `save_feature.dart` или `fetchFeatureUsecase` по стилю команды.
- Provider: `feature_provider.dart` или папка с `notifier`/`state` классами.

Документируйте публичные провайдеры и точки входа (например файл `providers.dart`, который собирает зависимости для feature).

---

## Тестирование
- Unit-тесты для usecases и репозиториев (моки для data sources).
- Widget-тесты для presentation (mock-провайдеры/мок-юзкейсы).
- Integration/feature тесты для полного сценария сохранения/получения данных.

Расположение тестов: `test/features/<feature>/domain/...`, `test/features/<feature>/data/...`, `test/features/<feature>/presentation/...`.

---

## Частые ошибки / антипаттерны
- Логика доступа к сети в провайдерах/виджетах — выносите её в data layer.
- Использование data models в UI — храните domain entities/ view models для presentation.
- Domain зависит от data — всегда держите domain максимально чистым.

---

## Контрольный список при создании новой feature
1. Создать `domain/entities`, `domain/repositories`, `domain/usecases`.
2. Создать `data/models`, `data/datasources`, `data/repositories` (impl) и мапперы.
3. Создать `presentation/pages`, `presentation/widgets`, `presentation/providers`.
4. Добавить регистрацию провайдеров/зависимостей (в `common/providers` или специальном файле компоновки).
5. Написать unit-тесты для usecases и репозиториев.

---

Если хотите, могу дополнить этот файл примерами конкретных классов из вашего репозитория (`workout`, `profile` и т.д.), или сгенерировать шаблон файлов (stubs) для одной feature.
