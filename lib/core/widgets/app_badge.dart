import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum BadgeVariant { green, red, orange, blue, gray }

class AppBadge extends StatelessWidget {
  const AppBadge({super.key, required this.label, this.variant = BadgeVariant.gray});

  final String label;
  final BadgeVariant variant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(color: _bg, borderRadius: BorderRadius.circular(999)),
      child: Text(label, style: AppTextStyles.badge.copyWith(color: _fg)),
    );
  }

  Color get _bg {
    switch (variant) {
      case BadgeVariant.green:  return AppColors.badgeGreenBg;
      case BadgeVariant.red:    return AppColors.badgeRedBg;
      case BadgeVariant.orange: return AppColors.badgeOrangeBg;
      case BadgeVariant.blue:   return AppColors.badgeBlueBg;
      case BadgeVariant.gray:   return AppColors.badgeGrayBg;
    }
  }

  Color get _fg {
    switch (variant) {
      case BadgeVariant.green:  return AppColors.badgeGreenFg;
      case BadgeVariant.red:    return AppColors.badgeRedFg;
      case BadgeVariant.orange: return AppColors.badgeOrangeFg;
      case BadgeVariant.blue:   return AppColors.badgeBlueFg;
      case BadgeVariant.gray:   return AppColors.badgeGrayFg;
    }
  }

  static BadgeVariant fromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'active':   return BadgeVariant.green;
      case 'inactive': return BadgeVariant.red;
      case 'pending':  return BadgeVariant.orange;
      case 'verified': return BadgeVariant.blue;
      default:         return BadgeVariant.gray;
    }
  }
}