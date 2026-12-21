import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/providers/theme_provider.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/providers/profile_domain_providers.dart';
import '../../domain/usecases/user_exception.dart';
import '../providers/profile_presentation_providers.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserProvider);

    return userAsync.when(
      loading: () => const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, stack) => Scaffold(
        body: Center(
          child: Text('Ошибка: $err'),
        ),
      ),
      data: (user) {
        return Scaffold(
          body: SafeArea(
            child: SingleChildScrollView(
              child: Stack(
                children: [
                  user == null
                      ? _buildCreateUserScreen(context, ref)
                      : Column(
                          children: [
                            _buildProfileHeader(context, user),
                            Padding(
                              padding: const EdgeInsets.all(
                                  AppConstants.paddingLarge),
                              child: Column(
                                children: [
                                  _ProfileField(
                                    label: 'Имя',
                                    value: user.name,
                                    icon: Icons.person,
                                    onEdit: (newValue) => _updateUserField(
                                        context, ref, 'name', newValue, user),
                                  ),
                                  _ProfileField(
                                    label: 'Дата рождения',
                                    value: user.birthDate != null
                                        ? _formatDate(user.birthDate!)
                                        : 'Не указана',
                                    icon: Icons.calendar_today,
                                    onEdit: (newValue) async {
                                      final date = await showDatePicker(
                                        context: context,
                                        initialDate:
                                            user.birthDate ?? DateTime.now(),
                                        firstDate: DateTime(1950),
                                        lastDate: DateTime.now(),
                                      );
                                      if (date != null && context.mounted) {
                                        _updateUserField(context, ref,
                                            'birthDate', date, user);
                                      }
                                    },
                                    isDate: true,
                                  ),
                                  _ProfileField(
                                    label: 'Пол',
                                    value: user.gender ?? 'Не указан',
                                    icon: Icons.wc,
                                    onEdit: (newValue) async {
                                      final selected = await showDialog<String>(
                                        context: context,
                                        builder: (context) => _GenderDialog(
                                          currentValue: user.gender,
                                        ),
                                      );
                                      if (selected != null && context.mounted) {
                                        _updateUserField(context, ref, 'gender',
                                            selected, user);
                                      }
                                    },
                                    isDropdown: true,
                                  ),
                                  _ProfileField(
                                    label: 'Рост (см)',
                                    value: user.height != null
                                        ? user.height!.toStringAsFixed(1)
                                        : 'Не указан',
                                    icon: Icons.height,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    onEdit: (newValue) => _updateUserField(
                                      context,
                                      ref,
                                      'height',
                                      newValue,
                                      user,
                                    ),
                                  ),
                                  _ProfileField(
                                    label: 'Вес (кг)',
                                    value: user.weight?.toStringAsFixed(1) ??
                                        'Не указан',
                                    icon: Icons.monitor_weight_outlined,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    onEdit: (newValue) => _updateUserField(
                                      context,
                                      ref,
                                      'weight',
                                      newValue,
                                      user,
                                    ),
                                  ),
                                  _ProfileField(
                                    label: 'Индекс массы тела (ИМТ)',
                                    value: user.bmi?.toStringAsFixed(1) ??
                                        'Укажите рост и вес',
                                    icon: Icons.calculate_outlined,
                                    onEdit: null,
                                    isReadOnly: true,
                                  ),
                                  _ProfileField(
                                    label: 'Дата создания профиля',
                                    value: _formatDate(user.createdAt),
                                    icon: Icons.info,
                                    onEdit: null,
                                    isReadOnly: true,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                  const Positioned(
                    top: AppConstants.paddingSmall,
                    right: AppConstants.paddingSmall,
                    child: _ThemeToggleButton(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateUserField(
    BuildContext context,
    WidgetRef ref,
    String field,
    dynamic value,
    UserEntity user,
  ) async {
    try {
      final updateUserProfileUseCase =
          ref.read(updateUserProfileUseCaseProvider);
      UserEntity updatedUser = user;

      switch (field) {
        case 'name':
          updatedUser = user.copyWith(name: value as String);
          break;
        case 'birthDate':
          updatedUser = user.copyWith(birthDate: value as DateTime?);
          break;
        case 'gender':
          updatedUser = user.copyWith(gender: value as String?);
          break;
        case 'height':
        case 'weight':
          final number =
              double.tryParse((value as String).trim().replaceAll(',', '.'));
          if (number == null) {
            throw UserException('Введите число');
          }
          updatedUser = field == 'height'
              ? user.copyWith(height: number)
              : user.copyWith(weight: number);
          break;
      }

      await updateUserProfileUseCase(updatedUser: updatedUser);
      ref.invalidate(currentUserProvider);

      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Профиль обновлен'),
            backgroundColor: context.themeColors.successColor,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is UserException
                ? e.message
                : 'Ошибка при обновлении профиля'),
            backgroundColor: context.themeColors.errorColor,
          ),
        );
      }
    }
  }

  Widget _buildCreateUserScreen(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.paddingXLarge),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.padding20),
              decoration: BoxDecoration(
                color: context.themeColors.accentColor
                    .withValues(alpha: AppConstants.opacitySmall),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add_circle,
                size: AppConstants.iconSizeXXXLarge,
                color: context.themeColors.accentColor,
              ),
            ),
            const SizedBox(height: AppConstants.paddingXLarge),
            Text(
              'Создание профиля',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: AppConstants.paddingSmall),
            Text(
              'Заполните информацию для создания профиля',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.themeColors.tertiaryTextColor,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingXXLarge),
            ElevatedButton.icon(
              onPressed: () => _showCreateProfileDialog(context, ref),
              icon: const Icon(Icons.person_add),
              label: const Text('Создать профиль'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingXXLarge,
                  vertical: AppConstants.paddingLarge,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateProfileDialog(BuildContext context, WidgetRef ref) {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Создать профиль'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Имя').withFieldBorder(
            OutlineInputBorder(
              borderSide: BorderSide(color: context.themeColors.borderColor),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Отмена'),
          ),
          ElevatedButton(
            onPressed: () => _createUserProfile(
              context,
              ref,
              nameController.text,
            ),
            child: const Text('Создать'),
          ),
        ],
      ),
    );
  }

  Future<void> _createUserProfile(
    BuildContext context,
    WidgetRef ref,
    String name,
  ) async {
    if (name.isEmpty) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Введите имя'),
            backgroundColor: context.themeColors.errorColor,
          ),
        );
      }
      return;
    }

    try {
      final createUserProfileUseCase =
          ref.read(createUserProfileUseCaseProvider);
      await createUserProfileUseCase(name: name);

      if (mounted && context.mounted) {
        Navigator.pop(context);
        ref.invalidate(currentUserProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Профиль создан успешно'),
            backgroundColor: context.themeColors.successColor,
          ),
        );
      }
    } catch (e) {
      if (mounted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: context.themeColors.errorColor,
          ),
        );
      }
    }
  }

  Widget _buildProfileHeader(BuildContext context, UserEntity user) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppConstants.paddingXXLarge,
        horizontal: AppConstants.paddingLarge,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            context.themeColors.accentColor
                .withValues(alpha: AppConstants.opacityLight),
            context.themeColors.accentColor
                .withValues(alpha: AppConstants.opacityXSmall),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.paddingXLarge),
            decoration: BoxDecoration(
              color: context.themeColors.accentColor
                  .withValues(alpha: AppConstants.opacityMedium),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.person,
              size: AppConstants.iconSizeXLarge,
              color: context.themeColors.accentColor,
            ),
          ),
          const SizedBox(height: AppConstants.paddingXLarge),
          Text(
            user.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}

