import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/core/database/app_database.dart';

void main() {
  test('journal works without a profile and only one profile can be stored', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    expect(await db.getCurrentUser(), isNull);
    final workout = await db.createWorkout();
    expect((await db.getCurrentWorkout())?.workoutId, workout);

    await db.createUser(name: 'First');
    await expectLater(db.createUser(name: 'Second'), throwsException);
    await expectLater(
      db.customStatement("INSERT INTO users (singleton, name) VALUES (2, 'Second')"),
      throwsException,
    );
    expect((await db.getCurrentUser())?.name, 'First');

    await db.updateUser(name: 'Updated');
    expect((await db.getCurrentUser())?.name, 'Updated');
    expect((await db.getCurrentWorkout())?.workoutId, workout);
  });
}
