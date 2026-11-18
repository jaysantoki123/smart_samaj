import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import 'booking_status_chip.dart';



class BookingCard extends StatelessWidget {
  final UserBooking booking;
  final VoidCallback onTap;

  const BookingCard({
    super.key,
    required this.booking,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppRadius.cardBR,
          border: Border.all(
            color: booking.statusColor.withOpacity(0.2),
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
            // ── Main Content ─────────────────
            Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Date box
                  _buildDateBox(),

                  const SizedBox(width: AppSpacing.lg),

                  // Booking info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Event type + Status
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                booking.eventType,
                                style: AppTextStyles.cardTitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            BookingStatusChip(booking: booking),
                          ],
                        ),

                        const SizedBox(height: AppSpacing.xs),

                        // Payment Status Chip
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: booking.paymentStatusColor.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            booking.paymentStatusLabel,
                            style: AppTextStyles.caption.copyWith(
                              color: booking.paymentStatusColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                            ),
                          ),
                        ),

                        const SizedBox(height: AppSpacing.sm),

                        // Time slot
                        _buildInfoRow(
                          icon: Icons.access_time_rounded,
                          text: booking.timeSlot,
                        ),

                        const SizedBox(height: AppSpacing.xs),

                        // Guest count
                        _buildInfoRow(
                          icon: Icons.people_outline_rounded,
                          text:
                              '${booking.guestCount} ${lang('persons')}',
                        ),

                        const SizedBox(height: AppSpacing.xs),

                        // Booking ID
                        _buildInfoRow(
                          icon: Icons.tag_rounded,
                          text: booking.displayBookingNumber,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ── Bottom Action Bar ────────────
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  /// Date box showing day and month
  Widget _buildDateBox() {
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: booking.statusColor.withOpacity(0.08),
        borderRadius: AppRadius.mediumBR,
        border: Border.all(
          color: booking.statusColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Text(
            '${booking.eventDate.day}',
            style: AppTextStyles.screenTitle.copyWith(
              color: booking.statusColor,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            _getShortMonth(booking.eventDate.month),
            style: AppTextStyles.caption.copyWith(
              color: booking.statusColor,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Info row with icon and text
  Widget _buildInfoRow({
    required IconData icon,
    required String text,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: AppColors.textSecondary,
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: AppTextStyles.secondaryText,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  /// Bottom action bar
  Widget _buildBottomBar() {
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Booked on date
          Text(
            '${lang('booked_on')}: ${booking.formattedBookedOn}',
            style: AppTextStyles.caption,
          ),

          // View details
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                lang('view_details'),
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: AppSpacing.xs),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 12,
                color: AppColors.primary,
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// Get short month name
  String _getShortMonth(int month) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return months[month - 1];
  }
}