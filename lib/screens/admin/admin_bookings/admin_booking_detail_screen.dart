import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../models/booking_model.dart';
import '../../../widgets/bookings/booking_status_chip.dart';

class AdminBookingDetailScreen extends StatelessWidget {
  final UserBooking booking;
  final VoidCallback onApprove;
  final VoidCallback onReject;

  const AdminBookingDetailScreen({
    super.key,
    required this.booking,
    required this.onApprove,
    required this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingStore.instance,
      builder: (context, _) {
        final liveBooking = BookingStore.instance.getBookingById(booking.id) ?? booking;
        final isPending = liveBooking.status == UserBookingStatus.pending;

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppBar(
            title: Text(lang('request_details')),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppSpacing.pagePadding),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Status header
                      _buildStatusHeader(liveBooking),

                      const SizedBox(height: AppSpacing.lg),

                      // Admin Payment Verification Card
                      _buildPaymentVerificationCard(context, liveBooking),

                      const SizedBox(height: AppSpacing.lg),

                      // Applicant info
                      _buildInfoCard(
                        title: lang('applicant'),
                        icon: Icons.person_rounded,
                        children: [
                          _row(Icons.person_rounded, lang('name'), liveBooking.userName),
                          const Divider(height: AppSpacing.xl),
                          _row(Icons.phone_rounded, lang('contact_number'), liveBooking.mobileNumber),
                          const Divider(height: AppSpacing.xl),
                          _row(Icons.calendar_today_rounded, lang('applied_on'), liveBooking.formattedBookedOn),
                        ],
                      ),

                      const SizedBox(height: AppSpacing.lg),

                      // Event info
                      _buildInfoCard(
                        title: lang('event_info'),
                        icon: Icons.celebration_rounded,
                        children: [
                          _row(Icons.category_rounded, lang('event_type'), liveBooking.eventType),
                          const Divider(height: AppSpacing.xl),
                          _row(Icons.event_rounded, lang('event_date'), liveBooking.formattedEventDate),
                          const Divider(height: AppSpacing.xl),
                          _row(Icons.meeting_room_rounded, lang('hall_section'), '${liveBooking.hallPart} · ${liveBooking.isAC ? lang('with_ac') : lang('without_ac')}'),
                          const Divider(height: AppSpacing.xl),
                          _row(Icons.access_time_rounded, lang('time_slot'), liveBooking.timeSlot),
                          const Divider(height: AppSpacing.xl),
                          _row(Icons.people_rounded, lang('total_guests'), '${liveBooking.guestCount} ${lang('persons')}'),
                        ],
                      ),

                      if (liveBooking.note != null) ...[
                        const SizedBox(height: AppSpacing.lg),
                        Container(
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
                              const Icon(Icons.notes_rounded, color: AppColors.info, size: 20),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(lang('note'), style: AppTextStyles.caption),
                                    const SizedBox(height: 4),
                                    Text(liveBooking.note!, style: AppTextStyles.body),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: AppSpacing.xl),
                    ],
                  ),
                ),
              ),

