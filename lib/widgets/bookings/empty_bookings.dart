import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';

class EmptyBookings extends StatelessWidget {
  final String message;
  final VoidCallback? onCreateBooking;

  const EmptyBookings({
    super.key,
    required this.message,
    this.onCreateBooking,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Icon
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.border,
                ),
              ),
              child: const Icon(
                Icons.menu_book_rounded,
                size: 48,
                color: AppColors.primaryLight,
              ),
            ),

            const SizedBox(height: AppSpacing.xl),

            // Message
            Text(
              message,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),

            // Create booking button
            if (onCreateBooking != null) ...[
              const SizedBox(height: AppSpacing.xl),
              SizedBox(
                height: AppSize.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: onCreateBooking,
                  icon: const Icon(
                    Icons.add_rounded,
                    size: 22,
                  ),
                  label: Text(
                    lang('start_booking'),
                    style: AppTextStyles.buttonText,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}