import 'set_exception.dart';

class SetValidator {
  static const minWeight = 0.0;
  static const minReps = 1;

  static bool validRestTime(int? seconds) => seconds != null && seconds >= 0;

  void validateSetInput(
      {required double weight, required int reps, required int restTime}) {
    if (!weight.isFinite || weight < minWeight) {
      throw SetValidationException('Введите неотрицательный вес');
    }
    if (reps < minReps) {
      throw SetValidationException('Укажите хотя бы одно повторение');
    }
    if (!validRestTime(restTime)) {
      throw SetValidationException('Введите время отдыха в секундах от 0');
    }
    if (!(weight * reps).isFinite) {
      throw SetValidationException('Слишком большой объём подхода');
    }
  }
}
