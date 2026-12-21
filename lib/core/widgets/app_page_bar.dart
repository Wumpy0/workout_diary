import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import '../theme/app_colors.dart';

class AppPageBar extends StatelessWidget implements PreferredSizeWidget {
  const AppPageBar(
      {super.key,
      required this.title,
      this.action,
      this.subtitle,
      this.trailing,
      this.showBackButton = true})
      : assert(action == null || trailing == null);

  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool showBackButton;
  final ({IconData icon, String tooltip, VoidCallback onPressed})? action;

  @override
  Size get preferredSize => const Size.fromHeight(84);

  @override
  Widget build(BuildContext context) {
    final colors = context.themeColors;
    final style = IconButton.styleFrom(
      fixedSize: const Size.square(48),
      iconSize: 21,
      backgroundColor: colors.surfaceColor,
      shape: CircleBorder(side: BorderSide(color: colors.contrastBorderColor)),
    );
    final heading = Text(title,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
            color: colors.textPrimaryColor,
            fontSize:
                (MediaQuery.sizeOf(context).width * .052).clamp(18.0, 22.0),
            height: 1.2,
            fontWeight: AppConstants.fontWeightSemiBold));
    return AppBar(
      toolbarHeight: preferredSize.height,
      backgroundColor: colors.backgroundColor,
      elevation: AppConstants.elevationNone,
      scrolledUnderElevation: 0,
      centerTitle: false,
      automaticallyImplyLeading: false,
      leadingWidth: 72,
      titleSpacing: showBackButton
          ? AppConstants.paddingMedium
          : AppConstants.paddingXLarge,
      leading: showBackButton
          ? Padding(
              padding: const EdgeInsets.only(left: AppConstants.paddingXLarge),
              child: Center(
                  child:
                      BackButton(color: colors.textPrimaryColor, style: style)),
            )
          : null,
      title: subtitle == null
          ? heading
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  heading,
                  Text(subtitle!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: AppConstants.fontSizeMedium,
                          color: colors.textSecondaryColor,
                          fontWeight: AppConstants.fontWeightNormal)),
                ]),
      actions: [
        if (trailing case final widget?)
          Padding(
              padding: const EdgeInsets.only(right: AppConstants.paddingXLarge),
              child: widget),
        if (action case final button?)
          Padding(
              padding: const EdgeInsets.only(right: AppConstants.paddingXLarge),
              child: IconButton(
                  tooltip: button.tooltip,
                  style: style,
                  onPressed: button.onPressed,
                  icon: Icon(button.icon, color: colors.accentColor))),
      ],
    );
  }
}