              // Action buttons for pending booking approval
              if (isPending) _buildActionBar(),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusHeader(UserBooking b) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: b.statusColor.withOpacity(0.2),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: b.statusColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              b.statusIcon,
              color: b.statusColor,
              size: 32,
            ),
          ),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '#${b.id}',
                  style: AppTextStyles.caption,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  b.eventType,
                  style: AppTextStyles.sectionTitle,
                ),
                const SizedBox(height: AppSpacing.sm),
                BookingStatusChip(booking: b),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Admin Payment Verification Card
  Widget _buildPaymentVerificationCard(BuildContext context, UserBooking b) {
    return Container(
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                const Icon(Icons.payments_rounded, color: AppColors.primary, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Text(lang('payment_details'), style: AppTextStyles.cardTitle),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: b.paymentStatusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    b.paymentStatusLabel,
                    style: AppTextStyles.caption.copyWith(
                      color: b.paymentStatusColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                _row(Icons.account_balance_rounded, lang('total_amount'), '₹${b.totalAmount.toStringAsFixed(0)}'),
                const Divider(height: AppSpacing.xl),
                _row(Icons.check_circle_outline_rounded, lang('amount_to_pay'), '₹${b.paidAmount.toStringAsFixed(0)}'),
                const Divider(height: AppSpacing.xl),
                _row(Icons.pending_actions_rounded, lang('remaining_balance'), '₹${b.remainingAmount.toStringAsFixed(0)}'),

                // ── 1st Half Payment Admin Section ──
                const SizedBox(height: AppSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.smallBR,
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            lang('pay_first_half'),
                            style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
                          ),
                          _buildVerificationBadge(b.firstHalfStatus),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${lang('first_half_utr')}: ${b.firstHalfTxnId ?? 'Not Paid'}',
                        style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                      ),
                      if (b.firstHalfTxnId != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  BookingStore.instance.rejectFirstHalf(b.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('1st Half Rejected'), backgroundColor: AppColors.error),
                                  );
                                },
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: AppColors.error),
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                child: Text(lang('reject_first_half'), style: const TextStyle(color: AppColors.error, fontSize: 12)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  BookingStore.instance.verifyFirstHalf(b.id);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('1st Half Verified!'), backgroundColor: AppColors.success),
                                  );
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  padding: const EdgeInsets.symmetric(vertical: 8),
                                ),
                                child: Text(lang('verify_first_half'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),

                // ── 2nd Half Payment Admin Section ──
                if (b.paymentOption == PaymentOption.half || b.secondHalfTxnId != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadius.smallBR,
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              lang('second_half_payment'),
                              style: AppTextStyles.body.copyWith(fontWeight: FontWeight.bold),
                            ),
                            _buildVerificationBadge(b.secondHalfStatus),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${lang('second_half_utr')}: ${b.secondHalfTxnId ?? 'Pending User Payment'}',
                          style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                        ),
                        if (b.secondHalfTxnId != null) ...[
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: () {
                                    BookingStore.instance.rejectSecondHalf(b.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('2nd Half Rejected'), backgroundColor: AppColors.error),
                                    );
                                  },
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(color: AppColors.error),
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: Text(lang('reject_second_half'), style: const TextStyle(color: AppColors.error, fontSize: 12)),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () {
                                    BookingStore.instance.verifySecondHalf(b.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('2nd Half Verified!'), backgroundColor: AppColors.success),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.success,
                                    padding: const EdgeInsets.symmetric(vertical: 8),
                                  ),
                                  child: Text(lang('verify_second_half'), style: const TextStyle(color: Colors.white, fontSize: 12)),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerificationBadge(PaymentVerificationStatus status) {
    String text;
    Color color;
    switch (status) {
      case PaymentVerificationStatus.verified:
        text = 'Verified';
        color = AppColors.success;
        break;
      case PaymentVerificationStatus.rejected:
        text = 'Rejected';
        color = AppColors.error;
        break;
      case PaymentVerificationStatus.pending:
        text = 'Pending';
        color = AppColors.warning;
        break;
      case PaymentVerificationStatus.none:
      default:
        text = 'Unpaid';
        color = AppColors.textSecondary;
        break;
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: [
                Icon(icon, color: AppColors.primary, size: 22),
                const SizedBox(width: AppSpacing.sm),
                Text(title, style: AppTextStyles.cardTitle),
              ],
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _row(IconData icon, String label, String value) {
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
              Text(label, style: AppTextStyles.caption),
              const SizedBox(height: 2),
              Text(value, style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: AppSize.buttonHeight,
                child: OutlinedButton.icon(
                  onPressed: onReject,
                  icon: const Icon(Icons.close_rounded, color: AppColors.error),
                  label: Text(lang('reject'), style: AppTextStyles.buttonTextSecondary.copyWith(color: AppColors.error)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.error),
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: SizedBox(
                height: AppSize.buttonHeight,
                child: ElevatedButton.icon(
                  onPressed: onApprove,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(lang('approve'), style: AppTextStyles.buttonText),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.success,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}