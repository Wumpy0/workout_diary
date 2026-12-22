part of 'app_database.dart';

extension _DatabaseSeed on AppDatabase {
  /// Заполняет справочник из каталога, включённого в сборку.
  Future<void> _seedExercises() async {
    final source = await rootBundle.loadString('assets/exercises.json');
    final catalog = jsonDecode(source) as List<dynamic>;
    final rows = [
      for (final entry in catalog.cast<Map<String, dynamic>>())
        ExercisesCompanion.insert(
          name: entry['name'] as String,
          muscleGroup: entry['muscleGroup'] as String,
          type: entry['type'] as String,
          description: Value(entry['description'] as String? ?? ''),
        ),
    ];

    await batch((batch) => batch.insertAll(exercises, rows));
  }
}
