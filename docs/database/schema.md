# Схема базы данных

[К проекту](../../README.md) · [Триггеры](triggers.md) · [Индексы](indexes.md)

[AppDatabase](../../lib/core/database/app_database.dart) открывает SQLite через Drift. Версия схемы — 1. Рабочий файл `workout_app.db` находится в каталоге документов приложения. Для тестов доступны `AppDatabase.inMemory()` и `AppDatabase.file(file)`.

## Связи

```mermaid
erDiagram
    USERS {
        INTEGER singleton PK
        TEXT name
    }
    WORKOUTS ||--o{ WORKOUT_EXERCISES : "содержит"
    EXERCISES ||--o{ WORKOUT_EXERCISES : "выбрано из каталога"
    WORKOUT_EXERCISES ||--o{ SETS : "содержит"
    WORKOUTS {
        INTEGER workout_id PK
        INTEGER created_at
        INTEGER completed_at
    }
    EXERCISES {
        INTEGER exercise_id PK
        TEXT name UK
    }
    WORKOUT_EXERCISES {
        INTEGER workout_exercise_id PK
        INTEGER workout_id FK
        INTEGER exercise_id FK
    }
    SETS {
        INTEGER set_id PK
        INTEGER workout_exercise_id FK
    }
```

На диаграмме показаны ключи и основные поля. Журнал существует только локально на устройстве, а в `workouts` нет ссылки на профиль, поэтому тренировку можно записать до заполнения анкеты.

Внешние ключи объявлены в схеме. Проверка ссылок зависит от параметра `PRAGMA foreign_keys` конкретного соединения. Приложение явно включает только `recursive_triggers`. В тестовой базе `AppDatabase.inMemory()` значение `foreign_keys` равно 0, поэтому SQLite может принять ссылку на несуществующий ID. За удаление дочерних строк отвечают [триггеры](triggers.md). При сохранении правок репозиторий дополнительно проверяет, что упражнения и подходы принадлежат выбранной тренировке.

## Обозначения

Имена в таблицах соответствуют SQL. Drift преобразует `workout_id` в `workoutId`. Даты хранятся как `INTEGER` в секундах Unix. Поля обязательны, кроме явно отмеченных `NULL`.

### [users](../../lib/core/database/tables/user_table.dart)

| Поле | Тип | Правило |
|---|---|---|
| `singleton` | INTEGER | Первичный ключ со значением по умолчанию 1. Ограничение `CHECK (singleton = 1)` допускает максимум один профиль |
| `name` | TEXT | Имя |
| `birth_date` | INTEGER | Дата рождения или NULL |
| `gender` | TEXT | Пол или NULL |
| `height` | REAL | Рост в сантиметрах или NULL |
| `weight` | REAL | Масса тела в килограммах или NULL |
| `created_at` | INTEGER | Текущее время при создании |
| `updated_at` | INTEGER | При создании получает текущее время, при изменении его задаёт `updateUser` |

ИМТ рассчитывает `UserEntity`. Тема хранится отдельно в SharedPreferences. Масса из профиля не прибавляется к рабочему весу подходов.

### [exercises](../../lib/core/database/tables/exercise_table.dart)

| Поле | Тип | Правило |
|---|---|---|
| `exercise_id` | INTEGER | Первичный ключ упражнения каталога |
| `name` | TEXT | Уникальное исходное название |
| `normalized_name` | TEXT | Сохраняемый вычисляемый столбец для поиска |
| `muscle_group` | TEXT | Группа мышц |
| `type` | TEXT | Тип упражнения |
| `description` | TEXT | Описание, по умолчанию пустая строка |
| `created_at` | INTEGER | Время добавления, по умолчанию текущее |

[Функция SQLite](../../lib/core/database/connection.dart) `normalize_exercise_name` убирает пробелы по краям, приводит текст к нижнему регистру и заменяет «ё» на «е». Например, « ПОДЪЁМ » превращается в «подъем». Уникальность проверяется по `name`, поэтому два разных названия после нормализации могут совпасть. При чтении их порядок уточняет ID.

