import 'package:flutter/material.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  double weight = 82.5;
  double height = 178.0;

  double get bmi => height > 0 ? weight / ((height / 100) * (height / 100)) : 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            CircleAvatar(
              radius: 64,
              backgroundColor: Colors.grey[700],
              child: const Icon(Icons.person, size: 80, color: Colors.white70),
            ),
            const SizedBox(height: 40),
            _buildEditableField(
              title: 'Вес',
              value: '$weight кг',
              onTap: () => _editValue('Вес', weight, (v) => setState(() => weight = v)),
            ),
            const Divider(),
            _buildEditableField(
              title: 'Рост',
              value: '$height см',
              onTap: () => _editValue('Рост', height, (v) => setState(() => height = v)),
            ),
            const Divider(),
            ListTile(
              title: const Text('ИМТ', style: TextStyle(fontSize: 18)),
              trailing: Text(
                bmi.toStringAsFixed(1),
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _getBmiColor(bmi),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditableField({
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      title: Text(title, style: const TextStyle(fontSize: 18)),
      trailing: Text(value, style: const TextStyle(fontSize: 20)),
      onTap: onTap,
    );
  }

  void _editValue(String title, double current, Function(double) onSave) {
    final controller = TextEditingController(text: current.toString());
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Изменить $title'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(hintText: 'Введите значение'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
          TextButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0) {
                onSave(value);
              }
              Navigator.pop(context);
            },
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }

  Color _getBmiColor(double bmi) {
    if (bmi < 18.5) return Colors.blue;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.orange;
    return Colors.red;
  }
}