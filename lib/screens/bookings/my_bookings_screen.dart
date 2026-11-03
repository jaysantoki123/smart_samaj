import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import 'booking_details_screen.dart';
import '../../widgets/bookings/booking_card.dart';
import '../../widgets/bookings/empty_bookings.dart';
import '../main_shell.dart';

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Sample bookings ────────────────────────
  // Replace with API data later
  List<UserBooking> _getSampleBookings() {
    final now = DateTime.now();

    return [
      UserBooking(
        id: 'BK001',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('wedding'),
        eventDate: now.add(const Duration(days: 15)),
        timeSlot: lang('full_day'),
        guestCount: 300,
        status: UserBookingStatus.approved,
        bookedOn: now.subtract(const Duration(days: 10)),
      ),
      UserBooking(
        id: 'BK002',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('engagement'),
        eventDate: now.add(const Duration(days: 30)),
        timeSlot: lang('evening'),
        guestCount: 150,
        status: UserBookingStatus.pending,
        bookedOn: now.subtract(const Duration(days: 3)),
        note: 'સાંજે 4 વાગ્યા પછી',
      ),
      UserBooking(
        id: 'BK003',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('birthday'),
        eventDate: now.add(const Duration(days: 45)),
        timeSlot: lang('evening'),
        guestCount: 80,
        status: UserBookingStatus.pending,
        bookedOn: now.subtract(const Duration(days: 1)),
      ),
      UserBooking(
        id: 'BK004',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('meeting'),
        eventDate: now.subtract(const Duration(days: 20)),
        timeSlot: lang('morning'),
        guestCount: 50,
        status: UserBookingStatus.completed,
        bookedOn: now.subtract(const Duration(days: 30)),
      ),
      UserBooking(
        id: 'BK005',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('religious'),
        eventDate: now.subtract(const Duration(days: 60)),
        timeSlot: lang('full_day'),
        guestCount: 200,
        status: UserBookingStatus.completed,
        bookedOn: now.subtract(const Duration(days: 75)),
      ),
      UserBooking(
        id: 'BK006',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: lang('engagement'),
        eventDate: now.subtract(const Duration(days: 10)),
        timeSlot: lang('full_day'),
        guestCount: 100,
        status: UserBookingStatus.cancelled,
        bookedOn: now.subtract(const Duration(days: 25)),
      ),
    ];
  }

  /// Navigate to booking details
  void _openBookingDetails(UserBooking booking) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookingDetailsScreen(booking: booking)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingStore.instance,
      builder: (context, _) {
        final allBookings = BookingStore.instance.bookings;

        final upcomingBookings = allBookings
            .where((b) => b.isUpcoming)
            .toList();

        final pastBookings = allBookings.where((b) => !b.isUpcoming).toList();

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppBar(
            title: Text(lang('my_bookings')),
            backgroundColor: AppColors.primary,
          ),
          body: SafeArea(
            child: Column(
              children: [
            
                // ── Tab Bar ──────────────────────
                _buildTabBar(),

                // ── Tab Content ──────────────────
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      // All bookings
                      _buildBookingList(allBookings, lang('no_bookings')),
                      // Upcoming bookings
                      _buildBookingList(
                        upcomingBookings,
                        lang('no_upcoming_bookings'),
                      ),
                      // Past bookings
                      _buildBookingList(pastBookings, lang('no_past_bookings')),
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

  /// Top bar with title and count
  Widget _buildTopBar() {
    final totalBookings = BookingStore.instance.bookings.length;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(lang('my_bookings'), style: AppTextStyles.sectionTitle),
          ),

          // Booking count badge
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
              '$totalBookings',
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

  /// Tab bar with 3 tabs
  Widget _buildTabBar() {
    return Container(
      color: AppColors.background,
      child: TabBar(
        controller: _tabController,
        labelColor: AppColors.primary,
        unselectedLabelColor: AppColors.textSecondary,
        indicatorColor: AppColors.primary,
        indicatorWeight: 3,
        labelStyle: AppTextStyles.body.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: AppTextStyles.body.copyWith(
          fontWeight: FontWeight.w400,
        ),
        tabs: [
          Tab(text: lang('all')),
          Tab(text: lang('upcoming')),
          Tab(text: lang('past')),
        ],
      ),
    );
  }

  /// List of booking cards
  Widget _buildBookingList(List<UserBooking> bookings, String emptyMessage) {
    if (bookings.isEmpty) {
      return EmptyBookings(
        message: emptyMessage,
        onCreateBooking: () {
          // Go to calendar tab
          MainShellState.of(context)?.switchTab(1);
        },
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      itemCount: bookings.length,
      itemBuilder: (context, index) {
        return BookingCard(
          booking: bookings[index],
          onTap: () => _openBookingDetails(bookings[index]),
        );
      },
    );
  }
}