### [workouts](../../lib/core/database/tables/workout_table.dart)

| Поле | Тип | Правило |
|---|---|---|
| `workout_id` | INTEGER | Первичный ключ тренировки |
| `volume` | REAL | Суммарный объём в кг, исходно 0 |
| `intensity_avg` | REAL | Средняя интенсивность в процентах, 0 при отсутствии оценки |
| `created_at` | INTEGER | Время начала, по умолчанию текущее |
| `completed_at` | INTEGER | Время завершения или NULL у активной тренировки |

История относит запись  дню начала. Для выбранного дня используется полуинтервал от его полуночи включительно до следующей полуночи исключительно. Продолжительность вычисляется в доменной модели.

### [workout_exercises](../../lib/core/database/tables/workout_exercise_table.dart)

| Поле | Тип | Правило |
|---|---|---|
| `workout_exercise_id` | INTEGER | Первичный ключ конкретной записи в тренировке |
| `workout_id` | INTEGER | Ссылка на `workouts.workout_id` |
| `exercise_id` | INTEGER | Ссылка на `exercises.exercise_id` |
| `volume` | REAL | Сумма объёмов подходов записи, исходно 0 |
| `best_estimated_1rm` | REAL | Лучший расчётный максимум записи в кг или NULL |
| `reference_1rm` | REAL | Опорный максимум из предыдущих тренировок в кг или NULL |
| `intensity_avg` | REAL | Среднее положительных интенсивностей подходов записи, исходно 0 |
| `order` | INTEGER | Позиция внутри тренировки. По умолчанию 0 до назначения номера |

Пара `(workout_id, exercise_id)` может повторяться. Например, два блока одного жима дают две строки с разными ID. [Объём](../mathematics/volume.md) учитывает все подходы, а [индекс силы](../mathematics/strength-index.md) использует один лучший результат жима за тренировку.

### [sets](../../lib/core/database/tables/set_table.dart)

| Поле | Тип | Правило |
|---|---|---|
| `set_id` | INTEGER | Первичный ключ подхода |
| `workout_exercise_id` | INTEGER | Ссылка на конкретную запись упражнения |
| `weight` | REAL | Рабочий вес в кг, по умолчанию 0 |
| `reps` | INTEGER | Число повторений, по умолчанию 0 |
| `volume` | REAL | Сохраняемое вычисляемое произведение веса и повторений |
| `estimated_1rm` | REAL | Сохраняемый расчётный максимум на одно повторение в кг |
| `intensity` | REAL | Доля опорного максимума в процентах, по умолчанию 0 |
| `rest_time` | INTEGER | Отдых в секундах, по умолчанию 60 |
| `notes` | TEXT | Заметка, по умолчанию пустая строка |
| `order` | INTEGER | Номер подхода в записи упражнения, исходно 0 |

SQLite сама вычисляет `volume` и `estimated_1rm` при записи строки. Интенсивность зависит от другой таблицы, поэтому её обновляет триггер. Правила отбора подходов описаны в [модели интенсивности](../mathematics/intensity.md).

## Первое открытие

1. [Соединение](../../lib/core/database/connection.dart) регистрирует детерминированную функцию нормализации.
2. `onCreate` создаёт таблицы, индексы, триггеры показателей и порядка.
3. [Начальное заполнение](../../lib/core/database/seed.dart) загружает [каталог](../../assets/exercises.json) и пакетно вставляет `name`, `muscleGroup`, `type` и `description`. Остальные поля получают значения по умолчанию или вычисляются.
4. На каждом открытии `beforeOpen` настраивает временные таблицы и триггеры пересчёта истории.

Приложение читает JSON только при создании базы. Поэтому после замены файла на устройстве с существующим журналом останется прежний каталог. Новую версию каталога можно проверить в `AppDatabase.inMemory()` без риска потерять тренировки. Чтобы добавить упражнения в уже созданную базу, потребуется обновление данных с сохранением ID.