class _ThemeToggleButton extends ConsumerWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: dark ? 'Включить светлую тему' : 'Включить тёмную тему',
      icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
      color: context.themeColors.accentColor,
      onPressed: () async {
        try {
          await ref.read(themeModeProvider.notifier).toggle();
        } catch (_) {
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content:
                    Text('Не удалось сохранить тему для следующего запуска')),
          );
        }
      },
    );
  }
}

class _ProfileField extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Function(String)? onEdit;
  final TextInputType keyboardType;
  final bool isDate;
  final bool isDropdown;
  final bool isReadOnly;

  const _ProfileField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onEdit,
    this.keyboardType = TextInputType.text,
    this.isDate = false,
    this.isDropdown = false,
    this.isReadOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppConstants.paddingMedium),
      child: Container(
        decoration: BoxDecoration(
          color: colors.contrastBackgroundColor,
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          border: Border.all(color: colors.contrastBorderColor),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isReadOnly || onEdit == null
                ? null
                : () => _showEditDialog(context),
            borderRadius:
                BorderRadius.circular(AppConstants.borderRadiusMedium),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingSmall),
                    decoration: BoxDecoration(
                      color: context.themeColors.accentColor
                          .withValues(alpha: AppConstants.opacitySmall),
                      borderRadius:
                          BorderRadius.circular(AppConstants.borderRadiusSmall),
                    ),
                    child: Icon(
                      icon,
                      color: context.themeColors.accentColor,
                      size: AppConstants.iconSize20,
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingLarge),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context)
                              .textTheme
                              .labelSmall
                              ?.copyWith(
                                color: context.themeColors.tertiaryTextColor,
                              ),
                        ),
                        const SizedBox(height: AppConstants.padding6),
                        Text(
                          value,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: AppConstants.fontWeightMedium,
                                  ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (!isReadOnly)
                    Icon(
                      Icons.edit,
                      color: context.themeColors.accentColor
                          .withValues(alpha: AppConstants.opacityDisabled),
                      size: AppConstants.iconSize20,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditDialog(BuildContext context) {
    if (isDate) {
      onEdit?.call('');
      return;
    }

    if (isDropdown) {
      onEdit?.call('');
      return;
    }

    final initialValue = value == 'Не указан' ? '' : value;
    final controller = TextEditingController(text: initialValue);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(AppConstants.borderRadiusLarge)),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.paddingXLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Редактировать $label',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: AppConstants.fontWeightSemiBold,
                    ),
              ),
              const SizedBox(height: AppConstants.paddingXLarge),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                decoration: InputDecoration(
                  hintText: value == 'Не указан' ? 'Не указан' : label,
                  contentPadding:
                      const EdgeInsets.all(AppConstants.paddingMedium),
                ).withFieldBorder(
                  OutlineInputBorder(
                    borderRadius:
                        BorderRadius.circular(AppConstants.borderRadiusSmall),
                    borderSide:
                        BorderSide(color: context.themeColors.borderColor),
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.paddingXLarge),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppConstants.paddingMedium),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                              AppConstants.borderRadiusSmall),
                        ),
                      ),
                      child: const Text('Отмена'),
                    ),
                  ),
                  const SizedBox(width: AppConstants.paddingMedium),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        onEdit?.call(controller.text);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                            vertical: AppConstants.paddingMedium),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: Text(
                        'Сохранить',
                        style:
                            TextStyle(color: context.themeColors.onAccentColor),
                      ),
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
}

class _GenderDialog extends StatelessWidget {
  final String? currentValue;

  const _GenderDialog({required this.currentValue});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Выберите пол',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 24),
            _genderOption(context, 'М', 'Мужской'),
            const SizedBox(height: 12),
            _genderOption(context, 'Ж', 'Женский'),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 12),
                minimumSize: const Size(double.infinity, 0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Отмена'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _genderOption(BuildContext context, String code, String label) {
    final colors = context.themeColors;

    return InkWell(
      onTap: () => Navigator.pop(context, code),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: currentValue == code
              ? context.themeColors.accentColor.withValues(alpha: 0.1)
              : colors.contrastBackgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: currentValue == code
                ? context.themeColors.accentColor
                : colors.contrastBorderColor,
          ),
        ),
        child: Row(
          children: [
            Icon(
              currentValue == code
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
              color: currentValue == code
                  ? context.themeColors.accentColor
                  : context.themeColors.tertiaryTextColor,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
