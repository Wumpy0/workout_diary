class SetException implements Exception {
  final String message;

  SetException(this.message);

  @override
  String toString() => message;
}

class SetValidationException extends SetException {
  SetValidationException(super.message);
}

class SetNotFoundException extends SetException {
  SetNotFoundException() : super('Подход больше не существует');
}
