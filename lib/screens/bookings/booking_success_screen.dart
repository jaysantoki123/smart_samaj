import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../main_shell.dart';

class BookingSuccessScreen extends StatelessWidget {
  final String bookingId;
  final String eventType;
  final DateTime eventDate;
  final DateTime? endDate; // null = single day
  final String timeSlot;
  final int guestCount;
  final String hallPart;
  final bool isAC;
  final double paidAmount;
  final double remainingAmount;
  final String? utrNumber;
  final bool isHalfPaid;

  const BookingSuccessScreen({
    super.key,
    required this.bookingId,
    required this.eventType,
    required this.eventDate,
    this.endDate,
    required this.timeSlot,
    required this.guestCount,
    required this.hallPart,
    required this.isAC,
    this.paidAmount = 0.0,
    this.remainingAmount = 0.0,
    this.utrNumber,
    this.isHalfPaid = true,
  });

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';

  String get _formattedDate => endDate != null
      ? '${_fmtDate(eventDate)} → ${_fmtDate(endDate!)}'
      : _fmtDate(eventDate);

  int? get _totalDays => endDate != null
      ? endDate!.difference(eventDate).inDays + 1
      : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.pagePadding),
          child: Column(
            children: [
              // ── Scrollable Content ─────────
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: AppSpacing.xl),

                      // ── Success Icon ───────
                      _buildSuccessIcon(),

                      const SizedBox(height: AppSpacing.xl),

                      // ── Title ──────────────
                      Text(
                        lang('booking_success'),
                        style: AppTextStyles.screenTitle.copyWith(
                          color: AppColors.success,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: AppSpacing.md),

                      // ── Subtitle ───────────
                      Text(
                        lang('will_notify'),
                        style: AppTextStyles.secondaryText,
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: AppSpacing.xl),

                      // ── Booking & Payment Summary Card ─
                      _buildSummaryCard(),

                      const SizedBox(height: AppSpacing.xl),

                      // ── Info Note ──────────
                      _buildInfoNote(),
                    ],
                  ),
                ),
              ),

              // ── Bottom Buttons ─────────────
              _buildBottomButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.1),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppColors.success.withOpacity(0.3),
          width: 3,
        ),
      ),
      child: const Icon(
        Icons.check_circle_rounded,
        size: 56,
        color: AppColors.success,
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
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
          // Booking Reference Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
            child: Column(
              children: [
                Text(
                  lang('booking_ref'),
                  style: AppTextStyles.secondaryText,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '#$bookingId',
                  style: AppTextStyles.screenTitle.copyWith(
                    color: AppColors.primary,
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),

          // Details
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                _summaryRow(
                  Icons.celebration_rounded,
                  lang('event_type'),
                  eventType,
                ),
                const Divider(height: AppSpacing.xl),
                _summaryRow(
                  Icons.meeting_room_rounded,
                  lang('hall_section'),
                  '$hallPart · ${isAC ? lang('with_ac') : lang('without_ac')}',
                ),
                const Divider(height: AppSpacing.xl),
                _summaryRow(
                  Icons.calendar_month_rounded,
                  endDate != null ? lang('date_range') : lang('date'),
                  _formattedDate,
                ),
                if (_totalDays != null) ...[
                  const Divider(height: AppSpacing.xl),
                  _summaryRow(
                    Icons.timelapse_rounded,
                    lang('total_days'),
                    '$_totalDays ${lang('days')}',
                  ),
                ],
                const Divider(height: AppSpacing.xl),
                _summaryRow(
                  Icons.access_time_rounded,
                  lang('time_slot'),
                  timeSlot,
                ),
                const Divider(height: AppSpacing.xl),
                _summaryRow(
                  Icons.people_rounded,
                  lang('guests'),
                  '$guestCount ${lang('persons')}',
                ),
                const Divider(height: AppSpacing.xl),
                _summaryRow(
                  Icons.payments_rounded,
                  isHalfPaid ? lang('first_half_paid') : lang('fully_paid'),
                  '₹${paidAmount.toStringAsFixed(0)}',
                  valueColor: AppColors.success,
                ),
                if (utrNumber != null && utrNumber!.isNotEmpty) ...[
                  const Divider(height: AppSpacing.xl),
                  _summaryRow(
                    Icons.numbers_rounded,
                    'UTR / Txn Ref No.',
                    utrNumber!,
                  ),
                ],
                if (remainingAmount > 0) ...[
                  const Divider(height: AppSpacing.xl),
                  _summaryRow(
                    Icons.account_balance_wallet_rounded,
                    lang('remaining_balance'),
                    '₹${remainingAmount.toStringAsFixed(0)} (Due after event)',
                    valueColor: AppColors.warning,
                  ),
                ],
                const Divider(height: AppSpacing.xl),
                _summaryRow(
                  Icons.hourglass_top_rounded,
                  lang('verification_status'),
                  lang('verification_pending'),
                  valueColor: AppColors.pending,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.smallBR,
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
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
                  color: valueColor,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.06),
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: AppColors.info.withOpacity(0.15),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.info,
            size: 22,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              lang('booking_success_note'),
              style: AppTextStyles.body.copyWith(
                color: AppColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomButtons(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: AppSpacing.lg),

        // View My Bookings
        SizedBox(
          height: AppSize.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MainShell(initialTab: 2),
                ),
                (route) => false,
              );
            },
            icon: const Icon(Icons.menu_book_rounded, size: 22),
            label: Text(
              lang('view_my_bookings'),
              style: AppTextStyles.buttonText,
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // Back to Home
        SizedBox(
          height: AppSize.buttonHeight,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MainShell(initialTab: 0),
                ),
                (route) => false,
              );
            },
            icon: const Icon(
              Icons.home_rounded,
              size: 22,
              color: AppColors.primary,
            ),
            label: Text(
              lang('back_to_home'),
              style: AppTextStyles.buttonTextSecondary,
            ),
          ),
        ),
      ],
    );
  }
}