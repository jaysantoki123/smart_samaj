import 'package:flutter/material.dart';
import '../../utils/calendar_helper.dart';
import '../../core/theme/app_theme.dart';

class MonthSelector extends StatelessWidget {
  final int year;
  final int month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const MonthSelector({
    super.key,
    required this.year,
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // ── Previous Month Button ──────────
          _buildArrowButton(
            icon: Icons.chevron_left_rounded,
            onTap: onPrevious,
          ),

          // ── Month & Year Display ───────────
          GestureDetector(
            onTap: () {
              // Could open month picker later
            },
            child: Column(
              children: [
                Text(
                  CalendarHelper.getMonthName(month),
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '$year',
                  style: AppTextStyles.secondaryText,
                ),
              ],
            ),
          ),

          // ── Next Month Button ──────────────
          _buildArrowButton(
            icon: Icons.chevron_right_rounded,
            onTap: onNext,
          ),
        ],
      ),
    );
  }

  Widget _buildArrowButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: AppSize.minTouchTarget,
        height: AppSize.minTouchTarget,
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          border: Border.all(
            color: AppColors.primaryLight.withOpacity(0.5),
          ),
        ),
        child: Icon(
          icon,
          color: AppColors.primary,
          size: 28,
        ),
      ),
    );
  }
}