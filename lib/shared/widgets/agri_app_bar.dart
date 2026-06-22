import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class AgriAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final String? subtitle;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final Color? backgroundColor;

  const AgriAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.actions,
    this.bottom,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: backgroundColor ?? AppColors.kSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      title: subtitle != null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: AppColors.kTextSecondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  subtitle!,
                  style: AppTextStyles.h3.copyWith(
                    color: AppColors.kTextPrimary,
                    height: 1.1,
                  ),
                ),
              ],
            )
          : Text(
              title,
              style: AppTextStyles.h3.copyWith(color: AppColors.kTextPrimary),
            ),
      actions: actions ??
          [
            IconButton(
              icon: const Icon(Icons.notifications_none_outlined),
              color: AppColors.kTextPrimary,
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('No new notifications')),
                );
              },
            ),
            const Padding(
              padding: EdgeInsets.only(right: 16.0, left: 8),
              child: CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.kGreenLight,
                child: Icon(
                  Icons.person_outline,
                  size: 18,
                  color: AppColors.kGreen,
                ),
              ),
            ),
          ],
      bottom: bottom,
    );
  }

  @override
  Size get preferredSize => Size.fromHeight(
        56.0 + (bottom?.preferredSize.height ?? 0.0),
      );
}
