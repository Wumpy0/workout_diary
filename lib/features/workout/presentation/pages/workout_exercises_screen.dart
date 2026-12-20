import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page_bar.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../../exercises/presentation/providers/exercise_presentation_providers.dart';
import '../../../exercises/presentation/widgets/exercise_list_item.dart';
import '../../../exercises/presentation/widgets/exercise_search_field.dart';
import '../widgets/workout_scaffold.dart';

class WorkoutExercisesScreen extends ConsumerStatefulWidget {
  const WorkoutExercisesScreen(
      {super.key, required this.onSearch, required this.onSelect});
  final ValueChanged<String> onSearch;
  final ValueChanged<ExerciseEntity> onSelect;

  @override
  ConsumerState<WorkoutExercisesScreen> createState() {
    return _WorkoutExercisesScreenState();
  }
}

class _WorkoutExercisesScreenState
    extends ConsumerState<WorkoutExercisesScreen> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final recent = ref.watch(recentExercisesProvider);
    return WorkoutScaffold(
      appBar: const AppPageBar(title: 'Упражнения', showBackButton: false),
      buttonIcon: Icons.more_horiz,
      buttonTooltip: 'Все упражнения',
      onPressed: () => widget.onSearch(''),
      body: CustomScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const SizedBox(height: AppConstants.padding10),
                ExerciseSearchField(
                    controller: _controller, onSubmitted: widget.onSearch),
                const Center(child: _ExerciseTabs()),
              ])),
          recent.when<Widget>(
            loading: () => const SliverToBoxAdapter(
                child: Center(child: CircularProgressIndicator())),
            error: (_, stack) => SliverToBoxAdapter(
                child: TextButton(
                    onPressed: () => ref.invalidate(recentExercisesProvider),
                    child: const Text(
                        'Не удалось загрузить упражнения. Повторить'))),
            data: (items) => items.isEmpty
                ? const SliverToBoxAdapter(child: Text('Упражнения не найдены'))
                : SliverList.builder(
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final exercise = items[index];
                      return ExerciseListItem(
                          exercise: exercise,
                          subtitle: exercise.muscleGroup,
                          expanded: false,
                          onTap: () {
                            FocusScope.of(context).unfocus();
                            widget.onSelect(exercise);
                          });
                    }),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 96)),
        ],
      ),
    );
  }
}

class _ExerciseTabs extends StatelessWidget {
  const _ExerciseTabs();

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Container(
      width: 240,
      margin: const EdgeInsets.symmetric(vertical: AppConstants.paddingSmall),
      padding: const EdgeInsets.all(3),
      decoration: ShapeDecoration(
          color: colors.contrastBackgroundColor,
          shape: StadiumBorder(side: BorderSide(color: colors.borderColor))),
      child: DefaultTextStyle(
          style: const TextStyle(fontSize: AppConstants.fontSize13),
          child: Row(children: [
            Expanded(
                child: Semantics(
                    selected: true,
                    button: true,
                    child: Container(
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(minHeight: 33),
                      decoration: ShapeDecoration(
                          shape: const StadiumBorder(),
                          color: colors.borderColor),
                      child: Text('Недавние',
                          style: TextStyle(color: colors.textPrimaryColor)),
                    ))),
            Expanded(
                child: Semantics(
                    enabled: false,
                    button: true,
                    child: Center(
                        child: Text('Шаблоны',
                            style: TextStyle(
                                color: colors.textSecondaryColor
                                    .withAlpha(175)))))),
          ])),
    );
  }
}
