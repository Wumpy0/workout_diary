import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/data/models/exercise_model.dart';
import '../../data/models/set_model.dart';

/// Развёртываемый виджет упражнения с подходами
class ExpandableExerciseWidget extends StatefulWidget {
  final ExerciseModel exercise;
  final List<SetModel> sets;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;

  const ExpandableExerciseWidget({
    super.key,
    required this.exercise,
    required this.sets,
    required this.onAddSet,
    required this.onRemoveExercise,
  });

  @override
  State<ExpandableExerciseWidget> createState() =>
      _ExpandableExerciseWidgetState();
}

class _ExpandableExerciseWidgetState extends State<ExpandableExerciseWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final borderColor =
        isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);
    final textColor =
        isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          // Header with exercise name
          InkWell(
            onTap: _toggleExpansion,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Exercise icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(
                      Icons.fitness_center,
                      color: AppColors.primaryIndigo,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  // Exercise info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.exercise.name,
                          style: TextStyle(
                            color: textColor,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.exercise.muscleGroup} • ${widget.sets.length} подходов',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Expand icon with animation
                  RotationTransition(
                    turns: Tween<double>(begin: 0, end: 0.5)
                        .animate(_animationController),
                    child: const Icon(
                      Icons.expand_more,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Expanded content
          if (_isExpanded) ...[
            Container(
              height: 1,
              color: borderColor,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sets list
                  if (widget.sets.isNotEmpty) ...[
                    Text(
                      'Подходы',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: widget.sets.length,
                      itemBuilder: (context, index) {
                        final set = widget.sets[index];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _SetRow(set: set, index: index + 1),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                  ] else ...[
                    const Text(
                      'Нет подходов',
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  // Add set button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onAddSet,
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Добавить подход'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryIndigo.withOpacity(0.1),
                        foregroundColor: AppColors.primaryIndigo,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Widget для отображения строки подхода
class _SetRow extends StatelessWidget {
  final SetModel set;
  final int index;

  const _SetRow({
    required this.set,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final rowColor = isDarkMode
        ? const Color(0xFF0F172A).withOpacity(0.5)
        : const Color(0xFFFFFFFF).withOpacity(0.5);
    final textColor =
        isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: rowColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Подход $index',
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _SetInfo(
                    label: 'Вес',
                    value: '${set.weight.toStringAsFixed(1)} кг',
                  ),
                  _SetInfo(
                    label: 'Повторения',
                    value: '${set.reps}',
                  ),
                  _SetInfo(
                    label: 'Отдых',
                    value: '${set.restTime}с',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Widget для информации о подходе
class _SetInfo extends StatelessWidget {
  final String label;
  final String value;

  const _SetInfo({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Color(0xFF94A3B8),
            fontSize: 11,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.primaryIndigo,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
