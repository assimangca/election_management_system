import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

enum AppButtonVariant { orange, navy, ghost, ghostNavy }

class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.orange,
    this.fullWidth = false,
    this.icon,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool fullWidth;
  final Widget? icon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    Widget child = isLoading
        ? SizedBox(
            width: 16, height: 16,
            child: CircularProgressIndicator(strokeWidth: 2, color: _fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                IconTheme(data: IconThemeData(color: _fg, size: 16), child: icon!),
                const SizedBox(width: 6),
              ],
              Text(label, style: AppTextStyles.jakarta(fontSize: 13, fontWeight: FontWeight.w700, color: _fg)),
            ],
          );

    if (fullWidth) child = Center(child: child);

    return SizedBox(
      width: fullWidth ? double.infinity : null,
      child: Material(
        color: _bg,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: isLoading ? null : onPressed,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: _border != null ? Border.all(color: _border!, width: 1) : null,
            ),
            child: child,
          ),
        ),
      ),
    );
  }

  Color get _bg {
    switch (variant) {
      case AppButtonVariant.orange:    return AppColors.orange;
      case AppButtonVariant.navy:      return AppColors.navy;
      case AppButtonVariant.ghost:     return AppColors.white10;
      case AppButtonVariant.ghostNavy: return AppColors.bgLight;
    }
  }

  Color get _fg {
    switch (variant) {
      case AppButtonVariant.orange:
      case AppButtonVariant.navy:
      case AppButtonVariant.ghost:     return Colors.white;
      case AppButtonVariant.ghostNavy: return AppColors.navy;
    }
  }

  Color? get _border {
    switch (variant) {
      case AppButtonVariant.ghost:     return AppColors.white30;
      case AppButtonVariant.ghostNavy: return AppColors.surfaceBorder;
      default:                         return null;
    }
  }
}