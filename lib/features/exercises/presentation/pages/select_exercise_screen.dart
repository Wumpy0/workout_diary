import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../domain/providers/exercise_domain_providers.dart';
import '../../domain/entities/exercise_search_criteria.dart';
import '../providers/exercise_presentation_providers.dart';
import '../../../workout/presentation/widgets/dialogs.dart';

class SelectExerciseScreen extends ConsumerStatefulWidget {
  const SelectExerciseScreen({super.key});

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

        ref.invalidate(exercisesStreamProvider);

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
    final criteria =
        ExerciseSearchCriteria(
          query: _searchController.text.trim(),
          muscleGroup: _muscleGroup,
          type: _type
        );

    final exercisesAsync = ref.watch(exerciseSearchProvider(criteria));

    final catalogAsync = ref.watch(exercisesStreamProvider);
    final catalog = catalogAsync.asData?.value;

    final groups = (catalog ?? const [])
        .map((exercise) => exercise.muscleGroup)
        .toSet()
        .toList()
      ..sort();

    final types = (catalog ?? const [])
        .map((exercise) => exercise.type)
        .toSet()
        .toList()
      ..sort();

    final colors = context.themeColors;
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton.filled(
                    tooltip:
                        MaterialLocalizations.of(context).backButtonTooltip,
                    style: IconButton.styleFrom(
                      backgroundColor: colors.contrastBackgroundColor,
                      foregroundColor: colors.textPrimaryColor,
                    ),
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  IconButton.filled(
                    tooltip: 'Добавить своё упражнение',
                    onPressed: () => _addNewExercise(context, ref),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Название упражнения',
                  prefixIcon: const Icon(Icons.search),
                  isDense: true,
                  filled: true,
                  fillColor: colors.contrastBackgroundColor,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(32),
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Очистить поиск',
                          onPressed: () => setState(_searchController.clear),
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              Row(
                children: [
                  Expanded(
                      flex: 5, child: _FilterLabel(
                        _muscleGroup ?? 'Все группы мышц',
                        onTap: () => _pickFilter(
                          options: groups,
                          selected: _muscleGroup,
                          allLabel: 'Все группы мышц',
                          onSelected: (value) => setState(() => _muscleGroup = value),
                        )
                      )
                    ),
                  Container(width: 1, height: 18, color: colors.borderColor),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 4, 
                    child: _FilterLabel(
                      _type ?? 'Все типы',
                      onTap: () => _pickFilter(
                        options: types,
                        selected: _type,
                        allLabel: 'Все типы',
                        onSelected: (value) => setState(() => _type = value),
                      )
                    )
                  )
                ],
              ),
              Divider(height: 1, color: colors.borderColor),
              Expanded(
                child: exercisesAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (err, stack) => Center(child: Text('Ошибка: $err')),
                  data: (exercises) => exercises.isEmpty
                      ? const Center(child: Text('Ничего не найдено'))
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(
                              child: ListView.separated(
                                itemCount: exercises.length,
                                separatorBuilder: (_, index) => Divider(
                                    height: 1, color: colors.borderColor),
                                itemBuilder: (context, index) {
                                  final exercise = exercises[index];
                                  final image =
                                      _muscleImages[exercise.muscleGroup];
                                  return ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: SizedBox(
                                      width: 52,
                                      height: 56,
                                      child: image == null
                                          ? Icon(Icons.fitness_center,
                                              color: scheme.primary)
                                          : Image.asset(
                                              'assets/muscle_maps/$image.png',
                                              excludeFromSemantics: true),
                                    ),
                                    title: Text(exercise.name,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleSmall),
                                    subtitle: Text(
                                        '${exercise.muscleGroup} · ${exercise.type}'),
                                    trailing: const Icon(Icons.chevron_right,
                                        size: 18),
                                    onTap: () =>
                                        Navigator.pop(context, exercise),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterLabel extends StatelessWidget {
  const _FilterLabel(this.label, {this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, size: 18),
          ],
        ),
      ),
    );
  }
}

const _muscleImages = {
  'Бицепс': 'biceps',
  'Голень': 'lower_leg',
  'Грудь': 'chest',
  'Задняя поверхность бедра': 'hamstrings',
  'Квадрицепс': 'quadriceps',
  'Отводящие мышцы бедра': 'hip_abductors',
  'Плечи': 'shoulders',
  'Предплечья': 'forearms',
  'Пресс': 'abs',
  'Приводящие мышцы бедра': 'hip_adductors',
  'Спина': 'back',
  'Трицепс': 'triceps',
  'Шея': 'neck',
  'Ягодицы': 'glutes',
};
