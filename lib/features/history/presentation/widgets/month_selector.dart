import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';

class MonthSelector extends StatelessWidget {
  final DateTime selectedMonth;
  final Function(DateTime) onMonthChanged;

  const MonthSelector({
    super.key,
    required this.selectedMonth,
    required this.onMonthChanged,
  });

  void _previousMonth() {
    final newMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    onMonthChanged(newMonth);
  }

  void _nextMonth() {
    final newMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    onMonthChanged(newMonth);
  }

  void _showMonthYearPicker(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _MonthYearPickerDialog(
        initialDate: selectedMonth,
        onDateSelected: (newDate) {
          onMonthChanged(newDate);
          Navigator.pop(context);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('MMMM yyyy', 'ru_RU');
    final monthString = formatter.format(selectedMonth);
    final colors = context.themeColors;

    return Container(
      decoration: BoxDecoration(
        color: colors.contrastBackgroundColor,
        border: Border.all(color: colors.contrastBorderColor),
        borderRadius:
            BorderRadius.circular(AppConstants.borderRadiusMedium),
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.paddingMedium,
        vertical: AppConstants.paddingSmall,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios),
            onPressed: _previousMonth,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
            splashRadius: 24,
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => _showMonthYearPicker(context),
              child: Center(
                child: Text(
                  monthString,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: context.themeColors.accentColor,
                    fontWeight: AppConstants.fontWeightSemiBold,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.arrow_forward_ios),
            onPressed: _nextMonth,
            constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            padding: EdgeInsets.zero,
            splashRadius: 24,
          ),
        ],
      ),
    );
  }
}

class _MonthYearPickerDialog extends StatefulWidget {
  final DateTime initialDate;
  final Function(DateTime) onDateSelected;

  const _MonthYearPickerDialog({
    required this.initialDate,
    required this.onDateSelected,
  });

  @override
  State<_MonthYearPickerDialog> createState() => _MonthYearPickerDialogState();
}

class _MonthYearPickerDialogState extends State<_MonthYearPickerDialog> {
  late int selectedYear;
  late int selectedMonth;

  @override
  void initState() {
    super.initState();
    selectedYear = widget.initialDate.year;
    selectedMonth = widget.initialDate.month;
  }
  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;

    return Dialog(
      backgroundColor: colors.backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Text(
              'Выберите месяц и год',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: AppConstants.fontWeightSemiBold,
              ),
            ),
            const SizedBox(height: AppConstants.paddingXLarge),

            // Year selector
            Container(
              decoration: BoxDecoration(
                color: colors.contrastBackgroundColor,
                border: Border.all(
                  color: colors.contrastBorderColor,
                ),
                borderRadius:
                    BorderRadius.circular(AppConstants.borderRadiusMedium),
              ),
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.paddingSmall,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios),
                    onPressed: () {
                      setState(() => selectedYear--);
                    },
                    splashRadius: 24,
                  ),
                  Text(
                    selectedYear.toString(),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: context.themeColors.accentColor,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.arrow_forward_ios),
                    onPressed: () {
                      setState(() => selectedYear++);
                    },
                    splashRadius: 24,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.paddingXLarge),

            // Months grid
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 1.5,
                crossAxisSpacing: AppConstants.paddingMedium,
                mainAxisSpacing: AppConstants.paddingMedium,
              ),
              itemCount: 12,
              itemBuilder: (context, index) {
                final month = index + 1;
                final isSelected = month == selectedMonth;

                return GestureDetector(
                  onTap: () {
                    setState(() => selectedMonth = month);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: isSelected
                          ? context.themeColors.accentColor
                          : colors.contrastBackgroundColor,
                      border: Border.all(
                        color: isSelected
                            ? context.themeColors.accentColor
                            : colors.contrastBorderColor,
                      ),
                      borderRadius: BorderRadius.circular(
                        AppConstants.borderRadiusMedium,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        _getMonthName(month),
                        style: TextStyle(
                          color: isSelected
                              ? context.themeColors.onAccentColor
                              : colors.textPrimaryColor,
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: AppConstants.paddingXLarge),

            // Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Отмена',
                    style: TextStyle(color: context.themeColors.inactiveColor),
                  ),
                ),
                const SizedBox(width: AppConstants.paddingMedium),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.paddingXLarge,
                      vertical: AppConstants.paddingMedium,
                    ),
                  ),
                  onPressed: () {
                    widget.onDateSelected(DateTime(selectedYear, selectedMonth));
                  },
                  child: Text(
                    'Выбрать',
                    style: TextStyle(
                      color: context.themeColors.onAccentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const months = [
      'Янв',
      'Фев',
      'Мар',
      'Апр',
      'Май',
      'Июн',
      'Июл',
      'Авг',
      'Сен',
      'Окт',
      'Ноя',
      'Дек',
    ];
    return months[month - 1];
  }
}
