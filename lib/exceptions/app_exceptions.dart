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
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение базы данных
class DatabaseException extends AppException {
  DatabaseException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение репозитория
class RepositoryException extends AppException {
  RepositoryException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение сетевой ошибки
class NetworkException extends AppException {
  NetworkException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение аутентификации
class AuthException extends AppException {
  AuthException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение не найденного ресурса
class NotFoundException extends AppException {
  NotFoundException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение дублирования ресурса
class DuplicateException extends AppException {
  DuplicateException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}

/// Исключение неизвестной ошибки
class UnknownException extends AppException {
  UnknownException({
    required String message,
    dynamic originalError,
    StackTrace? stackTrace,
  }) : super(
    message: message,
    originalError: originalError,
    stackTrace: stackTrace,
  );
}
