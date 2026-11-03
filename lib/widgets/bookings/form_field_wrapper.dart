import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class FormFieldWrapper extends StatelessWidget {
  final String label;
  final IconData icon;
  final Widget child;
  final bool isRequired;
  final String? helperText;

  const FormFieldWrapper({
    super.key,
    required this.label,
    required this.icon,
    required this.child,
    this.isRequired = true,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Label Row ────────────────────────
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              label,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            if (isRequired) ...[
              const SizedBox(width: AppSpacing.xs),
              Text(
                '*',
                style: AppTextStyles.body.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),

        const SizedBox(height: AppSpacing.sm),

        // ── Field ────────────────────────────
        child,

        // ── Helper Text ──────────────────────
        if (helperText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: Text(
              helperText!,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ],
    );
  }
}