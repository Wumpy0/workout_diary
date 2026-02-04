import 'package:flutter/material.dart';

/// Сущность настроек приложения
///
/// Неизменяемая (immutable) сущность, представляющая чистую бизнес-логику.
/// Содержит все пользовательские настройки без деталей реализации.
class AppSettingsEntity {
  const AppSettingsEntity({
    required this.themeMode,
  });

  /// Режим темы (светлая, тёмная или системная)
  final ThemeMode themeMode;

  /// Создать копию с изменёнными полями
  AppSettingsEntity copyWith({
    ThemeMode? themeMode,
  }) {
    return AppSettingsEntity(
      themeMode: themeMode ?? this.themeMode,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsEntity &&
          runtimeType == other.runtimeType &&
          themeMode == other.themeMode;

  @override
  int get hashCode => themeMode.hashCode;

  @override
  String toString() => 'AppSettingsEntity(themeMode: $themeMode)';
}
