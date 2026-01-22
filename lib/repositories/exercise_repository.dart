import '../database/app_database.dart';
import '../models/database/exercise_model.dart';

/// Репозиторий для работы с упражнениями
/// 
/// Предоставляет методы для управления справочником упражнений.
/// Упражнения — это предопределённый набор, который можно расширять.
class ExerciseRepository {
  final AppDatabase _database;

  ExerciseRepository({required AppDatabase database}) : _database = database;

  /// Получить все упражнения
  Future<List<ExerciseModel>> getAllExercises() async {
    final exercises = await _database.getAllExercises();
    return exercises.map(_exerciseDataToModel).toList();
  }

  /// Получить все упражнения (Stream для реактивности)
  Stream<List<ExerciseModel>> watchAllExercises() =>
    _database.watchAllExercises().map(
      (exercises) => exercises.map(_exerciseDataToModel).toList(),
    );

  /// Получить упражнение по ID
  Future<ExerciseModel?> getExerciseById(int exerciseId) async {
    final exercise = await _database.getExerciseById(exerciseId);
    return exercise != null ? _exerciseDataToModel(exercise) : null;
  }

  /// Получить упражнения по мышечной группе
  Future<List<ExerciseModel>> getExercisesByMuscleGroup(String muscleGroup) async {
    final exercises = await _database.getExercisesByMuscleGroup(muscleGroup);
    return exercises.map(_exerciseDataToModel).toList();
  }

  /// Создать новое упражнение
  Future<int> createExercise({
    required String name,
    required String muscleGroup,
    required String type,
    String? description,
  }) =>
    _database.createExercise(
      name: name,
      muscleGroup: muscleGroup,
      type: type,
      description: description,
    );

  /// Удалить упражнение
  Future<int> deleteExercise(int exerciseId) =>
    _database.deleteExercise(exerciseId);

  /// Инициализировать базовые упражнения (вызывается только один раз при первом запуске)
  /// Флаг в SharedPreferences гарантирует, что это выполнится только один раз
  /// Обработка дубликатов добавлена на случай рассинхронизации
  Future<void> initializeDefaultExercises() async {
    final defaultExercises = [
      // Грудь
      ('Жим лёжа', 'Грудь', 'Compound', 'Базовое упражнение для грудных мышц'),
      ('Жим гантелей лёжа', 'Грудь', 'Compound', 'Жим гантелей лёжа'),
      ('Разведение гантелей', 'Грудь', 'Isolation', 'Изолирующее упражнение'),
      
      // Спина
      ('Тяга штанги', 'Спина', 'Compound', 'Базовое упражнение для спины'),
      ('Подтягивания', 'Спина', 'Compound', 'Подтягивания на турнике'),
      ('Тяга на блоке', 'Спина', 'Isolation', 'Тяга на блоке'),
      
      // Плечи
      ('Жим штанги над головой', 'Плечи', 'Compound', 'Жим штанги стоя'),
      ('Разведение гантелей', 'Плечи', 'Isolation', 'Разведение гантелей в стороны'),
      ('Шраги', 'Плечи', 'Isolation', 'Шраги с гантелями'),
      
      // Ноги
      ('Приседания', 'Ноги', 'Compound', 'Приседания со штангой'),
      ('Становая тяга', 'Ноги', 'Compound', 'Становая тяга'),
      ('Жим ногами', 'Ноги', 'Compound', 'Жим ногами в тренажёре'),
      ('Разгибание ног', 'Ноги', 'Isolation', 'Разгибание ног в тренажёре'),
      ('Сгибание ног', 'Ноги', 'Isolation', 'Сгибание ног в тренажёре'),
      
      // Руки
      ('Подъём штанги на бицепс', 'Руки', 'Isolation', 'Подъём штанги стоя'),
      ('Отжимания на брусьях', 'Руки', 'Compound', 'Отжимания на брусьях'),
      ('Подъём гантели на бицепс', 'Руки', 'Isolation', 'Молотки'),
      
      // Кор
      ('Скручивания', 'Кор', 'Isolation', 'Скручивания на полу'),
      ('Планка', 'Кор', 'Isolation', 'Планка'),
      ('Подъём ног', 'Кор', 'Isolation', 'Подъём ног в висе'),
    ];

    // Добавляем упражнения с обработкой дубликатов
    for (final (name, muscleGroup, type, description) in defaultExercises) {
      try {
        await createExercise(
          name: name,
          muscleGroup: muscleGroup,
          type: type,
          description: description,
        );
      } catch (e) {
        // Пропускаем, если упражнение уже существует (UNIQUE constraint)
        if (e.toString().contains('UNIQUE constraint') || e.toString().contains('2067')) {
          continue;
        }
        rethrow; // Пробрасываем другие ошибки
      }
    }
  }

  // ──────────────────────────────────────────────────────────────────
  // PRIVATE HELPER METHODS
  // ──────────────────────────────────────────────────────────────────

  /// Преобразовать ExerciseData (из Drift) в ExerciseModel (для приложения)
  ExerciseModel _exerciseDataToModel(ExerciseData data) => ExerciseModel(
    exerciseId: data.exerciseId,
    name: data.name,
    muscleGroup: data.muscleGroup,
    type: data.type,
    description: data.description,
    createdAt: data.createdAt,
  );
}
