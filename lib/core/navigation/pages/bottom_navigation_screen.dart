import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../features/home/presentation/pages/home_screen.dart';
import '../../../features/profile/presentation/pages/profile_screen.dart';
import '../../../features/workout/presentation/pages/add_workout_screen.dart';

class BottomNavigationScreen extends ConsumerStatefulWidget {
  final int initialIndex;

  const BottomNavigationScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  ConsumerState<BottomNavigationScreen> createState() =>
      _BottomNavigationScreenState();
}

class _BottomNavigationScreenState
    extends ConsumerState<BottomNavigationScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final surface = dark ? const Color(0xff050505) : theme.scaffoldBackgroundColor;
    final active = dark ? const Color(0xffe2c9fb) : theme.colorScheme.primary;
    const tabs = [
      (asset: 'home', label: 'Главная', width: 23.0),
      (asset: 'workout', label: 'Тренировки', width: 28.0),
      (asset: 'profile', label: 'Профиль', width: 23.0),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: const [HomeScreen(), AddWorkoutScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [theme.scaffoldBackgroundColor, surface],
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: active,
          unselectedItemColor: dark ? const Color(0xff9f9da8) : theme.colorScheme.onSurfaceVariant,
          type: BottomNavigationBarType.fixed,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          items: tabs.map((tab) {
            final icon = Builder(builder: (context) {
              return SvgPicture.asset(
                'assets/icons/navigation/${tab.asset}.svg',
                width: tab.width,
                height: 23,
                excludeFromSemantics: true,
                colorFilter: ColorFilter.mode(
                  IconTheme.of(context).color!,
                  BlendMode.srcIn,
                ),
              );
            });
            return BottomNavigationBarItem(
              label: tab.label,
              icon: icon,
              activeIcon: Container(
                width: 44,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    colors: [active.withAlpha(72), active.withAlpha(0)],
                  ),
                ),
                child: icon,
              ),
            );
          }).toList(),
          onTap: (index) => setState(() => _selectedIndex = index),
        ),
      ),
    );
  }
}
