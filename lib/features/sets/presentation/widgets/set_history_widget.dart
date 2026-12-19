import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/set_entity.dart';
import '../format_set_number.dart';

class SetHistoryWidget extends StatefulWidget {
  final List<SetEntity> sets;
  final SetEntity? previous;

  const SetHistoryWidget({
    super.key,
    required this.sets,
    required this.previous,
  });

  @override
  State<SetHistoryWidget> createState() => _SetHistoryWidgetState();
}

class _SetHistoryWidgetState extends State<SetHistoryWidget> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final sets = widget.sets;
    final previous = widget.previous;
    Widget summary(SetEntity set) =>
        Text('${formatSetNumber(set.weight)} кг × ${set.reps} повт.',
            style: const TextStyle(
                fontWeight: AppConstants.fontWeightSemiBold,
                fontSize: AppConstants.fontSize13));
    return AnimatedSize(
        duration: AppConstants.durationFast,
        alignment: Alignment.topCenter,
        child: Column(children: [
          InkWell(
              onTap: () => setState(() => _isExpanded = !_isExpanded),
              child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 48),
                  child: Row(children: [
                    Expanded(
                        child: Text(
                            _isExpanded || previous == null
                                ? 'Выполненные подходы'
                                : 'Предыдущий подход',
                            style: TextStyle(
                                fontSize: AppConstants.fontSize13,
                                color:
                                    context.themeColors.textSecondaryColor))),
                    if (!_isExpanded && previous != null)
                      Flexible(child: summary(previous)),
                    AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: AppConstants.durationFast,
                        child: const Icon(Icons.keyboard_arrow_down, size: 18)),
                  ]))),
          if (_isExpanded)
            for (final (i, set) in sets.indexed)
              Padding(
                  padding:
                      const EdgeInsets.only(bottom: AppConstants.paddingMedium),
                  child: Row(children: [
                    Expanded(child: Text('${i + 1}-й подход')),
                    Flexible(child: summary(set))
                  ])),
        ]));
  }
}
