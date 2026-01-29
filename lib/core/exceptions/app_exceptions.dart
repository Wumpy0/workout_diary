/// Базовое исключение приложения
/// 
/// Все остальные исключения должны наследоваться от этого класса
/// для централизованной обработки ошибок.
abstract class AppException implements Exception {
  final String message;
  final dynamic originalError;
  final StackTrace? stackTrace;

  AppException({
    required this.message,
    this.originalError,
    this.stackTrace,
  });

  @override
  String toString() => message;
}

/// Исключение валидации (ошибка пользователя)
class ValidationException extends AppException {
  ValidationException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение базы данных
class DatabaseException extends AppException {
  DatabaseException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение репозитория
class RepositoryException extends AppException {
  RepositoryException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение сетевой ошибки
class NetworkException extends AppException {
  NetworkException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение аутентификации
class AuthException extends AppException {
  AuthException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение не найденного ресурса
class NotFoundException extends AppException {
  NotFoundException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение дублирования ресурса
class DuplicateException extends AppException {
  DuplicateException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}

/// Исключение неизвестной ошибки
class UnknownException extends AppException {
  UnknownException({
    required super.message,
    super.originalError,
    super.stackTrace,
  });
}
