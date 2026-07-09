import 'package:flutter_test/flutter_test.dart';
import 'package:workout_app/features/profile/domain/entities/user_entity.dart';
import 'package:workout_app/features/profile/domain/usecases/user_exception.dart';
import 'package:workout_app/features/profile/domain/usecases/user_validator.dart';

void main() {
  group('UserValidator', () {
    late UserValidator validator;

    setUp(() {
      validator = UserValidator();
    });

    test('throws for empty name', () {
      expect(
        () => validator.validateUserInput(name: ''),
        throwsA(isA<UserException>().having((e) => e.message, 'message', 'Имя не может быть пустым')),
      );
    });

    test('throws for future birth date', () {
      final futureDate = DateTime.now().add(const Duration(days: 1));

      expect(
        () => validator.validateUserInput(name: 'Alice', birthDate: futureDate),
        throwsA(isA<UserException>().having((e) => e.message, 'message', 'Дата рождения не может быть в будущем')),
      );
    });

    test('throws for empty user name', () {
      final user = UserEntity(
        userId: 1,
        name: '',
        createdAt: DateTime.now(),
      );

      expect(
        () => validator.validateUserData(user),
        throwsA(isA<UserException>().having((e) => e.message, 'message', 'Имя пользователя пусто')),
      );
    });
  });
}
