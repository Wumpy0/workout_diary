import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/providers/profile_domain_providers.dart';
import '../providers/profile_presentation_providers.dart';
import '../../../settings/presentation/pages/settings_screen.dart';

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
            child: Stack(
              children: [
                SingleChildScrollView(
                  child: user == null
                      ? _buildCreateUserScreen(context, ref)
                      : Column(
                          children: [
                            _buildProfileHeader(context, user),
                      Padding(
                        padding: const EdgeInsets.all(AppConstants.paddingLarge),
                        child: Column(
                          children: [
                            _ProfileField(
                          label: 'Имя',
                          value: user.name,
                          icon: Icons.person,
                          onEdit: (newValue) =>
                              _updateUserField(context, ref, 'name', newValue, user),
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
                              initialDate: user.birthDate ?? DateTime.now(),
                              firstDate: DateTime(1950),
                              lastDate: DateTime.now(),
                            );
                            if (date != null) {
                              _updateUserField(context, ref, 'birthDate', date, user);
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
                            if (selected != null) {
                              _updateUserField(context, ref, 'gender', selected, user);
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
                          keyboardType: TextInputType.number,
                          onEdit: (newValue) => _updateUserField(
                            context,
                            ref,
                            'height',
                            double.tryParse(newValue),
                            user,
                          ),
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
                ),
                // ⚙️ Settings button in top-right corner
                Positioned(
                  top: AppConstants.paddingLarge,
                  right: AppConstants.paddingLarge,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryIndigo.withOpacity(AppConstants.opacitySmall),
                          blurRadius: AppConstants.shadowBlurRadius,
                          offset: AppConstants.shadowOffset,
                        ),
                      ],
                    ),
                    child: IconButton(
                      icon: const Icon(
                        Icons.settings_outlined,
                        color: Colors.white,
                      ),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => const Dialog(
                            insetPadding: EdgeInsets.all(0),
                            shape: RoundedRectangleBorder(),
                            child: SettingsScreen(),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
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
      
      final updateUserProfileUseCase = ref.read(updateUserProfileUseCaseProvider);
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
          updatedUser = user.copyWith(height: value as double?);
          break;
      }

      await updateUserProfileUseCase(updatedUser: updatedUser);
      ref.invalidate(currentUserProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Профиль обновлен'),
            backgroundColor: AppColors.successGreen,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ошибка при обновлении профиля'),
            backgroundColor: AppColors.dangerRed,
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
                color: AppColors.primaryIndigo.withOpacity(AppConstants.opacitySmall),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_circle,
                size: AppConstants.iconSizeXXXLarge,
                color: AppColors.primaryIndigo,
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
                    color: AppColors.tertiaryText,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppConstants.paddingXXLarge),
            ElevatedButton.icon(
              onPressed: () => _showCreateProfileDialog(context, ref),
              icon: const Icon(Icons.person_add),
              label: const Text('Создать профиль'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryIndigo,
                foregroundColor: Colors.white,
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
          decoration: const InputDecoration(
            labelText: 'Имя',
            border: OutlineInputBorder(),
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Введите имя'),
            backgroundColor: AppColors.dangerRed,
          ),
        );
      }
      return;
    }

    try {
      final createUserProfileUseCase = ref.read(createUserProfileUseCaseProvider);
      await createUserProfileUseCase(name: name);

      if (mounted) {
        Navigator.pop(context);
        ref.invalidate(currentUserProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Профиль создан успешно'),
            backgroundColor: AppColors.successGreen,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка: $e'),
            backgroundColor: AppColors.dangerRed,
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
            AppColors.primaryIndigo.withOpacity(AppConstants.opacityLight),
            AppColors.primaryIndigo.withOpacity(AppConstants.opacityXSmall),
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
              color: AppColors.primaryIndigo
                  .withOpacity(AppConstants.opacityMedium),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person,
              size: AppConstants.iconSizeXLarge,
              color: AppColors.primaryIndigo,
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
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.paddingLarge),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppConstants.paddingSmall),
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo.withOpacity(AppConstants.opacitySmall),
                      borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.primaryIndigo,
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
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppColors.tertiaryText,
                              ),
                        ),
                        const SizedBox(height: AppConstants.padding6),
                        Text(
                          value,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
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
                      color: AppColors.primaryIndigo.withOpacity(AppConstants.opacityDisabled),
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

    // Для поля роста - если значение "Не указан", то пустое начальное значение
    final initialValue = value == 'Не указан' ? '' : value;
    final controller = TextEditingController(text: initialValue);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge)),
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusSmall),
                  ),
                  contentPadding: const EdgeInsets.all(AppConstants.paddingMedium),
                ),
              ),
              const SizedBox(height: AppConstants.paddingXLarge),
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
                      onPressed: () {
                        onEdit?.call(controller.text);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryIndigo,
                        padding: const EdgeInsets.symmetric(vertical: AppConstants.paddingMedium),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Сохранить',
                        style: TextStyle(color: Colors.white),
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
              ? AppColors.primaryIndigo.withOpacity(0.1)
              : colors.contrastBackgroundColor,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: currentValue == code
                ? AppColors.primaryIndigo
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
                  ? AppColors.primaryIndigo
                  : AppColors.tertiaryText,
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
