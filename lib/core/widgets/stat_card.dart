import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    this.delta,
    this.deltaUp = true,
  });

  final String label;
  final String value;
  final String icon;
  final String? delta;
  final bool deltaUp;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.surfaceBorder, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 8),
          Text(label.toUpperCase(), style: AppTextStyles.statLabel),
          const SizedBox(height: 4),
          Text(value, style: AppTextStyles.statNumber),
          if (delta != null) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                Icon(
                  deltaUp ? Icons.arrow_upward : Icons.arrow_downward,
                  size: 12,
                  color: deltaUp ? AppColors.success : AppColors.danger,
                ),
                const SizedBox(width: 3),
                Text(delta!, style: AppTextStyles.statDelta.copyWith(
                  color: deltaUp ? AppColors.success : AppColors.danger,
                )),
              ],
            ),
          ],
        ],
      ),
    );
  }
}