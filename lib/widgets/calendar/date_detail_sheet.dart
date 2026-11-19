import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_api_models.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../utils/calendar_helper.dart';

class DateDetailSheet extends StatefulWidget {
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
  State<DateDetailSheet> createState() => _DateDetailSheetState();
}

class _DateDetailSheetState extends State<DateDetailSheet> {
  bool _isLoadingSections = true;
  List<DateSectionDetail> _sections = [];

  @override
  void initState() {
    super.initState();
    _fetchSections();
  }

  Future<void> _fetchSections() async {
    final dateStr =
        '${widget.date.year}-${widget.date.month.toString().padLeft(2, '0')}-${widget.date.day.toString().padLeft(2, '0')}';
    try {
      final list = await BookingApiService.instance.fetchDateSections(
        date: dateStr,
      );
      if (mounted) {
        setState(() {
          _sections = list;
          _isLoadingSections = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoadingSections = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPast = CalendarHelper.isPast(widget.date);
    final isToday = CalendarHelper.isToday(widget.date);

    BookingStatus status =
        widget.bookingInfo?.status ?? BookingStatus.available;
    if (_sections.isNotEmpty) {
      final bookedCount = _sections.where((s) => !s.isAvailable).length;
      if (bookedCount == 0) {
        status = BookingStatus.available;
      } else if (bookedCount >= _sections.length) {
        status = BookingStatus.booked;
      } else {
        status = BookingStatus.partial;
      }
    }

    final bool canBook =
        !isPast &&
        (status == BookingStatus.available || status == BookingStatus.partial);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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

          const SizedBox(height: AppSpacing.lg),

          // ── Sections Availability ──────────
          _buildSectionsList(),

          // ── Booking Details (if available in bookingInfo) ────
          if (widget.bookingInfo != null &&
              (widget.bookingInfo!.eventType != null ||
                  widget.bookingInfo!.timeSlot != null ||
                  widget.bookingInfo!.bookedBy != null)) ...[
            const SizedBox(height: AppSpacing.md),
            _buildBookingDetails(),
          ],

          const SizedBox(height: AppSpacing.xl),

          // ── Action Button ──────────────────
          _buildActionButton(canBook, isPast),

          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

  Widget _buildDateHeader(bool isToday) {
    final dayNum = widget.date.day.toString().padLeft(2, '0');
    final monthName = CalendarHelper.getMonthName(widget.date.month);

    return Row(
      children: [
        // Big date number
        Container(
          width: 64,
          height: 64,
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: AppRadius.mediumBR,
            border: Border.all(color: AppColors.primaryLight),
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
                '$monthName ${widget.date.year}',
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
    String subtitle;
    IconData icon;

    switch (status) {
      case BookingStatus.available:
        color = AppColors.available;
        label = lang('available');
        subtitle = lang('all_sections_available');
        icon = Icons.event_available_rounded;
        break;
      case BookingStatus.booked:
        color = AppColors.booked;
        label = lang('booked');
        subtitle = lang('all_sections_booked');
        icon = Icons.event_busy_rounded;
        break;
      case BookingStatus.pending:
      case BookingStatus.partial:
        color = AppColors.pending;
        label = lang('partial');
        subtitle = lang('partially_booked');
        icon = Icons.pending_actions_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: AppRadius.smallBR,
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: AppTextStyles.cardTitle.copyWith(color: color),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  subtitle,
                  style: AppTextStyles.secondaryText.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionsList() {
    if (_isLoadingSections) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.primary,
            ),
          ),
        ),
      );
    }

    if (_sections.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang('sections_status'),
          style: AppTextStyles.body.copyWith(
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        ..._sections.map((sec) {
          final isSecAvail = sec.isAvailable;
          final color = isSecAvail ? AppColors.available : AppColors.booked;

          return Container(
            margin: const EdgeInsets.only(bottom: AppSpacing.xs),
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.smallBR,
              border: Border.all(color: color.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  isSecAvail
                      ? Icons.check_circle_outline_rounded
                      : Icons.cancel_outlined,
                  color: color,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sec.sectionName,
                        style: AppTextStyles.body.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (sec.capacity > 0)
                        Text(
                          '${sec.capacity} ${lang('guests')}',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: AppRadius.smallBR,
                  ),
                  child: Text(
                    isSecAvail
                        ? lang('section_available')
                        : lang('section_booked'),
                    style: AppTextStyles.caption.copyWith(
                      color: color,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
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
          if (widget.bookingInfo!.eventType != null)
            _detailRow(
              icon: Icons.celebration_rounded,
              label: lang('event'),
              value: widget.bookingInfo!.eventType!,
            ),

          // Time slot
          if (widget.bookingInfo!.timeSlot != null) ...[
            const SizedBox(height: AppSpacing.md),
            _detailRow(
              icon: Icons.access_time_rounded,
              label: lang('time_slot'),
              value: widget.bookingInfo!.timeSlot!,
            ),
          ],

          // Booked by
          if (widget.bookingInfo!.bookedBy != null) ...[
            const SizedBox(height: AppSpacing.md),
            _detailRow(
              icon: Icons.person_rounded,
              label: lang('booked_by'),
              value: widget.bookingInfo!.bookedBy!,
            ),
          ],

          // Contact
          if (widget.bookingInfo!.contactNumber != null) ...[
            const SizedBox(height: AppSpacing.md),
            _detailRow(
              icon: Icons.call_rounded,
              label: lang('contact'),
              value: widget.bookingInfo!.contactNumber!,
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
              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionButton(bool canBook, bool isPast) {
    if (isPast) {
      return Container(
        height: AppSize.buttonHeight,
        decoration: BoxDecoration(
          color: AppColors.textSecondary.withValues(alpha: 0.08),
          borderRadius: AppRadius.buttonBR,
        ),
        child: Center(
          child: Text(
            lang('date_not_available'),
            style: AppTextStyles.body.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    if (canBook) {
      return SizedBox(
        height: AppSize.buttonHeight,
        child: ElevatedButton.icon(
          onPressed: widget.onBookTap,
          icon: const Icon(Icons.calendar_month_rounded, size: 22),
          label: Text(lang('book_this_date'), style: AppTextStyles.buttonText),
        ),
      );
    }

    return Container(
      height: AppSize.buttonHeight,
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.08),
        borderRadius: AppRadius.buttonBR,
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.block_rounded, color: AppColors.error, size: 22),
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
}
