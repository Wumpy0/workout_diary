part of 'app_database.dart';

String _normalizeExerciseName(String value) =>
    value.trim().toLowerCase().replaceAll('ё', 'е');

final DatabaseSetup _configureSearch = (database) {
  database.createFunction(
    functionName: 'normalize_exercise_name',
    deterministic: true,
    directOnly: false,
    function: (arguments) => _normalizeExerciseName(arguments.single as String),
  );
};

NativeDatabase _fileConnection(File file) =>
    NativeDatabase(file, logStatements: kDebugMode, setup: _configureSearch);

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/workout_app.db');
    return _fileConnection(file);
  });
}
