import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:workout_app/core/database/app_database.dart';
import 'package:workout_app/core/providers/database_providers.dart';
import 'package:workout_app/core/theme/app_theme.dart';
import 'package:workout_app/features/profile/domain/entities/user_entity.dart';
import 'package:workout_app/features/profile/presentation/pages/profile_screen.dart';

void main() {
  test('ИМТ рассчитывается только для заполненных роста и веса', () {
    final user = UserEntity(name: 'Анна', createdAt: DateTime(2026));
    expect(user.bmi, isNull);
    expect(user.copyWith(weight: 64).bmi, isNull);
    expect(user.copyWith(height: 160).bmi, isNull);
    expect(user.copyWith(height: 0, weight: 64).bmi, isNull);
    expect(user.copyWith(height: 160, weight: 64).bmi, closeTo(25, 0.001));
  });

  testWidgets('Профиль сохраняет вес и пересчитывает ИМТ при изменении роста',
      (tester) async {
    final db = AppDatabase.inMemory();
    await tester.runAsync(() => db.createUser(name: 'Анна', height: 170));
    await tester.pumpWidget(ProviderScope(
      overrides: [databaseProvider.overrideWithValue(db)],
      child: MaterialApp(theme: AppTheme.light, home: const ProfileScreen()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('Укажите рост и вес'), findsOneWidget);
    Future<void> edit(String label, String value) async {
      final field = find.text(label);
      await tester.ensureVisible(field);
      await tester.pumpAndSettle();
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), value);
      await tester.tap(find.text('Сохранить'));
      await tester.pumpAndSettle();
    }

    await edit('Вес (кг)', '65,5');
    expect((await db.getCurrentUser())!.weight, 65.5);
    expect(find.text('22.7'), findsOneWidget);
    await edit('Рост (см)', '175');
    expect(find.text('21.4'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(db.close);
  });
}
