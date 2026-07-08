import 'package:flutter_riverpod/flutter_riverpod.dart';

export '../../../../core/providers/init_providers.dart' show appInitializationProvider;
export '../../../workout/presentation/providers/workout_presentation_providers.dart' show hasOngoingWorkoutProvider;

import '../../../../core/providers/init_providers.dart';
import '../../../workout/presentation/providers/workout_presentation_providers.dart';

/// Главный provider для инициализации приложения
/// Объединяет все необходимые инициализации
final mainAppInitProvider = FutureProvider<void>((ref) async {
  // Инициализируем БД
  await ref.watch(appInitializationProvider.future);
  
  // Проверяем наличие активной тренировки при запуске
  await ref.watch(hasOngoingWorkoutProvider.future);
});
