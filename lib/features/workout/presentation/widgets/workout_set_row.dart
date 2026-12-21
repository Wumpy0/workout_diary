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

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final secondary = TextStyle(
        color: colors.textSecondaryColor, fontSize: AppConstants.fontSizeSmall);
    return Row(children: [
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
              ]),
              style: TextStyle(
                  color: colors.textPrimaryColor,
                  fontWeight: AppConstants.fontWeightSemiBold))),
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
