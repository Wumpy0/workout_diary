import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

import 'tables/user_table.dart';
import 'tables/workout_table.dart';
import 'tables/exercise_table.dart';
import 'tables/workout_exercise_table.dart';
import 'tables/set_table.dart';

part 'app_database.g.dart';
part 'connection.dart';
part 'indexes.dart';
part 'seed.dart';
part 'transactions.dart';
part 'triggers/ordering_triggers.dart';
part 'triggers/workout_metrics.dart';
part 'queries/user_queries.dart';
part 'queries/exercise_queries.dart';
part 'queries/workout_queries.dart';
part 'queries/workout_exercise_queries.dart';
part 'queries/set_queries.dart';
part 'queries/analytics_queries.dart';

/// Основная конфигурация базы данных
///
/// Использует Drift для работы с SQLite.
/// Обеспечивает типобезопасность и реактивное программирование.
@DriftDatabase(
  tables: [
    Users,
    Workouts,
    Exercises,
    WorkoutExercises,
    Sets,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.file(File file) : super(_fileConnection(file));

  AppDatabase.inMemory()
      : super(NativeDatabase.memory(setup: _configureSearch));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes();
          await _createMetricTriggers();
          await _createOrderingTriggers();
          await _seedExercises();
        },
        beforeOpen: (_) => _prepareMetricUpdates(),
      );

  // Drift не видит записи, сделанные триггерами SQLite.
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
        WritePropagation(
          on: TableUpdateQuery.onTableName('sets'),
          result: [TableUpdate('workout_exercises'), TableUpdate('workouts')],
        ),
        WritePropagation(
          on: TableUpdateQuery.onTableName('workout_exercises'),
          result: [TableUpdate('workouts'), TableUpdate('sets')],
        ),
        WritePropagation(
          on: TableUpdateQuery.onTableName('workouts'),
          result: [TableUpdate('workout_exercises'), TableUpdate('sets')],
        ),
      ]);
}
