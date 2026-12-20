import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/constants/app_constants.dart';
import '../../../../../core/theme/app_colors.dart';

class WorkoutStreakBadge extends StatelessWidget {
  final int weeks;
  const WorkoutStreakBadge({super.key, required this.weeks});

  String get _label {
    if (weeks == 0) return 'Нет активной серии';
    final word = switch (weeks % 100) {
      >= 11 && <= 14 => 'недель',
      _ when weeks % 10 == 1 => 'неделя',
      _ when weeks % 10 >= 2 && weeks % 10 <= 4 => 'недели',
      _ => 'недель',
    };
    return '$weeks $word подряд';
  }

  @override
  Widget build(BuildContext context) {
    final (asset, ink) = switch (weeks) {
      >= 24 => ('24-ruby', AppColors.streakRubyInk),
      >= 12 => ('12-scarlet', AppColors.streakScarletInk),
      >= 8 => ('08-amber', AppColors.streakAmberInk),
      >= 4 => ('04-peach', AppColors.streakPeachInk),
      >= 2 => ('02-lilac', AppColors.streakLilacInk),
      _ => ('01-lavender', AppColors.streakLavenderInk),
    };
    return Tooltip(
        message: _label,
        child: ExcludeSemantics(
            child: Opacity(
          opacity: weeks == 0 ? AppConstants.opacityDisabled : 1,
          child: SizedBox(
              width: 46,
              height: 53,
              child: Stack(alignment: Alignment.center, children: [
                if (weeks > 0)
                  const DecoratedBox(
                      decoration:
                          BoxDecoration(shape: BoxShape.circle, boxShadow: [
                        BoxShadow(color: AppColors.streakGlow, blurRadius: 12)
                      ]),
                      child: SizedBox.square(dimension: 27)),
                SvgPicture.asset('assets/streak-flames/$asset.svg',
                    width: 46, height: 53),
                Positioned(
                    top: 26,
                    width: 23,
                    height: 19,
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('$weeks',
                            style: TextStyle(
                                height: 1,
                                color: ink,
                                fontSize: AppConstants.fontSizeBase,
                                fontWeight: FontWeight.w800)))),
              ])),
        )));
  }
}
