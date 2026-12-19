import 'dart:developer' as developer;

import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../exercises/domain/entities/exercise_entity.dart';
import '../../domain/entities/set_entity.dart';
import '../../domain/usecases/set_exception.dart';
import '../../domain/usecases/set_validator.dart';
import '../widgets/exercise_info_card.dart';
import '../widgets/number_wheel_picker.dart';

typedef SetFormData = ({double weight, int reps, int restTime, String notes});

class SetFormScreen extends StatefulWidget {
  final ExerciseEntity exercise;

  /// Подходы в порядке выполнения.
  final List<SetEntity> sets;
  final SetEntity? initialSet;

  /// При ошибке записи форма остаётся открытой.
  final Future<void> Function(SetFormData)? onSave;

  const SetFormScreen({
    super.key,
    required this.exercise,
    this.sets = const [],
    this.onSave,
    this.initialSet,
  });

  bool get isEditing => initialSet != null;

  @override
  State<SetFormScreen> createState() => _SetFormScreenState();
}

class _SetFormScreenState extends State<SetFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final int _setIndex;
  late final TextEditingController _restController;
  late final TextEditingController _notesController;
  bool _isSaving = false;
  late double _weight;
  late int _reps;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialSet;
    _setIndex = widget.sets.indexWhere((set) => set.setId == initial?.setId);
    final source = initial ?? widget.sets.lastOrNull;
    _weight = source?.weight ?? 0;
    _reps = source?.reps ?? 10;
    _restController =
        TextEditingController(text: (source?.restTime ?? 60).toString());
    _notesController = TextEditingController(text: initial?.notes ?? '');
  }

  @override
  void dispose() {
    _restController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    final SetFormData data = (
      weight: _weight,
      reps: _reps,
      restTime: int.parse(_restController.text, radix: 10),
      notes: _notesController.text.trim()
    );
    final save = widget.onSave;
    if (save != null) {
      setState(() => _isSaving = true);
      try {
        await save(data);
      } catch (error, stack) {
        developer.log('Ошибка сохранения подхода',
            error: error, stackTrace: stack);
        if (!mounted) return;
        setState(() => _isSaving = false);
        final message = switch (error) {
          SetNotFoundException(:final message) ||
          SetValidationException(:final message) =>
            message,
          _ => 'Не удалось сохранить подход. Попробуйте ещё раз.',
        };
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(message)));
        return;
      }
    }
    if (mounted) Navigator.pop<SetFormData>(context, data);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return PopScope<SetFormData>(
        canPop: !_isSaving,
        child: AbsorbPointer(
            absorbing: _isSaving,
            child: Scaffold(
              backgroundColor: colors.backgroundColor,
              appBar: AppBar(
                  toolbarHeight: 84,
                  backgroundColor: colors.backgroundColor,
                  elevation: AppConstants.elevationNone,
                  scrolledUnderElevation: 0,
                  centerTitle: false,
                  leadingWidth: 72,
                  titleSpacing: AppConstants.paddingMedium,
                  leading: Padding(
                    padding:
                        const EdgeInsets.only(left: AppConstants.paddingXLarge),
                    child: Center(
                        child: BackButton(
                      color: colors.textPrimaryColor,
                      style: IconButton.styleFrom(
                        fixedSize: const Size.square(48),
                        iconSize: 21,
                        backgroundColor: colors.surfaceColor,
                        shape: CircleBorder(
                            side:
                                BorderSide(color: colors.contrastBorderColor)),
                      ),
                    )),
                  ),
                  title: Text(
                      widget.isEditing ? 'Изменить подход' : 'Добавить подход',
                      style: TextStyle(
                          color: colors.textPrimaryColor,
                          fontSize: (MediaQuery.sizeOf(context).width * .052)
                              .clamp(18.0, 22.0),
                          height: 1.2,
                          fontWeight: AppConstants.fontWeightSemiBold))),
              body: SafeArea(
                  bottom: false,
                  child: Center(
                      child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 560),
                          child: SizedBox.expand(
                              child: Stack(
                                  alignment: Alignment.bottomCenter,
                                  children: [
                                Positioned.fill(
                                    child: SingleChildScrollView(
                                        padding: EdgeInsets.fromLTRB(
                                            24, 10, 24, 112 + bottom),
                                        child: _buildFields())),
                                ..._buildFooter(bottom),
                              ]))))),
            )));
  }

  Widget _buildFields() {
    final colors = context.themeColors;
    final decoration = InputDecoration(
        filled: true,
        fillColor: colors.surfaceColor,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: colors.borderColor)));

    const label = TextStyle(fontWeight: AppConstants.fontWeightSemiBold);
    return Form(
        key: _formKey,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ExerciseInfoCard(
              exercise: widget.exercise,
              sets: widget.sets,
              setIndex: _setIndex < 0 ? widget.sets.length : _setIndex),
          const SizedBox(height: AppConstants.paddingXLarge),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
                child: NumberWheelPicker(
                    label: 'Вес, кг',
                    value: _weight,
                    step: 0.5,
                    minValue: SetValidator.minWeight,
                    allowDecimal: true,
                    onChanged: (value) =>
                        setState(() => _weight = value.toDouble()))),
            const SizedBox(width: 14),
            Expanded(
                child: NumberWheelPicker(
                    label: 'Повторения',
                    value: _reps,
                    step: 1,
                    minValue: SetValidator.minReps,
                    onChanged: (value) =>
                        setState(() => _reps = value.toInt()))),
          ]),
          const SizedBox(height: 22),
          const Text('Время отдыха', style: label),
          const SizedBox(height: AppConstants.paddingSmall),
          TextFormField(
              controller: _restController,
              scrollPadding: const EdgeInsets.only(bottom: 100),
              keyboardType: TextInputType.number,
              decoration: decoration.copyWith(suffixText: 'сек'),
              validator: (text) => !SetValidator.validRestTime(
                      int.tryParse(text ?? '', radix: 10))
                  ? 'Введите время в секундах от 0'
                  : null),
          const SizedBox(height: AppConstants.padding20),
          Text.rich(TextSpan(text: 'Заметка ', style: label, children: [
            TextSpan(
                text: '· необязательно',
                style: TextStyle(
                    color: colors.tertiaryTextColor,
                    fontWeight: AppConstants.fontWeightNormal))
          ])),
          const SizedBox(height: AppConstants.paddingSmall),
          TextFormField(
              controller: _notesController,
              scrollPadding: const EdgeInsets.only(bottom: 100),
              maxLines: 2,
              decoration: decoration.copyWith(
                  hintText: 'Например, тяжело на последних повторах',
                  hintMaxLines: 2)),
        ]));
  }

  List<Widget> _buildFooter(double bottom) {
    final colors = context.themeColors;
    final edge = colors.edgeFadeColor;
    return [
      Positioned(
        bottom: 0,
        left: 0,
        right: 0,
        height: 112 + bottom,
        child: IgnorePointer(
            child: DecoratedBox(
                decoration: BoxDecoration(
                    gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [edge, edge, edge.withAlpha(25), edge.withAlpha(0)],
          stops: [
            0,
            (bottom + 16) / (bottom + 112),
            (bottom + 68) / (bottom + 112),
            1
          ],
        )))),
      ),
      Padding(
          padding: EdgeInsets.fromLTRB(24, 0, 24, 16 + bottom),
          child: FilledButton.icon(
              style: FilledButton.styleFrom(
                  elevation: AppConstants.elevationNone,
                  backgroundColor: colors.accentColor,
                  foregroundColor: colors.onAccentColor,
                  minimumSize: const Size(double.infinity, 52),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                          AppConstants.borderRadiusLarge))),
              onPressed: _isSaving ? null : _submit,
              icon: _isSaving
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.check),
              label: Text(
                  widget.isEditing ? 'Сохранить изменения' : 'Добавить подход',
                  style: const TextStyle(
                      fontWeight: AppConstants.fontWeightSemiBold)))),
    ];
  }
}
