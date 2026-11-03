import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../models/booking_model.dart';
import '../../../widgets/admin/admin_booking_card.dart';
import '../../../widgets/admin/booking_action_sheet.dart';
import '../../../screens/admin/admin_bookings/admin_booking_detail_screen.dart';

class AdminBookingsScreen extends StatefulWidget {
  const AdminBookingsScreen({super.key});

  @override
  State<AdminBookingsScreen> createState() =>
      _AdminBookingsScreenState();
}

class _AdminBookingsScreenState extends State<AdminBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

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
        status: UserBookingStatus.approved,
        bookedOn: now.subtract(const Duration(days: 3)),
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

  List<UserBooking> _filterBookings(UserBookingStatus? status) {
    var filtered = _allBookings;

    if (status != null) {
      filtered =
          filtered.where((b) => b.status == status).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((b) {
        return b.userName
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            b.id
                .toLowerCase()
                .contains(_searchQuery.toLowerCase()) ||
            b.eventType
                .toLowerCase()
                .contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  void _onApprove(UserBooking booking) {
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

  void _onReject(UserBooking booking) {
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
            child: Column(
              children: [
                // Top bar
            _buildTopBar(),

            // Search bar
            _buildSearchBar(),

            // Tab bar
            _buildTabBar(),

            // Tab content
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildList(null),
                  _buildList(UserBookingStatus.pending),
                  _buildList(UserBookingStatus.approved),
                  _buildList(UserBookingStatus.rejected),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  },
);
}

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.md,
      ),
      color: AppColors.background,
      child: Row(
        children: [
          Expanded(
            child: Text(
              lang('manage_bookings'),
              style: AppTextStyles.sectionTitle,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.xs,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: AppRadius.smallBR,
            ),
            child: Text(
              '${_allBookings.length}',
              style: AppTextStyles.body.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.sm,
      ),
      child: TextField(
        controller: _searchController,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: lang('search_booking'),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textSecondary,
          ),
          filled: true,
          fillColor: AppColors.scaffoldBackground,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.md,
          ),
          border: OutlineInputBorder(
            borderRadius: AppRadius.mediumBR,
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (val) {
          setState(() => _searchQuery = val);
        },
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.background,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        isScrollable: true,
        labelStyle: AppTextStyles.secondaryText.copyWith(
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: AppTextStyles.secondaryText,
        tabs: [
          Tab(text: lang('all')),
          Tab(text: '${lang('pending')} ($_pendingCount)'),
          Tab(text: lang('approved')),
          Tab(text: lang('rejected')),
        ],
      ),
    );
  }

  int get _pendingCount => _allBookings
      .where((b) => b.status == UserBookingStatus.pending)
      .length;

  Widget _buildList(UserBookingStatus? status) {
    final bookings = _filterBookings(status);

    if (bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.inbox_rounded,
              size: 56,
              color: AppColors.border,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              lang('no_data'),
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
        final booking = bookings[index];
        return AdminBookingCard(
          booking: booking,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AdminBookingDetailScreen(
                  booking: booking,
                  onApprove: () => _onApprove(booking),
                  onReject: () => _onReject(booking),
                ),
              ),
            );
          },
          onApprove: booking.status == UserBookingStatus.pending
              ? () => _onApprove(booking)
              : null,
          onReject: booking.status == UserBookingStatus.pending
              ? () => _onReject(booking)
              : null,
        );
      },
    );
  }
}