import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
import '../../widgets/bookings/booking_status_chip.dart';
import 'payment_screen.dart';

class BookingDetailsScreen extends StatelessWidget {
  final UserBooking booking;

  const BookingDetailsScreen({
    super.key,
    required this.booking,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingStore.instance,
      builder: (context, _) {
        final liveBooking = BookingStore.instance.getBookingById(booking.id) ?? booking;

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppBar(
            title: Text(lang('booking_details')),
            leading: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back_rounded),
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Status Header Card ───────────
                _buildStatusHeader(liveBooking),

                const SizedBox(height: AppSpacing.lg),

                // ── Payment Details Card ─────────
                _buildPaymentCard(context, liveBooking),

                const SizedBox(height: AppSpacing.lg),

                // ── Booking Info Card ────────────
                _buildBookingInfoCard(liveBooking),

                const SizedBox(height: AppSpacing.lg),

                // ── Event Info Card ──────────────
                _buildEventInfoCard(liveBooking),

                const SizedBox(height: AppSpacing.lg),

                // ── Contact Info Card ────────────
                _buildContactInfoCard(liveBooking),

                // ── Note Card ────────────────────
                if (liveBooking.note != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  _buildNoteCard(liveBooking),
                ],

                const SizedBox(height: AppSpacing.sectionGap),

                // ── Action Buttons ───────────────
                _buildActionButtons(context, liveBooking),

                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Status header with big icon
  Widget _buildStatusHeader(UserBooking b) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xl),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: b.statusColor.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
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

  /// Detailed Payment Breakdown Card (with Pay Second Half action)
  Widget _buildPaymentCard(BuildContext context, UserBooking b) {
    return Container(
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
                _buildDetailRow(
                  icon: Icons.account_balance_rounded,
                  label: lang('total_amount'),
                  value: '₹${b.totalAmount.toStringAsFixed(0)}',
                ),
                const Divider(height: AppSpacing.xl),
                _buildDetailRow(
                  icon: Icons.check_circle_outline_rounded,
                  label: lang('amount_to_pay'),
                  value: '₹${b.paidAmount.toStringAsFixed(0)}',
                  valueColor: AppColors.success,
                ),
                const Divider(height: AppSpacing.xl),
                _buildDetailRow(
                  icon: Icons.pending_actions_rounded,
                  label: lang('remaining_balance'),
                  value: '₹${b.remainingAmount.toStringAsFixed(0)}',
                  valueColor: b.remainingAmount > 0 ? AppColors.warning : AppColors.textSecondary,
                ),

                // 1st Half UTR Section
                if (b.firstHalfTxnId != null) ...[
                  const Divider(height: AppSpacing.xl),
                  _buildDetailRow(
                    icon: Icons.receipt_long_rounded,
                    label: '${lang('first_half_paid')} (UTR)',
                    value: '${b.firstHalfTxnId} • ${_getStatusBadge(b.firstHalfStatus)}',
                  ),
                ],

                // 2nd Half UTR Section
                if (b.secondHalfTxnId != null) ...[
                  const Divider(height: AppSpacing.xl),
                  _buildDetailRow(
                    icon: Icons.receipt_long_rounded,
                    label: '${lang('second_half_payment')} (UTR)',
                    value: '${b.secondHalfTxnId} • ${_getStatusBadge(b.secondHalfStatus)}',
                  ),
                ],

                // Pay Second Half Prominent Button
                if (b.canPaySecondHalf) ...[
                  const SizedBox(height: AppSpacing.lg),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => PaymentScreen(
                              booking: b,
                              isSecondHalf: true,
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: AppRadius.smallBR,
                        ),
                      ),
                      icon: const Icon(Icons.qr_code_2_rounded, size: 22),
                      label: Text(
                        '${lang('pay_second_half')} (₹${b.remainingAmount.toStringAsFixed(0)})',
                        style: AppTextStyles.buttonText,
                      ),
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

  String _getStatusBadge(PaymentVerificationStatus status) {
    switch (status) {
      case PaymentVerificationStatus.verified:
        return '✓ Verified';
      case PaymentVerificationStatus.rejected:
        return '✗ Rejected';
      case PaymentVerificationStatus.pending:
      default:
        return '⏳ Pending';
    }
  }

  /// Booking info card
  Widget _buildBookingInfoCard(UserBooking b) {
    return _buildInfoCard(
      title: lang('booking_info'),
      icon: Icons.confirmation_number_rounded,
      children: [
        _buildDetailRow(
          icon: Icons.tag_rounded,
          label: lang('booking_id'),
          value: b.displayBookingNumber,
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.calendar_today_rounded,
          label: lang('booking_date'),
          value: b.formattedBookedOn,
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.info_outline_rounded,
          label: lang('status'),
          value: b.statusLabel,
          valueColor: b.statusColor,
        ),
      ],
    );
  }

  /// Event info card
  Widget _buildEventInfoCard(UserBooking b) {
    return _buildInfoCard(
      title: lang('event_info'),
      icon: Icons.celebration_rounded,
      children: [
        _buildDetailRow(
          icon: Icons.event_rounded,
          label: lang('event_date'),
          value: b.formattedEventDate,
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.category_rounded,
          label: lang('event_type'),
          value: b.eventType,
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.meeting_room_rounded,
          label: lang('hall_section'),
          value: '${b.hallPart} · ${b.isAC ? lang('with_ac') : lang('without_ac')}',
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.access_time_rounded,
          label: lang('time_slot'),
          value: b.timeSlot,
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.people_rounded,
          label: lang('total_guests'),
          value: '${b.guestCount} ${lang('persons')}',
        ),
      ],
    );
  }

  /// Contact info card
  Widget _buildContactInfoCard(UserBooking b) {
    return _buildInfoCard(
      title: lang('contact_info'),
      icon: Icons.contact_phone_rounded,
      children: [
        _buildDetailRow(
          icon: Icons.person_rounded,
          label: lang('name'),
          value: b.userName,
        ),
        const Divider(height: AppSpacing.xl),
        _buildDetailRow(
          icon: Icons.phone_rounded,
          label: lang('contact_number'),
          value: b.mobileNumber,
        ),
      ],
    );
  }

  /// Note card
  Widget _buildNoteCard(UserBooking b) {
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
            Icons.notes_rounded,
            color: AppColors.info,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              b.note!,
              style: AppTextStyles.body.copyWith(
                color: AppColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Reusable info card wrapper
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
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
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

  /// Single detail row
  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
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
          child: Icon(
            icon,
            size: 18,
            color: AppColors.primary,
          ),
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

  /// Action buttons at bottom
  Widget _buildActionButtons(BuildContext context, UserBooking b) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (b.canCancel) ...[
          SizedBox(
            height: AppSize.buttonHeight,
            child: OutlinedButton.icon(
              onPressed: () => _showCancelDialog(context, b),
              icon: const Icon(
                Icons.cancel_outlined,
                size: 22,
                color: AppColors.error,
              ),
              label: Text(
                lang('cancel_booking'),
                style: AppTextStyles.buttonTextSecondary.copyWith(
                  color: AppColors.error,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(
                  color: AppColors.error,
                  width: 1.5,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        SizedBox(
          height: AppSize.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.call_rounded, size: 22),
            label: Text(
              lang('call_for_help'),
              style: AppTextStyles.buttonText,
            ),
          ),
        ),
      ],
    );
  }

  void _showCancelDialog(BuildContext context, UserBooking b) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.warning_rounded,
              color: AppColors.warning,
              size: 28,
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              lang('cancel_booking'),
              style: AppTextStyles.cardTitle,
            ),
          ],
        ),
        content: Text(
          lang('cancel_confirm'),
          style: AppTextStyles.body,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              lang('no'),
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final intId = int.tryParse(b.id) ??
                  int.tryParse(b.id.replaceAll(RegExp(r'[^0-9]'), '')) ??
                  0;

              if (intId > 0) {
                try {
                  await BookingApiService.instance.cancelBooking(intId, 'Cancelled by user');
                } catch (e) {
                  debugPrint('API cancel error: $e');
                }
              }

              BookingStore.instance.updateBookingStatus(b.id, UserBookingStatus.cancelled);
              BookingStore.instance.loadBookingsFromApi().catchError((_) => <UserBooking>[]);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(lang('booking_cancelled')),
                    backgroundColor: AppColors.success,
                  ),
                );
                Navigator.pop(context);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              minimumSize: const Size(100, 44),
            ),
            child: Text(
              lang('yes'),
              style: AppTextStyles.buttonText,
            ),
          ),
        ],
      ),
    );
  }
}