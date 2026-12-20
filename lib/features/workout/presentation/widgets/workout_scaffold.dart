import 'package:flutter/material.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/app_page_bar.dart';

class WorkoutScaffold extends StatelessWidget {
  const WorkoutScaffold({
    super.key,
    required this.appBar,
    required this.body,
    required this.buttonIcon,
    required this.buttonTooltip,
    required this.onPressed,
  });

  final AppPageBar appBar;
  final Widget body;
  final IconData buttonIcon;
  final String buttonTooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: appBar,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.paddingXLarge),
              child: body,
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: IconButton(
        tooltip: buttonTooltip,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          fixedSize: const Size.square(49),
          foregroundColor: colors.textPrimaryColor,
          backgroundColor: colors.surfaceColor,
          shape:
              CircleBorder(side: BorderSide(color: colors.contrastBorderColor)),
        ),
        icon: Icon(buttonIcon),
      ),
    );
  }
}
