import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../widgets/calendar/month_selector.dart';
import '../../widgets/calendar/calendar_grid.dart';
import '../../widgets/calendar/status_legend.dart';
import '../../widgets/calendar/date_detail_sheet.dart';
import '../../screens/bookings/booking_form_screen.dart';



class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late int _currentYear;
  late int _currentMonth;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _currentYear = now.year;
    _currentMonth = now.month;
    BookingStore.instance.addListener(_onBookingsChanged);
  }

  void _onBookingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    BookingStore.instance.removeListener(_onBookingsChanged);
    super.dispose();
  }

  // ── Navigate months ────────────────────────
  void _previousMonth() {
    setState(() {
      if (_currentMonth == 1) {
        _currentMonth = 12;
        _currentYear--;
      } else {
        _currentMonth--;
      }
      _selectedDate = null;
    });
  }

  void _nextMonth() {
    setState(() {
      if (_currentMonth == 12) {
        _currentMonth = 1;
        _currentYear++;
      } else {
        _currentMonth++;
      }
      _selectedDate = null;
    });
  }

  // ── Go to today ────────────────────────────
  void _goToToday() {
    final now = DateTime.now();
    setState(() {
      _currentYear = now.year;
      _currentMonth = now.month;
      _selectedDate = now;
    });
  }

  // ── Handle date tap ────────────────────────
  void _onDateTapped(DateTime date) {
    setState(() => _selectedDate = date);

    // Show bottom sheet with details
    _showDateDetails(date);
  }

  // ── Show date detail bottom sheet ──────────
  void _showDateDetails(DateTime date) {
    final bookings = _getMonthlyBookings();
    final bookingInfo = bookings[date.day];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DateDetailSheet(
        date: date,
        bookingInfo: bookingInfo,
        onBookTap: () {
          // Step 1: Close the bottom sheet
          Navigator.pop(context);

          // Step 2: Open booking form with selected date
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => BookingFormScreen(
                preSelectedDate: date,
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Get monthly bookings from store ───────
  Map<int, DateBookingInfo> _getMonthlyBookings() {
    return BookingStore.instance.getBookingsForMonth(_currentYear, _currentMonth);
  }

  @override
  Widget build(BuildContext context) {
    final bookings = _getMonthlyBookings();

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // ── Top Bar ──────────────────────
            _buildTopBar(),

            // ── Scrollable Content ───────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(
                  AppSpacing.pagePadding,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── Month Selector ───────
                    MonthSelector(
                      year: _currentYear,
                      month: _currentMonth,
                      onPrevious: _previousMonth,
                      onNext: _nextMonth,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // ── Status Legend ─────────
                    const StatusLegend(),

                    const SizedBox(height: AppSpacing.lg),

                    // ── Calendar Grid ────────
                    CalendarGrid(
                      year: _currentYear,
                      month: _currentMonth,
                      bookings: bookings,
                      selectedDate: _selectedDate,
                      onDateTap: _onDateTapped,
                    ),

                    const SizedBox(height: AppSpacing.lg),

                    // ── Hint Text ────────────
                    _buildHintText(),

                    const SizedBox(height: AppSpacing.lg),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.md,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Title
          Expanded(
            child: Text(
              lang('availability_calendar'),
              style: AppTextStyles.sectionTitle,
            ),
          ),

          // Today button
          GestureDetector(
            onTap: _goToToday,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: AppRadius.smallBR,
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.today_rounded,
                    color: AppColors.primary,
                    size: 18,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    lang('today'),
                    style: AppTextStyles.secondaryText.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Hint text below calendar
  Widget _buildHintText() {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.info.withOpacity(0.06),
        borderRadius: AppRadius.smallBR,
        border: Border.all(
          color: AppColors.info.withOpacity(0.15),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.touch_app_rounded,
            color: AppColors.info,
            size: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              lang('tap_date_hint'),
              style: AppTextStyles.secondaryText.copyWith(
                color: AppColors.info,
              ),
            ),
          ),
        ],
      ),
    );
  }
}