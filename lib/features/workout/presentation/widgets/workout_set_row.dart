import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../sets/domain/entities/set_entity.dart';
import '../../../sets/presentation/format_set_number.dart';

class WorkoutSetRow extends StatelessWidget {
  const WorkoutSetRow(
      {super.key,
      required this.set,
      required this.number,
      this.onEdit,
      this.onDelete});
  final SetEntity set;
  final int number;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  String get _restLabel => 'Отдых: ${set.restTime} сек';

  void _showNote(BuildContext context, String note) {
    final colors = context.themeColors;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: colors.surfaceColor,
        scrollable: true,
        title: Text('Заметка к подходу $number'),
        content: SelectableText(
          note,
          style: TextStyle(color: colors.textPrimaryColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final secondary = TextStyle(
        color: colors.textSecondaryColor, fontSize: AppConstants.fontSizeSmall);
    final note = set.notes.trim();
    final details = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: kMinInteractiveDimension),
      child: Row(children: [
        SizedBox(
            width: 30,
            child:
                Text('$number', style: secondary, textAlign: TextAlign.center)),
        Expanded(
            child: Text.rich(
                TextSpan(children: [
                  TextSpan(text: formatSetNumber(set.weight)),
                  TextSpan(text: ' кг  ×  ', style: secondary),
                  TextSpan(text: '${set.reps}'),
                  TextSpan(text: ' повт.', style: secondary),
                  TextSpan(text: '\n$_restLabel', style: secondary),
                ]),
                style: TextStyle(
                    color: colors.textPrimaryColor,
                    fontWeight: AppConstants.fontWeightSemiBold))),
        if (note.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.paddingXSmall),
            child: Icon(Icons.sticky_note_2_outlined,
                size: AppConstants.iconSize20, color: colors.accentColor),
          ),
      ]),
    );
    return Row(children: [
      Expanded(
        child: note.isEmpty
            ? details
            : Tooltip(
                message: 'Заметка к подходу $number',
                child: InkWell(
                  onTap: () => _showNote(context, note),
                  child: details,
                ),
              ),
      ),
      if (onEdit != null)
        IconButton(
            tooltip: 'Редактировать подход $number',
            onPressed: onEdit,
            icon: Icon(Icons.edit_outlined,
                size: 18, color: colors.textSecondaryColor)),
      if (onDelete != null)
        IconButton(
            tooltip: 'Удалить подход $number',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline,
                size: 18, color: colors.textSecondaryColor)),
    ]);
  }
}
