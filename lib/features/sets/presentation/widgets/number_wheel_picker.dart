import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../format_set_number.dart';

class NumberWheelPicker extends StatefulWidget {
  final String label;
  final num value;
  final num step;
  final num minValue;
  final ValueChanged<num> onChanged;
  final bool allowDecimal;

  const NumberWheelPicker({
    super.key,
    required this.label,
    required this.value,
    required this.step,
    required this.minValue,
    required this.onChanged,
    this.allowDecimal = false,
  });

  @override
  State<NumberWheelPicker> createState() => _NumberWheelPickerState();
}

class _NumberWheelPickerState extends State<NumberWheelPicker> {
  final _focusNode = FocusNode();
  late final _controller =
      TextEditingController(text: formatSetNumber(widget.value));
  double _dragOffset = 0;
  late num _currentValue = widget.value;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      if (_focusNode.hasFocus) {
        _controller.selection =
            TextSelection(baseOffset: 0, extentOffset: _controller.text.length);
      } else if (_parseValue(_controller.text) != null) {
        _controller.text = formatSetNumber(_currentValue);
      }
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  num? _parseValue(String text) {
    final value = widget.allowDecimal
        ? double.tryParse(text.replaceAll(',', '.'))
        : int.tryParse(text, radix: 10);
    return value != null && value.isFinite && value >= widget.minValue
        ? value
        : null;
  }

  num _nextValue(int direction) {
    final value =
        math.max(widget.minValue, _currentValue + direction * widget.step);
    return widget.allowDecimal
        ? double.parse(value.toStringAsFixed(10))
        : value;
  }

  void _changeValue(int direction) {
    _focusNode.unfocus();
    _currentValue = _nextValue(direction);
    _controller.text = formatSetNumber(_currentValue);
    widget.onChanged(_currentValue);
  }

  void _handleDrag(DragUpdateDetails details) {
    _dragOffset += details.delta.dy;
    final steps = (_dragOffset / 40).truncate();
    if (steps != 0) {
      _changeValue(-steps);
      _dragOffset -= steps * 40;
    }
    if (_currentValue == widget.minValue && _dragOffset > 0) _dragOffset = 0;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    Widget neighbor(int direction) {
      final value = _nextValue(direction);
      if (value == _currentValue) return const SizedBox(height: 32);
      return SizedBox(
          height: 32,
          width: double.infinity,
          child: InkWell(
            onTap: () => _changeValue(direction),
            child: Center(
                child: Transform.translate(
                    offset: Offset(0, _dragOffset * 0.4),
                    child: Text(formatSetNumber(value),
                        style: TextStyle(
                            color: colors.tertiaryTextColor, fontSize: 17)))),
          ));
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(widget.label,
          style: const TextStyle(fontWeight: AppConstants.fontWeightSemiBold)),
      const SizedBox(height: AppConstants.paddingSmall),
      GestureDetector(
        onVerticalDragUpdate: _handleDrag,
        onVerticalDragEnd: (_) => setState(() => _dragOffset = 0),
        onVerticalDragCancel: () => setState(() => _dragOffset = 0),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 5),
          decoration: BoxDecoration(
              color: colors.surfaceColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: colors.borderColor)),
          child: Column(children: [
            neighbor(-1),
            TextFormField(
              controller: _controller,
              focusNode: _focusNode,
              textAlign: TextAlign.center,
              keyboardType:
                  TextInputType.numberWithOptions(decimal: widget.allowDecimal),
              style: TextStyle(
                  fontSize: 29,
                  height: 1.15,
                  fontWeight: AppConstants.fontWeightSemiBold,
                  color: colors.textPrimaryColor),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 7),
                filled: true,
                fillColor: colors.accentSurfaceColor,
                errorMaxLines: 2,
              ).withFieldBorder(OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: colors.accentBorderColor),
              )),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (text) => _parseValue(text ?? '') != null
                  ? null
                  : widget.allowDecimal
                      ? 'Вес от 0 кг'
                      : 'Целое число от 1',
              onChanged: (text) {
                final value = _parseValue(text);
                if (value != null) {
                  _currentValue = value;
                  widget.onChanged(value);
                }
              },
            ),
            neighbor(1),
          ]),
        ),
      ),
    ]);
  }
}
