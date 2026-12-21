import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../workout/domain/entities/workout_metric_point.dart';
import '../../domain/entities/strength_point_entity.dart';
import '../../domain/entities/workout_activity_entity.dart';
import '../../domain/providers/home_domain_providers.dart';

export '../../../workout/presentation/providers/workout_presentation_providers.dart'
    show hasOngoingWorkoutProvider;

const visibleWorkoutCount = 8;

final workoutVolumeProvider =
    StreamProvider.autoDispose<List<WorkoutMetricPoint>>((ref) {
  final watchVolume = ref.watch(watchWorkoutVolumeUseCaseProvider);
  return watchVolume(limit: visibleWorkoutCount);
});

final workoutIntensityProvider =
    StreamProvider.autoDispose<List<WorkoutMetricPoint>>((ref) {
  final watchIntensity = ref.watch(watchWorkoutIntensityUseCaseProvider);
  return watchIntensity(limit: visibleWorkoutCount);
});

final strengthIndexProvider =
    StreamProvider.autoDispose<List<StrengthPointEntity>>((ref) {
  final watchStrengthIndexUseCase =
      ref.watch(watchStrengthIndexUseCaseProvider);
  return watchStrengthIndexUseCase();
});

/// Пересчитываем календарь при смене дня даже без записи в базу.
final workoutActivityProvider =
    StreamProvider.autoDispose<WorkoutActivityEntity>((ref) {
  final watchWorkoutActivityUseCase =
      ref.watch(watchWorkoutActivityUseCaseProvider);
  final now = DateTime.now();
  final tomorrow = DateTime(now.year, now.month, now.day + 1);
  final timer = Timer(tomorrow.difference(now), ref.invalidateSelf);
  final listener = AppLifecycleListener(onResume: () {
    final current = DateTime.now();
    if (!DateUtils.isSameDay(now, current) ||
        current.timeZoneOffset != now.timeZoneOffset) {
      ref.invalidateSelf();
    }
  });
  ref.onDispose(timer.cancel);
  ref.onDispose(listener.dispose);
  return watchWorkoutActivityUseCase();
});
