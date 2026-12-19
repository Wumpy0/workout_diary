import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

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
                      color: context.themeColors.accentColor
                          .withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.create,
                      color: context.themeColors.accentColor,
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
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Создать'),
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
        SnackBar(
          content: Text('Пожалуйста, заполните все обязательные поля'),
          backgroundColor: context.themeColors.errorColor,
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

/// Переиспользуемый текстовый input
class _TextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final int maxLines;

  const _TextField({
    required this.label,
    required this.controller,
    required this.hint,
    this.maxLines = 1,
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
              borderSide: BorderSide(
                color: context.themeColors.accentColor,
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
