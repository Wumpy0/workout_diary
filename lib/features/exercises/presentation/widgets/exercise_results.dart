import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/entities/exercise_search_criteria.dart';
import '../providers/exercise_presentation_providers.dart';
import 'exercise_list_item.dart';

class ExerciseResults extends ConsumerStatefulWidget {
  final ExerciseSearchCriteria criteria;
  final ValueChanged<ExerciseEntity> onTap;

  const ExerciseResults({
    super.key,
    required this.criteria,
    required this.onTap,
  });

  @override
  ConsumerState<ExerciseResults> createState() => _ExerciseResultsState();
}

class _ExerciseResultsState extends ConsumerState<ExerciseResults> {
  int _lastPage = 0;

  @override
  Widget build(BuildContext context) {
    final exercises = <ExerciseEntity>[];
    Widget? footer;

    for (var page = 0; page <= _lastPage; page++) {
      final provider =
          exerciseSearchProvider((criteria: widget.criteria, page: page));
      final result = ref.watch(provider);
      if (result.hasError) {
        footer = TextButton(
          onPressed: () => ref.invalidate(provider),
          child: const Text('Не удалось загрузить упражнения. Повторить'),
        );
        break;
      }
      final data = result.valueOrNull;
      if (data == null) {
        footer = const Center(child: CircularProgressIndicator());
        break;
      }
      exercises.addAll(data.items);
      if (!data.hasMore) break;
      if (page == _lastPage) {
        // SliverList строит этот элемент только вблизи конца загруженной страницы.
        footer = _NextPage(
          key: ValueKey(page),
          onLoad: () => setState(() => _lastPage++),
        );
      }
    }

    if (exercises.isEmpty && footer == null) {
      return SliverToBoxAdapter(
        child: Text(
          'Упражнения не найдены',
          style: TextStyle(color: context.themeColors.textSecondaryColor),
        ),
      );
    }
    return SliverList.builder(
      itemCount: exercises.length + (footer == null ? 0 : 1),
      itemBuilder: (context, index) {
        if (index == exercises.length) return footer;
        final exercise = exercises[index];
        return ExerciseListItem(
          key: ValueKey(exercise.exerciseId),
          exercise: exercise,
          subtitle: '${exercise.muscleGroup} · ${exercise.type}',
          onTap: () => widget.onTap(exercise),
        );
      },
    );
  }
}

class _NextPage extends StatefulWidget {
  final VoidCallback onLoad;

  const _NextPage({super.key, required this.onLoad});

  @override
  State<_NextPage> createState() => _NextPageState();
}

class _NextPageState extends State<_NextPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.onLoad();
    });
  }

  @override
  Widget build(BuildContext context) {
    return const SizedBox(height: 1);
  }
}
