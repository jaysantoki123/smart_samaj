import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../models/booking_model.dart';
import '../admin_bookings/admin_booking_detail_screen.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingStore.instance,
      builder: (context, _) {
        final allBookings = BookingStore.instance.bookings;

        double totalRevenue = 0.0;
        int pendingVerificationsCount = 0;
        int partialPaymentsCount = 0;

        for (var b in allBookings) {
          totalRevenue += b.paidAmount;
          if (b.firstHalfStatus == PaymentVerificationStatus.pending ||
              b.secondHalfStatus == PaymentVerificationStatus.pending) {
            pendingVerificationsCount++;
          }
          if (b.paymentStage == PaymentStage.firstHalfPaid) {
            partialPaymentsCount++;
          }
        }

        final pendingBookings = allBookings.where((b) {
          return b.firstHalfStatus == PaymentVerificationStatus.pending ||
              b.secondHalfStatus == PaymentVerificationStatus.pending;
        }).toList();

        final partialBookings = allBookings.where((b) {
          return b.paymentStage == PaymentStage.firstHalfPaid;
        }).toList();

        final completedBookings = allBookings.where((b) {
          return b.paymentStage == PaymentStage.fullyPaid;
        }).toList();

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppBar(
            title: Text(lang('admin_payments')),
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: AppColors.primary,
              labelColor: AppColors.primary,
              unselectedLabelColor: const Color.fromARGB(255, 243, 238, 238),
              tabs: [
                Tab(text: 'All (${allBookings.length})'),
                Tab(text: 'Pending (${pendingBookings.length})'),
                Tab(text: 'Partial 50% (${partialBookings.length})'),
                Tab(text: 'Fully Paid (${completedBookings.length})'),
              ],
            ),
          ),
          body: Column(
            children: [
              // ── Top Summary Metrics Cards ─────────
              _buildMetricsHeader(totalRevenue, pendingVerificationsCount, partialPaymentsCount),

              // ── Tab Views ─────────────────────────
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildPaymentsList(allBookings),
                    _buildPaymentsList(pendingBookings),
                    _buildPaymentsList(partialBookings),
                    _buildPaymentsList(completedBookings),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMetricsHeader(double revenue, int pendingCount, int partialCount) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      color: AppColors.background,
      child: Row(
        children: [
          Expanded(
            child: _metricTile(
              label: lang('total_collected'),
              value: '₹${revenue.toStringAsFixed(0)}',
              icon: Icons.account_balance_wallet_rounded,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _metricTile(
              label: lang('pending_verifications'),
              value: '$pendingCount',
              icon: Icons.hourglass_top_rounded,
              color: AppColors.warning,
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _metricTile(
              label: lang('partial_payments'),
              value: '$partialCount',
              icon: Icons.pie_chart_outline_rounded,
              color: AppColors.info,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricTile({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: AppRadius.smallBR,
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 10,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: AppTextStyles.body.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentsList(List<UserBooking> bookings) {
    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.payments_outlined, size: 48, color: AppColors.textSecondary),
            const SizedBox(height: 12),
            Text(
              'No payments found',
              style: AppTextStyles.secondaryText,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        final b = bookings[index];
        return _buildPaymentItemCard(b);
      },
    );
  }

  Widget _buildPaymentItemCard(UserBooking b) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      shape: RoundedRectangleBorder(
        borderRadius: AppRadius.cardBR,
        side: BorderSide(color: AppColors.border),
      ),
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => AdminBookingDetailScreen(
                booking: b,
                onApprove: () => BookingStore.instance.updateBookingStatus(b.id, UserBookingStatus.approved),
                onReject: () => BookingStore.instance.updateBookingStatus(b.id, UserBookingStatus.rejected),
              ),
            ),
          );
        },
        borderRadius: AppRadius.cardBR,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '#${b.id} • ${b.userName}',
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 15),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: b.paymentStatusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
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
              const SizedBox(height: 4),
              Text(
                '${b.eventType} • ${b.formattedEventDate}',
                style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              ),

              const Divider(height: 20),

              // Amount Summary Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('${lang('total_amount')}: ₹${b.totalAmount.toStringAsFixed(0)}', style: AppTextStyles.caption),
                  Text('Paid: ₹${b.paidAmount.toStringAsFixed(0)}', style: AppTextStyles.caption.copyWith(color: AppColors.success, fontWeight: FontWeight.bold)),
                  Text('Remaining: ₹${b.remainingAmount.toStringAsFixed(0)}', style: AppTextStyles.caption.copyWith(color: AppColors.warning)),
                ],
              ),

              const SizedBox(height: 12),

              // 1st Half UTR Row with Quick Actions
              if (b.firstHalfTxnId != null) ...[
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.smallBR,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '1st Half UTR: ${b.firstHalfTxnId}',
                          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (b.firstHalfStatus == PaymentVerificationStatus.pending) ...[
                        TextButton(
                          onPressed: () => BookingStore.instance.verifyFirstHalf(b.id),
                          child: const Text('Verify', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          onPressed: () => BookingStore.instance.rejectFirstHalf(b.id),
                          child: const Text('Reject', style: TextStyle(color: AppColors.error)),
                        ),
                      ] else ...[
                        Text(
                          b.firstHalfStatus == PaymentVerificationStatus.verified ? '✓ Verified' : '✗ Rejected',
                          style: TextStyle(
                            color: b.firstHalfStatus == PaymentVerificationStatus.verified ? AppColors.success : AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],

              // 2nd Half UTR Row with Quick Actions
              if (b.secondHalfTxnId != null) ...[
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppRadius.smallBR,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.receipt_long_rounded, size: 18, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '2nd Half UTR: ${b.secondHalfTxnId}',
                          style: AppTextStyles.caption.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ),
                      if (b.secondHalfStatus == PaymentVerificationStatus.pending) ...[
                        TextButton(
                          onPressed: () => BookingStore.instance.verifySecondHalf(b.id),
                          child: const Text('Verify', style: TextStyle(color: AppColors.success, fontWeight: FontWeight.bold)),
                        ),
                        TextButton(
                          onPressed: () => BookingStore.instance.rejectSecondHalf(b.id),
                          child: const Text('Reject', style: TextStyle(color: AppColors.error)),
                        ),
                      ] else ...[
                        Text(
                          b.secondHalfStatus == PaymentVerificationStatus.verified ? '✓ Verified' : '✗ Rejected',
                          style: TextStyle(
                            color: b.secondHalfStatus == PaymentVerificationStatus.verified ? AppColors.success : AppColors.error,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
