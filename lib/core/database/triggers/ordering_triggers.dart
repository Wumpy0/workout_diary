part of '../app_database.dart';

extension _OrderingTriggers on AppDatabase {
  Future<void> _createOrderingTriggers() async {
    // При вставке нового упражнения в тренировку автоматически назначаем порядок
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS assign_workout_exercise_order_on_insert
      AFTER INSERT ON workout_exercises
      FOR EACH ROW
      WHEN NEW."order" IS NULL OR NEW."order" <= 0
      BEGIN
        UPDATE workout_exercises
        SET "order" = (
          COALESCE((SELECT MAX("order") FROM workout_exercises WHERE workout_id = NEW.workout_id), 0) + 1
        )
        WHERE workout_exercise_id = NEW.workout_exercise_id;
      END
    ''');

    // При вставке нового подхода автоматически назначаем порядок внутри упражнения
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS assign_set_order_on_insert
      AFTER INSERT ON sets
      FOR EACH ROW
      WHEN NEW."order" IS NULL OR NEW."order" <= 0
      BEGIN
        UPDATE sets
        SET "order" = (
          COALESCE((SELECT MAX("order") FROM sets WHERE workout_exercise_id = NEW.workout_exercise_id), 0) + 1
        )
        WHERE set_id = NEW.set_id;
      END
    ''');

    // При удалении упражнения/сета пересчитываем порядок плотным образом
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS rebuild_workout_exercise_order_on_delete
      AFTER DELETE ON workout_exercises
      FOR EACH ROW
      BEGIN
        UPDATE workout_exercises
        SET "order" = (
          SELECT rn
          FROM (
            SELECT workout_exercise_id, ROW_NUMBER() OVER (ORDER BY "order", workout_exercise_id) AS rn
            FROM workout_exercises
            WHERE workout_id = OLD.workout_id
          ) AS ranked
          WHERE ranked.workout_exercise_id = workout_exercises.workout_exercise_id
        )
        WHERE workout_id = OLD.workout_id;
      END
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS rebuild_set_order_on_delete
      AFTER DELETE ON sets
      FOR EACH ROW
      BEGIN
        UPDATE sets
        SET "order" = (
          SELECT rn
          FROM (
            SELECT set_id, ROW_NUMBER() OVER (ORDER BY "order", set_id) AS rn
            FROM sets
            WHERE workout_exercise_id = OLD.workout_exercise_id
          ) AS ranked
          WHERE ranked.set_id = sets.set_id
        )
        WHERE workout_exercise_id = OLD.workout_exercise_id;
      END
    ''');

    // При вставке элемента в середину сдвигаем последующие элементы вправо
    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS shift_workout_exercise_order_on_insert
      AFTER INSERT ON workout_exercises
      FOR EACH ROW
      WHEN NEW."order" IS NOT NULL AND NEW."order" > 0
      BEGIN
        UPDATE workout_exercises
        SET "order" = "order" + 1
        WHERE workout_id = NEW.workout_id
          AND workout_exercise_id <> NEW.workout_exercise_id
          AND "order" >= NEW."order";
      END
    ''');

    await customStatement('''
      CREATE TRIGGER IF NOT EXISTS shift_set_order_on_insert
      AFTER INSERT ON sets
      FOR EACH ROW
      WHEN NEW."order" IS NOT NULL AND NEW."order" > 0
      BEGIN
        UPDATE sets
        SET "order" = "order" + 1
        WHERE workout_exercise_id = NEW.workout_exercise_id
          AND set_id <> NEW.set_id
          AND "order" >= NEW."order";
      END
    ''');
  }
}
