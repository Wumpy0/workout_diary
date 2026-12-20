import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/app_page_bar.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/exercise_entity.dart';
import '../../domain/entities/exercise_search_criteria.dart';
import '../../domain/providers/exercise_domain_providers.dart';
import 'muscle_images.dart';
import '../providers/exercise_presentation_providers.dart';
import '../widgets/add_new_exercise_dialog.dart';

class SelectExerciseScreen extends ConsumerStatefulWidget {
  const SelectExerciseScreen({super.key, required this.onSelect});
  final Future<bool> Function(ExerciseEntity) onSelect;

  @override
  ConsumerState<SelectExerciseScreen> createState() =>
      _SelectExerciseScreenState();
}

class _SelectExerciseScreenState extends ConsumerState<SelectExerciseScreen> {
  final _searchController = TextEditingController();
  String? _muscleGroup;
  String? _type;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _addNewExercise(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final exerciseData = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => const AddNewExerciseDialog(),
    );

    if (exerciseData != null && context.mounted) {
      try {
        final createExerciseUseCase = ref.read(createExerciseUseCaseProvider);

        await createExerciseUseCase(
          name: exerciseData['name'] as String,
          muscleGroup: exerciseData['muscleGroup'] as String,
          type: exerciseData['type'] as String,
          description: exerciseData['description'] as String,
        );

        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Упражнение создано!'),
              backgroundColor: context.themeColors.successColor,
            ),
          );
        }
      } catch (e) {
        if (context.mounted) {
          _showErrorSnackBar(context, 'Ошибка при создании упражнения');
        }
      }
    }
  }

  void _showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: context.themeColors.errorColor,
      ),
    );
  }

  void _pickFilter({
    required List<String> options,
    required String? selected,
    required String allLabel,
    required ValueChanged<String?> onSelected,
  }) {
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) {
        final values = <String?>[null, ...options];

        return ListView.builder(
          shrinkWrap: true,
          itemCount: values.length,
          itemBuilder: (_, index) {
            final value = values[index];

            return ListTile(
              title: Text(value ?? allLabel),
              trailing: value == selected ? const Icon(Icons.check) : null,
              onTap: () {
                Navigator.of(sheetContext).pop();
                onSelected(value);
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final criteria = ExerciseSearchCriteria(
        query: _searchController.text.trim(),
        muscleGroup: _muscleGroup,
        type: _type);

    final exercisesAsync = ref.watch(exerciseSearchProvider(criteria));

    final groups = ref.watch(exerciseMuscleGroupsProvider);
    final types = ref.watch(exerciseTypesProvider);

    final colors = context.themeColors;
    final searchBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: colors.borderColor),
    );

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppPageBar(
        title: 'Добавить тренировку',
        action: (
          icon: Icons.add,
          tooltip: 'Добавить своё упражнение',
          onPressed: () => _addNewExercise(context, ref),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingXLarge),
              child: CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                      child: Column(children: [
                    const SizedBox(height: AppConstants.padding10),
                    TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      textInputAction: TextInputAction.search,
                      style: TextStyle(
                          fontSize: 15, color: colors.textPrimaryColor),
                      decoration: InputDecoration(
                        hintText: 'Поиск упражнений',
                        hintStyle: TextStyle(
                            color: colors.textSecondaryColor, fontSize: 15),
                        prefixIcon: Icon(Icons.search,
                            color: colors.textSecondaryColor, size: 21),
                        filled: true,
                        fillColor: colors.contrastBackgroundColor,
                        contentPadding: const EdgeInsets.symmetric(
                            vertical: AppConstants.paddingMedium),
                        enabledBorder: searchBorder,
                        focusedBorder: searchBorder.copyWith(
                            borderSide: BorderSide(
                                color: colors.accentColor, width: 2)),
                        suffixIcon: _searchController.text.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Очистить поиск',
                                onPressed: () =>
                                    setState(_searchController.clear),
                                icon: const Icon(Icons.close),
                              ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.paddingLarge),
                    Row(children: [
                      Expanded(
                          flex: 100,
                          child: _FilterLabel(
                            _muscleGroup ?? 'Группа мышц',
                            options: groups,
                            onRetry: () =>
                                ref.invalidate(exerciseMuscleGroupsProvider),
                            onSelect: (values) => _pickFilter(
                              options: values,
                              selected: _muscleGroup,
                              allLabel: 'Все группы мышц',
                              onSelected: (value) =>
                                  setState(() => _muscleGroup = value),
                            ),
                          )),
                      const SizedBox(width: AppConstants.padding10),
                      Expanded(
                          flex: 106,
                          child: _FilterLabel(
                            _type ?? 'Тип упражнения',
                            options: types,
                            onRetry: () =>
                                ref.invalidate(exerciseTypesProvider),
                            onSelect: (values) => _pickFilter(
                              options: values,
                              selected: _type,
                              allLabel: 'Все типы',
                              onSelected: (value) =>
                                  setState(() => _type = value),
                            ),
                          )),
                    ]),
                    const SizedBox(height: AppConstants.paddingLarge),
                  ])),
                  exercisesAsync.when<Widget>(
                    loading: () => const SliverToBoxAdapter(
                        child: Center(child: CircularProgressIndicator())),
                    error: (_, stack) => SliverToBoxAdapter(
                        child: TextButton(
                      onPressed: () =>
                          ref.invalidate(exerciseSearchProvider(criteria)),
                      child: const Text(
                          'Не удалось загрузить упражнения. Повторить'),
                    )),
                    data: (exercises) => exercises.isEmpty
                        ? SliverToBoxAdapter(
                            child: Text('Упражнения не найдены',
                                style: TextStyle(
                                    color: colors.textSecondaryColor)))
                        : SliverList.builder(
                            itemCount: exercises.length,
                            itemBuilder: (context, index) {
                              final exercise = exercises[index];
                              final image = muscleImages[exercise.muscleGroup];
                              return ListTile(
                                contentPadding: EdgeInsets.zero,
                                minTileHeight: 75,
                                horizontalTitleGap: 14,
                                leading: SizedBox(
                                    width: 64,
                                    height: 55,
                                    child: Center(
                                      child: image == null
                                          ? Icon(Icons.fitness_center,
                                              color: colors.accentColor)
                                          : Image.asset(
                                              'assets/muscle_maps/$image.png',
                                              width: 50,
                                              height: 55,
                                              fit: BoxFit.contain,
                                              excludeFromSemantics: true),
                                    )),
                                title: Text(exercise.name,
                                    style: TextStyle(
                                        color: colors.textPrimaryColor,
                                        fontSize: AppConstants.fontSizeBase,
                                        fontWeight:
                                            AppConstants.fontWeightSemiBold)),
                                subtitle: Text(
                                    '${exercise.muscleGroup} · ${exercise.type}',
                                    style: TextStyle(
                                        color: colors.textSecondaryColor,
                                        fontSize: AppConstants.fontSize13)),
                                onTap: () async {
                                  final saved = await widget.onSelect(exercise);
                                  if (saved && mounted) {
                                    Navigator.pop(this.context);
                                  }
                                },
                              );
                            },
                          ),
                  ),
                  const SliverToBoxAdapter(
                      child: SizedBox(height: AppConstants.paddingXLarge)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.label,
      {required this.options, required this.onRetry, required this.onSelect});

  final String label;
  final AsyncValue<List<String>> options;
  final VoidCallback onRetry;
  final ValueChanged<List<String>> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    if (options.hasError) {
      return TextButton.icon(
        onPressed: onRetry,
        icon: const Icon(Icons.refresh),
        label: Text('Повторить',
            semanticsLabel: 'Не удалось загрузить $label. Повторить'),
      );
    }
    final values = options.asData?.value;
    return OutlinedButton(
      onPressed:
          values == null || values.isEmpty ? null : () => onSelect(values),
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 40),
        padding:
            const EdgeInsets.symmetric(horizontal: AppConstants.paddingMedium),
        backgroundColor: colors.contrastBackgroundColor,
        foregroundColor: colors.textPrimaryColor,
        side: BorderSide(color: colors.borderColor),
        shape: const StadiumBorder(),
      ),
      child: Row(children: [
        Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: AppConstants.fontSize13,
                    fontWeight: AppConstants.fontWeightNormal))),
        Icon(Icons.keyboard_arrow_down,
            size: 18, color: colors.textSecondaryColor),
      ]),
    );
  }
}
