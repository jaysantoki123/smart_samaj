import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../localization/languages/lang.dart';
import '../../../../models/booking_model.dart';
import '../../../../widgets/admin/admin_stat_card.dart';
import '../../../../widgets/admin/admin_booking_card.dart';
import '../../../../widgets/admin/booking_action_sheet.dart';
import '../../../../screens/admin/admin_shell.dart';
import '../../../../screens/admin/admin_bookings/admin_booking_detail_screen.dart';

class AdminHomeScreen extends StatefulWidget {
  const AdminHomeScreen({super.key});

  @override
  State<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends State<AdminHomeScreen> {

  List<UserBooking> _getSampleBookings() {
    final now = DateTime.now();
    return [
      UserBooking(
        id: 'BK001',
        userName: 'રમેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('wedding'),
        eventDate: now.add(const Duration(days: 10)),
        timeSlot: lang('full_day'),
        guestCount: 300,
        status: UserBookingStatus.pending,
        bookedOn: now.subtract(const Duration(days: 1)),
      ),
      UserBooking(
        id: 'BK002',
        userName: 'સુરેશભાઈ શાહ',
        mobileNumber: '+91 91234 56789',
        eventType: lang('engagement'),
        eventDate: now.add(const Duration(days: 20)),
        timeSlot: lang('evening'),
        guestCount: 150,
        status: UserBookingStatus.pending,
        bookedOn: now.subtract(const Duration(days: 2)),
      ),
      UserBooking(
        id: 'BK003',
        userName: 'મહેશભાઈ જોશી',
        mobileNumber: '+91 99887 76655',
        eventType: lang('religious'),
        eventDate: now.add(const Duration(days: 5)),
        timeSlot: lang('full_day'),
        guestCount: 200,
        status: UserBookingStatus.pending,
        bookedOn: now,
      ),
      UserBooking(
        id: 'BK004',
        userName: 'કિશનભાઈ મકવાણા',
        mobileNumber: '+91 87654 32109',
        eventType: lang('birthday'),
        eventDate: now.add(const Duration(days: 15)),
        timeSlot: lang('evening'),
        guestCount: 80,
        status: UserBookingStatus.approved,
        bookedOn: now.subtract(const Duration(days: 5)),
      ),
      UserBooking(
        id: 'BK005',
        userName: 'અનિલભાઈ દવે',
        mobileNumber: '+91 76543 21098',
        eventType: lang('meeting'),
        eventDate: now.subtract(const Duration(days: 5)),
        timeSlot: lang('morning'),
        guestCount: 40,
        status: UserBookingStatus.completed,
        bookedOn: now.subtract(const Duration(days: 15)),
      ),
      UserBooking(
        id: 'BK006',
        userName: 'વિજયભાઈ ત્રિવેદી',
        mobileNumber: '+91 65432 10987',
        eventType: lang('wedding'),
        eventDate: now.subtract(const Duration(days: 10)),
        timeSlot: lang('full_day'),
        guestCount: 350,
        status: UserBookingStatus.rejected,
        bookedOn: now.subtract(const Duration(days: 20)),
      ),
    ];
  }

  List<UserBooking> get _allBookings => BookingStore.instance.bookings;

  int get _pendingCount => _allBookings
      .where((b) => b.status == UserBookingStatus.pending)
      .length;

  int get _approvedCount => _allBookings
      .where((b) => b.status == UserBookingStatus.approved)
      .length;

  int get _rejectedCount => _allBookings
      .where((b) => b.status == UserBookingStatus.rejected)
      .length;

  List<UserBooking> get _pendingBookings => _allBookings
      .where((b) => b.status == UserBookingStatus.pending)
      .toList();

  void _showApproveSheet(UserBooking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BookingActionSheet(
        isApprove: true,
        onConfirm: () {
          BookingStore.instance.updateBookingStatus(booking.id, UserBookingStatus.approved);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(lang('booking_approved')),
              backgroundColor: AppColors.success,
            ),
          );
        },
      ),
    );
  }

  void _showRejectSheet(UserBooking booking) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: BookingActionSheet(
          isApprove: false,
          onConfirm: () {
            BookingStore.instance.updateBookingStatus(booking.id, UserBookingStatus.rejected);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(lang('booking_rejected')),
                backgroundColor: AppColors.error,
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingStore.instance,
      builder: (context, _) {
        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Top Bar ────────────────────
                  _buildTopBar(),

                  const SizedBox(height: AppSpacing.lg),

                  // ── Stat Cards Grid ────────────
                  _buildStatsGrid(),

                  const SizedBox(height: AppSpacing.sectionGap),

                  // ── Pending Requests ───────────
                  _buildPendingSection(),

                  const SizedBox(height: AppSpacing.lg),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTopBar() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: AppColors.primaryDark.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.admin_panel_settings_rounded,
            color: AppColors.primaryDark,
            size: 24,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                lang('admin_panel'),
                style: AppTextStyles.caption,
              ),
              Text(
                lang('dashboard'),
                style: AppTextStyles.sectionTitle,
              ),
            ],
          ),
        ),
        // Pending badge
        if (_pendingCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.error,
              borderRadius: AppRadius.smallBR,
            ),
            child: Text(
              '$_pendingCount ${lang('pending')}',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textOnPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: AppSpacing.md,
      mainAxisSpacing: AppSpacing.md,
      childAspectRatio: 1.1,
      children: [
        AdminStatCard(
          title: lang('total_bookings'),
          value: '${_allBookings.length}',
          icon: Icons.menu_book_rounded,
          color: AppColors.primary,
          onTap: () =>
              AdminShellState.of(context)?.switchTab(1),
        ),
        AdminStatCard(
          title: lang('pending_approvals'),
          value: '$_pendingCount',
          icon: Icons.hourglass_top_rounded,
          color: AppColors.pending,
          onTap: () =>
              AdminShellState.of(context)?.switchTab(1),
        ),
        AdminStatCard(
          title: lang('approved_bookings'),
          value: '$_approvedCount',
          icon: Icons.check_circle_rounded,
          color: AppColors.success,
        ),
        AdminStatCard(
          title: lang('rejected_bookings'),
          value: '$_rejectedCount',
          icon: Icons.cancel_rounded,
          color: AppColors.error,
        ),
      ],
    );
  }

  Widget _buildPendingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                lang('pending_requests'),
                style: AppTextStyles.sectionTitle,
              ),
            ),
            if (_pendingBookings.isNotEmpty)
              GestureDetector(
                onTap: () =>
                    AdminShellState.of(context)?.switchTab(1),
                child: Text(
                  lang('view_all'),
                  style: AppTextStyles.secondaryText.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),

        const SizedBox(height: AppSpacing.lg),

        if (_pendingBookings.isEmpty)
          _buildEmptyPending()
        else
          ..._pendingBookings.map((booking) => AdminBookingCard(
                booking: booking,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          AdminBookingDetailScreen(
                        booking: booking,
                        onApprove: () =>
                            _showApproveSheet(booking),
                        onReject: () =>
                            _showRejectSheet(booking),
                      ),
                    ),
                  );
                },
                onApprove: () => _showApproveSheet(booking),
                onReject: () => _showRejectSheet(booking),
              )),
      ],
    );
  }

  Widget _buildEmptyPending() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.xxxl),
      decoration: BoxDecoration(
        color: AppColors.success.withOpacity(0.05),
        borderRadius: AppRadius.cardBR,
        border: Border.all(
          color: AppColors.success.withOpacity(0.15),
        ),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 56,
            color: AppColors.success,
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            lang('all_clear'),
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.success,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            lang('no_pending'),
            style: AppTextStyles.secondaryText,
          ),
        ],
      ),
    );
  }
}