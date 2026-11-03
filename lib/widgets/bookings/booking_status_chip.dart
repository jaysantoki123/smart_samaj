import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/booking_model.dart';

class BookingStatusChip extends StatelessWidget {
  final UserBooking booking;

  const BookingStatusChip({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.xs + 2,
      ),
      decoration: BoxDecoration(
        color: booking.statusColor.withOpacity(0.1),
        borderRadius: AppRadius.smallBR,
        border: Border.all(
          color: booking.statusColor.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            booking.statusIcon,
            size: 14,
            color: booking.statusColor,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            booking.statusLabel,
            style: AppTextStyles.caption.copyWith(
              color: booking.statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}