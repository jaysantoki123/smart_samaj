import 'package:flutter/material.dart';


import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../utils/calendar_helper.dart';

class DateDetailSheet extends StatelessWidget {
  final DateTime date;
  final DateBookingInfo? bookingInfo;
  final VoidCallback onBookTap;

  const DateDetailSheet({
    super.key,
    required this.date,
    required this.bookingInfo,
    required this.onBookTap,
  });

  

  @override
  Widget build(BuildContext context) {
    final status = bookingInfo?.status ?? BookingStatus.available;
    final isAvailable = status == BookingStatus.available;
    final isToday = CalendarHelper.isToday(date);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Handle bar ─────────────────────
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: AppSpacing.xl),

          // ── Date Header ────────────────────
          _buildDateHeader(isToday),

          const SizedBox(height: AppSpacing.lg),

          // ── Status Card ────────────────────
          _buildStatusCard(status),

          // ── Booking Details (if booked) ────
          if (!isAvailable && bookingInfo != null) ...[
            const SizedBox(height: AppSpacing.lg),
            _buildBookingDetails(),
          ],

          const SizedBox(height: AppSpacing.xl),

          // ── Action Button ──────────────────
          _buildActionButton(isAvailable, status),

          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildDateHeader(bool isToday) {
    final dayNum = date.day.toString().padLeft(2, '0');
    final monthName = CalendarHelper.getMonthName(date.month);

    return Row(
      children: [
        // Big date number
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: AppRadius.mediumBR,
            border: Border.all(
              color: AppColors.primaryLight,
            ),
          ),
          child: Center(
            child: Text(
              dayNum,
              style: AppTextStyles.screenTitle.copyWith(
                color: AppColors.primary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),

        const SizedBox(width: AppSpacing.lg),

        // Month, year & today badge
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$monthName ${date.year}',
                style: AppTextStyles.sectionTitle,
              ),
              if (isToday) ...[
                const SizedBox(height: AppSpacing.xs),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: AppRadius.smallBR,
                  ),
                  child: Text(
                    lang('today'),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textOnPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatusCard(BookingStatus status) {
    Color color;
    String label;
    IconData icon;

    switch (status) {
      case BookingStatus.available:
        color = AppColors.available;
        label = lang('available');
        icon = Icons.event_available_rounded;
        break;
      case BookingStatus.booked:
        color = AppColors.booked;
        label = lang('booked');
        icon = Icons.event_busy_rounded;
        break;
      case BookingStatus.pending:
        color = AppColors.pending;
        label = lang('pending');
        icon = Icons.pending_actions_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: color.withOpacity(0.3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: AppRadius.smallBR,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang('status'),
                style: AppTextStyles.secondaryText,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                label,
                style: AppTextStyles.cardTitle.copyWith(
                  color: color,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingDetails() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBR,
      ),
      child: Column(
        children: [
          // Event type
          if (bookingInfo!.eventType != null)
            _detailRow(
              icon: Icons.celebration_rounded,
              label: lang('event'),
              value: bookingInfo!.eventType!,
            ),

          // Time slot
          if (bookingInfo!.timeSlot != null) ...[
            const SizedBox(height: AppSpacing.md),
            _detailRow(
              icon: Icons.access_time_rounded,
              label: lang('time_slot'),
              value: bookingInfo!.timeSlot!,
            ),
          ],

          // Booked by
          if (bookingInfo!.bookedBy != null) ...[
            const SizedBox(height: AppSpacing.md),
            _detailRow(
              icon: Icons.person_rounded,
              label: lang('booked_by'),
              value: bookingInfo!.bookedBy!,
            ),
          ],

          // Contact
          if (bookingInfo!.contactNumber != null) ...[
            const SizedBox(height: AppSpacing.md),
            _detailRow(
              icon: Icons.call_rounded,
              label: lang('contact'),
              value: bookingInfo!.contactNumber!,
            ),
          ],
        ],
      ),
    );
  }

  Widget _detailRow({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: AppTextStyles.body.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(
    bool isAvailable,
    BookingStatus status,
  ) {
    if (isAvailable) {
      return SizedBox(
        height: AppSize.buttonHeight,
        child: ElevatedButton.icon(
          onPressed: onBookTap,
          icon: const Icon(
            Icons.calendar_month_rounded,
            size: 22,
          ),
          label: Text(
            lang('book_this_date'),
            style: AppTextStyles.buttonText,
          ),
        ),
      );
    }

    if (status == BookingStatus.booked) {
      return Container(
        height: AppSize.buttonHeight,
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.08),
          borderRadius: AppRadius.buttonBR,
          border: Border.all(
            color: AppColors.error.withOpacity(0.3),
          ),
        ),
        child: Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.block_rounded,
                color: AppColors.error,
                size: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                lang('already_booked'),
                style: AppTextStyles.body.copyWith(
                  color: AppColors.error,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Pending
    return Container(
      height: AppSize.buttonHeight,
      decoration: BoxDecoration(
        color: AppColors.warning.withOpacity(0.08),
        borderRadius: AppRadius.buttonBR,
        border: Border.all(
          color: AppColors.warning.withOpacity(0.3),
        ),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.hourglass_top_rounded,
              color: AppColors.warning,
              size: 22,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              lang('pending'),
              style: AppTextStyles.body.copyWith(
                color: AppColors.warning,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}