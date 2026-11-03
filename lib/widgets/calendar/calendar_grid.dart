import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../utils/calendar_helper.dart';

class CalendarGrid extends StatelessWidget {
  final int year;
  final int month;
  final Map<int, DateBookingInfo> bookings;
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onDateTap;

  const CalendarGrid({
    super.key,
    required this.year,
    required this.month,
    required this.bookings,
    required this.selectedDate,
    required this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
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
      child: Column(
        children: [
          // ── Weekday Headers ────────────────
          _buildWeekdayHeaders(),

          const SizedBox(height: AppSpacing.sm),

          // ── Date Grid ──────────────────────
          _buildDateGrid(),
        ],
      ),
    );
  }

  /// Weekday header row (સોમ, મંગળ, ...)
  Widget _buildWeekdayHeaders() {
    final weekdays = CalendarHelper.getWeekdayNames();

    return Row(
      children: weekdays.map((day) {
        return Expanded(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                vertical: AppSpacing.sm,
              ),
              child: Text(
                day,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  /// Calendar date grid
  Widget _buildDateGrid() {
    final daysInMonth = CalendarHelper.daysInMonth(year, month);
    final firstWeekday = CalendarHelper.firstWeekdayOfMonth(
      year,
      month,
    );

    // Total cells needed (empty + days)
    final totalCells = firstWeekday + daysInMonth;
    final totalRows = (totalCells / 7).ceil();

    return Column(
      children: List.generate(totalRows, (row) {
        return Row(
          children: List.generate(7, (col) {
            final cellIndex = row * 7 + col;
            final day = cellIndex - firstWeekday + 1;

            // Empty cell before month starts
            if (cellIndex < firstWeekday || day > daysInMonth) {
              return const Expanded(child: SizedBox(height: 52));
            }

            return Expanded(
              child: _buildDateCell(day),
            );
          }),
        );
      }),
    );
  }

  /// Individual date cell
  Widget _buildDateCell(int day) {
    final date = DateTime(year, month, day);
    final isToday = CalendarHelper.isToday(date);
    final isPast = CalendarHelper.isPast(date);
    final bookingInfo = bookings[day];
    final isSelected = selectedDate != null &&
        CalendarHelper.isSameDay(date, selectedDate!);

    // Determine cell color
    Color? bgColor;
    Color textColor = AppColors.textPrimary;
    Color? dotColor;

    if (isPast) {
      textColor = AppColors.textSecondary.withOpacity(0.5);
    } else if (bookingInfo != null) {
      dotColor = bookingInfo.statusColor;
    }

    if (isSelected) {
      bgColor = AppColors.primary;
      textColor = AppColors.textOnPrimary;
    } else if (isToday) {
      bgColor = AppColors.primary.withOpacity(0.1);
      textColor = AppColors.primary;
    }

    return GestureDetector(
      onTap: isPast ? null : () => onDateTap(date),
      behavior: HitTestBehavior.opaque,
      child: Container(
        height: 52,
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppRadius.smallBR,
          border: isToday && !isSelected
              ? Border.all(
                  color: AppColors.primary,
                  width: 1.5,
                )
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Day number
            Text(
              '$day',
              style: AppTextStyles.body.copyWith(
                color: textColor,
                fontWeight: isToday || isSelected
                    ? FontWeight.w700
                    : FontWeight.w500,
                fontSize: 15,
              ),
            ),

            // Status dot
            if (dotColor != null && !isPast) ...[
              const SizedBox(height: 3),
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.textOnPrimary
                      : dotColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}