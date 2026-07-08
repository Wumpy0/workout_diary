import 'package:flutter/material.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';

/// Диалог для добавления нового подхода
class AddSetDialog extends StatefulWidget {
  final ExerciseEntity exercise;

  const AddSetDialog({
    super.key,
    required this.exercise,
  });

  @override
  State<AddSetDialog> createState() => _AddSetDialogState();
}

class _AddSetDialogState extends State<AddSetDialog> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late TextEditingController _restTimeController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _repsController = TextEditingController();
    _restTimeController = TextEditingController(text: '60');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _restTimeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingXLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingSmall),
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo.withOpacity(AppConstants.opacitySmall),
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                    ),
                    child: const Icon(
                      Icons.add_circle,
                      color: AppColors.primaryIndigo,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Добавить подход',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: AppConstants.fontWeightSemiBold),
                        ),
                        Text(
                          widget.exercise.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.tertiaryText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.paddingXLarge),
              // Form fields
              _TextField(
                label: 'Вес (кг)',
                controller: _weightController,
                keyboardType: TextInputType.number,
                hint: '0.0',
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              _TextField(
                label: 'Повторения',
                controller: _repsController,
                keyboardType: TextInputType.number,
                hint: '10',
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              _TextField(
                label: 'Время отдыха (сек)',
                controller: _restTimeController,
                keyboardType: TextInputType.number,
                hint: '60',
              ),
              const SizedBox(height: AppConstants.paddingLarge),
              _TextField(
                label: 'Заметки (опционально)',
                controller: _notesController,
                maxLines: 2,
                hint: 'RIR, самочувствие и т.д.',
              ),
              const SizedBox(height: AppConstants.paddingXLarge),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                        ),
                      ),
                      child: const Text('Отмена'),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitSet,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
                        backgroundColor: AppColors.primaryIndigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                        ),
                      ),
                      child: const Text('Добавить',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitSet() {
    if (_weightController.text.isEmpty || _repsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, заполните вес и повторения'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }

    final setData = {
      'weight': double.tryParse(_weightController.text) ?? 0,
      'reps': int.tryParse(_repsController.text) ?? 0,
      'restTime': int.tryParse(_restTimeController.text) ?? 60,
      'notes': _notesController.text,
    };

    Navigator.pop(context, setData);
  }
}

/// Диалог для добавления нового упражнения
class AddNewExerciseDialog extends StatefulWidget {
  const AddNewExerciseDialog({super.key});

  @override
  State<AddNewExerciseDialog> createState() => _AddNewExerciseDialogState();
}

class _AddNewExerciseDialogState extends State<AddNewExerciseDialog> {
  late TextEditingController _nameController;
  late TextEditingController _muscleGroupController;
  late TextEditingController _typeController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _muscleGroupController = TextEditingController();
    _typeController = TextEditingController();
    _descriptionController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _muscleGroupController.dispose();
    _typeController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.create,
                      color: AppColors.primaryIndigo,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Новое упражнение',
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Form fields
              _TextField(
                label: 'Название упражнения',
                controller: _nameController,
                hint: 'Например: Жим лёжа',
              ),
              const SizedBox(height: 16),
              _TextField(
                label: 'Мышечная группа',
                controller: _muscleGroupController,
                hint: 'Например: Грудь',
              ),
              const SizedBox(height: 16),
              _TextField(
                label: 'Тип упражнения',
                controller: _typeController,
                hint: 'Compound / Isolation',
              ),
              const SizedBox(height: 16),
              _TextField(
                label: 'Описание (опционально)',
                controller: _descriptionController,
                maxLines: 2,
                hint: 'Дополнительная информация',
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Отмена'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submitExercise,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppColors.primaryIndigo,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Создать',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submitExercise() {
    if (_nameController.text.isEmpty ||
        _muscleGroupController.text.isEmpty ||
        _typeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, заполните все обязательные поля'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }

    final exerciseData = {
      'name': _nameController.text,
      'muscleGroup': _muscleGroupController.text,
      'type': _typeController.text,
      'description': _descriptionController.text,
    };

    Navigator.pop(context, exerciseData);
  }
}

/// Диалог для добавления упражнения в текущую тренировку
class AddExerciseToWorkoutDialog extends StatefulWidget {
  final ExerciseEntity exercise;

  const AddExerciseToWorkoutDialog({
    super.key,
    required this.exercise,
  });

  @override
  State<AddExerciseToWorkoutDialog> createState() =>
      _AddExerciseToWorkoutDialogState();
}

class _AddExerciseToWorkoutDialogState
    extends State<AddExerciseToWorkoutDialog> {
  late TextEditingController _weightController;
  late TextEditingController _repsController;
  late TextEditingController _restTimeController;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    _weightController = TextEditingController();
    _repsController = TextEditingController();
    _restTimeController = TextEditingController(text: '60');
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    _restTimeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.successGreen.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      color: AppColors.successGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Добавить упражнение',
                          style: Theme.of(context)
                              .textTheme
                              .titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        Text(
                          widget.exercise.name,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: AppColors.tertiaryText),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '${widget.exercise.muscleGroup} • ${widget.exercise.type}',
                style: const TextStyle(
                  color: AppColors.tertiaryText,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Первый подход',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 16),
              // Form fields
              _TextField(
                label: 'Вес (кг)',
                controller: _weightController,
                keyboardType: TextInputType.number,
                hint: '0.0',
              ),
              const SizedBox(height: 16),
              _TextField(
                label: 'Повторения',
                controller: _repsController,
                keyboardType: TextInputType.number,
                hint: '10',
              ),
              const SizedBox(height: 16),
              _TextField(
                label: 'Время отдыха (сек)',
                controller: _restTimeController,
                keyboardType: TextInputType.number,
                hint: '60',
              ),
              const SizedBox(height: 16),
              _TextField(
                label: 'Заметки (опционально)',
                controller: _notesController,
                maxLines: 2,
                hint: 'RIR, самочувствие и т.д.',
              ),
              const SizedBox(height: 24),
              // Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Отмена'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: AppColors.successGreen,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Добавить',
                          style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _submit() {
    if (_weightController.text.isEmpty || _repsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Пожалуйста, заполните вес и повторения'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
      return;
    }

    final data = {
      'weight': double.tryParse(_weightController.text) ?? 0,
      'reps': int.tryParse(_repsController.text) ?? 0,
      'restTime': int.tryParse(_restTimeController.text) ?? 60,
      'notes': _notesController.text,
    };

    Navigator.pop(context, data);
  }
}

/// Переиспользуемый текстовый input
class _TextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;
  final TextInputType keyboardType;

  const _TextField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium,
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hint,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.contrastBorderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: colors.contrastBorderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(
                color: AppColors.primaryIndigo,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
      ],
    );
  }
}
