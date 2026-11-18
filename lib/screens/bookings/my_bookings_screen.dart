import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../services/booking_service.dart';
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
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _fetchBookings();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchBookings() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await BookingStore.instance.loadBookingsFromApi();
      if (!mounted) return;
      setState(() {
        _isLoading = false;
      });
    } on BookingApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  /// Navigate to booking details
  Future<void> _openBookingDetails(UserBooking booking) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookingDetailsScreen(booking: booking)),
    );
    // Refresh list on return
    _fetchBookings();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: BookingStore.instance,
      builder: (context, _) {
        final allBookings = BookingStore.instance.bookings;
        final upcomingBookings = allBookings.where((b) => b.isUpcoming).toList();
        final pastBookings = allBookings.where((b) => !b.isUpcoming).toList();

        return Scaffold(
          backgroundColor: AppColors.scaffoldBackground,
          appBar: AppBar(
            title: Text(lang('my_bookings')),
            backgroundColor: AppColors.primary,
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh_rounded),
                tooltip: 'Refresh',
                onPressed: _isLoading ? null : _fetchBookings,
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                // ── Tab Bar ──────────────────────
                _buildTabBar(),

                // ── Tab Content ──────────────────
                Expanded(
                  child: _isLoading && allBookings.isEmpty
                      ? _buildLoadingState()
                      : (_errorMessage != null && allBookings.isEmpty)
                          ? _buildErrorState()
                          : TabBarView(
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

  /// Loading spinner
  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircularProgressIndicator(color: AppColors.primary),
          SizedBox(height: AppSpacing.md),
          Text(
            'Loading bookings...',
            style: TextStyle(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  /// Error state with retry CTA
  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: AppColors.error,
              size: 54,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Could not load bookings',
              style: AppTextStyles.cardTitle,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              _errorMessage ?? 'Network or server error occurred.',
              style: AppTextStyles.caption.copyWith(color: AppColors.textSecondary),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            ElevatedButton.icon(
              onPressed: _fetchBookings,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// List of booking cards wrapped with RefreshIndicator
  Widget _buildBookingList(List<UserBooking> bookings, String emptyMessage) {
    if (bookings.isEmpty) {
      return RefreshIndicator(
        onRefresh: _fetchBookings,
        color: AppColors.primary,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.65,
            child: EmptyBookings(
              message: emptyMessage,
              onCreateBooking: () {
                // Go to calendar tab
                MainShellState.of(context)?.switchTab(1);
              },
            ),
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _fetchBookings,
      color: AppColors.primary,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(AppSpacing.pagePadding),
        itemCount: bookings.length,
        itemBuilder: (context, index) {
          return BookingCard(
            booking: bookings[index],
            onTap: () => _openBookingDetails(bookings[index]),
          );
        },
      ),
    );
  }
}
