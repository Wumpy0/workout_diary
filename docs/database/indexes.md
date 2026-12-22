# Индексы и планы запросов

[Схема](schema.md) · [Триггеры](triggers.md) · [Поиск в каталоге](../../lib/core/database/queries/exercise_queries.dart)

## [Индексы приложения](../../lib/core/database/indexes.dart)

| Индекс | Столбцы | Задача |
|---|---|---|
| `idx_exercises_name` | `normalized_name` | Обход каталога по алфавиту. При равных строках порядок уточняет `exercise_id`, совпадающий с rowid |
| `idx_workouts_createdAt` | `created_at` | Выборка интервала для истории и обход тренировок в хронологическом порядке |
| `idx_we_workout_exercise` | `workout_id, exercise_id` | Поиск записей внутри тренировки, в том числе повторных блоков одного упражнения |
| `idx_we_exerciseId` | `exercise_id` | Поиск одного упражнения по разным тренировкам. В составном индексе выше первым идёт другой столбец |
| `idx_sets_workoutExerciseId` | `workout_exercise_id` | Чтение всех подходов записи, в том числе при пересчёте итогов |
| `idx_sets_workoutExercise_order` | `workout_exercise_id, "order"` | Уникальный положительный номер подхода в записи |
| `idx_workout_exercises_workout_order` | `workout_id, "order"` | Уникальный положительный номер записи в тренировке |

Последние два индекса включают только строки с `"order" > 0`. Для выборки всех подходов, включая строки с нулевой позицией, служит `idx_sets_workoutExerciseId`.