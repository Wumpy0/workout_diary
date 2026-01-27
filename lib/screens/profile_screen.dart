import 'package:flutter/material.dart';
import 'package:drift/drift.dart' hide Column;
import '../database/app_database.dart';
import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class ProfileScreen extends StatefulWidget {
  final AppDatabase database;
  final int userId;

  const ProfileScreen({
    super.key,
    required this.database,
    required this.userId,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late UserData? _user;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    try {
      final user = await widget.database.getUserById(widget.userId);
      setState(() {
        _user = user;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateUserField(String field, dynamic value) async {
    if (_user == null) return;

    try {
      UserData updatedUser = _user!;

      switch (field) {
        case 'name':
          updatedUser = _user!.copyWith(name: value as String);
          break;
        case 'email':
          updatedUser = _user!.copyWith(email: value as String);
          break;
        case 'birthDate':
          updatedUser = _user!.copyWith(birthDate: Value(value as DateTime?));
          break;
        case 'gender':
          updatedUser = _user!.copyWith(gender: Value(value as String?));
          break;
        case 'height':
          updatedUser = _user!.copyWith(height: Value(value as double?));
          break;
      }

      await widget.database.updateUser(updatedUser);
      setState(() => _user = updatedUser);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Профиль обновлен'),
            backgroundColor: AppColors.successGreen,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Ошибка при обновлении профиля'),
          backgroundColor: AppColors.dangerRed,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_user == null) {
      return Scaffold(
        body: _buildCreateUserScreen(),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              // Header with avatar
              _buildProfileHeader(),
              // Profile fields
              Padding(
                padding: const EdgeInsets.all(AppConstants.paddingLarge),
                child: Column(
                  children: [
                  _ProfileField(
                    label: 'Имя',
                    value: _user!.name,
                    icon: Icons.person,
                    onEdit: (newValue) => _updateUserField('name', newValue),
                  ),
                  _ProfileField(
                    label: 'Email',
                    value: _user!.email,
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    onEdit: (newValue) => _updateUserField('email', newValue),
                  ),
                  _ProfileField(
                    label: 'Дата рождения',
                    value: _user!.birthDate != null
                        ? _formatDate(_user!.birthDate!)
                        : 'Не указана',
                    icon: Icons.calendar_today,
                    onEdit: (newValue) async {
                      final date = await showDatePicker(
                        context: context,
                        initialDate: _user!.birthDate ?? DateTime.now(),
                        firstDate: DateTime(1950),
                        lastDate: DateTime.now(),
                      );
                      if (date != null) {
                        _updateUserField('birthDate', date);
                      }
                    },
                    isDate: true,
                  ),
                  _ProfileField(
                    label: 'Пол',
                    value: _user!.gender ?? 'Не указан',
                    icon: Icons.wc,
                    onEdit: (newValue) async {
                      final selected = await showDialog<String>(
                        context: context,
                        builder: (context) => _GenderDialog(
                          currentValue: _user!.gender,
                        ),
                      );
                      if (selected != null) {
                        _updateUserField('gender', selected);
                      }
                    },
                    isDropdown: true,
                  ),
                  _ProfileField(
                    label: 'Рост (см)',
                    value: _user!.height != null
                        ? _user!.height!.toStringAsFixed(1)
                        : 'Не указан',
                    icon: Icons.height,
                    keyboardType: TextInputType.number,
                    onEdit: (newValue) => _updateUserField(
                      'height',
                      double.tryParse(newValue),
                    ),
                  ),
                  _ProfileField(
                    label: 'Дата создания профиля',
                    value: _formatDate(_user!.createdAt),
                    icon: Icons.info,
                    onEdit: null, // Read-only
                    isReadOnly: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildProfileHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppConstants.paddingXXLarge,
        horizontal: AppConstants.paddingLarge,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryIndigo.withOpacity(0.1),
            AppColors.primaryIndigo.withOpacity(0.05),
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
              color: AppColors.primaryIndigo.withOpacity(AppConstants.opacityMedium),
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
            _user!.name,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: AppConstants.paddingXSmall),
          Text(
            _user!.email,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: const Color(0xFF94A3B8),
                ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }

  Widget _buildCreateUserScreen() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 40),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.primaryIndigo.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.add_circle,
                size: 64,
                color: AppColors.primaryIndigo,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Создание профиля',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Заполните информацию для создания профиля',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF94A3B8),
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            _CreateUserForm(
              database: widget.database,
              userId: widget.userId,
              onUserCreated: _loadUser,
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

/// Profile field widget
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
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor =
        isDarkMode ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC);
    final borderColor =
        isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isReadOnly || onEdit == null
                ? null
                : () => _showEditDialog(context),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primaryIndigo.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      icon,
                      color: AppColors.primaryIndigo,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: const Color(0xFF94A3B8),
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          value,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (!isReadOnly)
                    Icon(
                      Icons.edit,
                      color: AppColors.primaryIndigo.withOpacity(0.6),
                      size: 20,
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

    final controller = TextEditingController(text: value);

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Редактировать $label',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: controller,
                keyboardType: keyboardType,
                decoration: InputDecoration(
                  hintText: label,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.all(12),
                ),
              ),
              const SizedBox(height: 24),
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
                      onPressed: () {
                        onEdit?.call(controller.text);
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryIndigo,
                        padding: const EdgeInsets.symmetric(vertical: 12),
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

/// Gender selection dialog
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
    return InkWell(
      onTap: () => Navigator.pop(context, code),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: currentValue == code
              ? AppColors.primaryIndigo.withOpacity(0.1)
              : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: currentValue == code
                ? AppColors.primaryIndigo
                : const Color(0xFFE2E8F0),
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
                  : const Color(0xFF94A3B8),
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

class _CreateUserForm extends StatefulWidget {
  final AppDatabase database;
  final int userId;
  final VoidCallback onUserCreated;

  const _CreateUserForm({
    required this.database,
    required this.userId,
    required this.onUserCreated,
  });

  @override
  State<_CreateUserForm> createState() => _CreateUserFormState();
}

class _CreateUserFormState extends State<_CreateUserForm> {
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _heightController;
  DateTime? _birthDate;
  String? _gender;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _emailController = TextEditingController();
    _heightController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _createUser() async {
    if (_nameController.text.isEmpty || _emailController.text.isEmpty) {
      _showError('Пожалуйста, заполните имя и email');
      return;
    }

    setState(() => _isLoading = true);

    try {
      await widget.database.createUser(
        name: _nameController.text,
        email: _emailController.text,
        birthDate: _birthDate,
        gender: _gender,
        height: _heightController.text.isNotEmpty
            ? double.tryParse(_heightController.text)
            : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Профиль создан!'),
            backgroundColor: AppColors.successGreen,
          ),
        );
        widget.onUserCreated();
      }
    } catch (e) {
      _showError('Ошибка при создании профиля: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.dangerRed,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final borderColor =
        isDarkMode ? const Color(0xFF334155) : const Color(0xFFE2E8F0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Имя
        Text('Имя *', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          decoration: InputDecoration(
            hintText: 'Ваше имя',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 16),

        // Email
        Text('Email *', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _emailController,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(
            hintText: 'your@email.com',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 16),

        // Дата рождения
        Text('Дата рождения', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: DateTime.now(),
              firstDate: DateTime(1950),
              lastDate: DateTime.now(),
            );
            if (date != null) {
              setState(() => _birthDate = date);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: borderColor),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _birthDate != null
                      ? '${_birthDate!.day}.${_birthDate!.month}.${_birthDate!.year}'
                      : 'Выберите дату',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const Icon(Icons.calendar_today, size: 20),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Пол
        Text('Пол', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _gender = 'М'),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _gender == 'М'
                        ? AppColors.primaryIndigo.withOpacity(0.1)
                        : Colors.transparent,
                    border: Border.all(
                      color: _gender == 'М'
                          ? AppColors.primaryIndigo
                          : borderColor,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _gender == 'М'
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: _gender == 'М'
                            ? AppColors.primaryIndigo
                            : const Color(0xFF94A3B8),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text('Мужской'),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => setState(() => _gender = 'Ж'),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _gender == 'Ж'
                        ? AppColors.primaryIndigo.withOpacity(0.1)
                        : Colors.transparent,
                    border: Border.all(
                      color: _gender == 'Ж'
                          ? AppColors.primaryIndigo
                          : borderColor,
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _gender == 'Ж'
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: _gender == 'Ж'
                            ? AppColors.primaryIndigo
                            : const Color(0xFF94A3B8),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text('Женский'),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Рост
        Text('Рост (см)', style: Theme.of(context).textTheme.labelMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _heightController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            hintText: '180',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: borderColor),
            ),
            contentPadding: const EdgeInsets.all(12),
          ),
        ),
        const SizedBox(height: 24),

        // Кнопка создания
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _createUser,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primaryIndigo,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: _isLoading
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(Colors.white),
                    ),
                  )
                : const Text(
                    'Создать профиль',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
          ),
        ),
      ],
    );
  }
}
