import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../widgets/bookings/booking_status_chip.dart';
import '../../models/booking_model.dart';

class AdminBookingCard extends StatelessWidget {
  final UserBooking booking;
  final VoidCallback onTap;
  final VoidCallback? onApprove;
  final VoidCallback? onReject;

  const AdminBookingCard({
    super.key,
    required this.booking,
    required this.onTap,
    this.onApprove,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    final isPending = booking.status == UserBookingStatus.pending;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.cardBR,
          border: Border.all(
            color: isPending
                ? AppColors.pending.withOpacity(0.3)
                : AppColors.border,
            width: isPending ? 1.5 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          children: [
            // ── Pending badge ────────────────
            if (isPending)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.xs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.pending.withOpacity(0.1),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(AppRadius.card),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.priority_high_rounded,
                      size: 16,
                      color: AppColors.pending,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Text(
                      lang('action_required'),
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.pending,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),

            // ── Main content ─────────────────
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: Event type + Status
                  Row(
                    children: [
                      // Date box
                      Container(
                        width: 52,
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color:
                              booking.statusColor.withOpacity(0.08),
                          borderRadius: AppRadius.smallBR,
                          border: Border.all(
                            color: booking.statusColor
                                .withOpacity(0.2),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${booking.eventDate.day}',
                              style:
                                  AppTextStyles.sectionTitle.copyWith(
                                color: booking.statusColor,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              _shortMonth(booking.eventDate.month),
                              style: AppTextStyles.caption.copyWith(
                                color: booking.statusColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(width: AppSpacing.md),

                      // Event info
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    booking.eventType,
                                    style: AppTextStyles.cardTitle,
                                  ),
                                ),
                                BookingStatusChip(booking: booking),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            // Applicant
                            Row(
                              children: [
                                const Icon(
                                  Icons.person_outline_rounded,
                                  size: 15,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  booking.userName,
                                  style: AppTextStyles.secondaryText,
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            // Time + Guests
                            Row(
                              children: [
                                const Icon(
                                  Icons.access_time_rounded,
                                  size: 15,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  booking.timeSlot,
                                  style: AppTextStyles.caption,
                                ),
                                const SizedBox(width: AppSpacing.lg),
                                const Icon(
                                  Icons.people_outline_rounded,
                                  size: 15,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: AppSpacing.xs),
                                Text(
                                  '${booking.guestCount}',
                                  style: AppTextStyles.caption,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Quick action buttons (for pending) ─
            if (isPending && onApprove != null && onReject != null)
              _buildQuickActions(),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.lg,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.surface.withOpacity(0.5),
        borderRadius: const BorderRadius.vertical(
          bottom: Radius.circular(AppRadius.card),
        ),
      ),
      child: Row(
        children: [
          // Reject button
          Expanded(
            child: SizedBox(
              height: 42,
              child: OutlinedButton.icon(
                onPressed: onReject,
                icon: const Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
                label: Text(
                  lang('reject'),
                  style: AppTextStyles.secondaryText.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.error),
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.smallBR,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(width: AppSpacing.md),

          // Approve button
          Expanded(
            child: SizedBox(
              height: 42,
              child: ElevatedButton.icon(
                onPressed: onApprove,
                icon: const Icon(
                  Icons.check_rounded,
                  size: 18,
                ),
                label: Text(
                  lang('approve'),
                  style: AppTextStyles.secondaryText.copyWith(
                    color: AppColors.textOnPrimary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  shape: RoundedRectangleBorder(
                    borderRadius: AppRadius.smallBR,
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _shortMonth(int month) {
    const m = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return m[month - 1];
  }
}