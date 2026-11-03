import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../localization/languages/lang.dart';
import '../../../models/booking_model.dart';
import '../../../widgets/calendar/month_selector.dart';
import '../../../widgets/calendar/calendar_grid.dart';
import '../../../widgets/calendar/status_legend.dart';
import '../../../widgets/calendar/date_detail_sheet.dart';

class AdminCalendarScreen extends StatefulWidget {
  const AdminCalendarScreen({super.key});

  @override
  State<AdminCalendarScreen> createState() =>
      _AdminCalendarScreenState();
}

class _AdminCalendarScreenState extends State<AdminCalendarScreen> {
  late int _year;
  late int _month;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _year = now.year;
    _month = now.month;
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

  Map<int, DateBookingInfo> _getBookings() {
    return BookingStore.instance.getBookingsForMonth(_year, _month);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.pagePadding,
                vertical: AppSpacing.md,
              ),
              color: AppColors.background,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      lang('availability_calendar'),
                      style: AppTextStyles.sectionTitle,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      final now = DateTime.now();
                      setState(() {
                        _year = now.year;
                        _month = now.month;
                        _selectedDate = now;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: AppRadius.smallBR,
                      ),
                      child: Text(
                        lang('today'),
                        style: AppTextStyles.secondaryText.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding:
                    const EdgeInsets.all(AppSpacing.pagePadding),
                child: Column(
                  children: [
                    MonthSelector(
                      year: _year,
                      month: _month,
                      onPrevious: () {
                        setState(() {
                          if (_month == 1) {
                            _month = 12;
                            _year--;
                          } else {
                            _month--;
                          }
                          _selectedDate = null;
                        });
                      },
                      onNext: () {
                        setState(() {
                          if (_month == 12) {
                            _month = 1;
                            _year++;
                          } else {
                            _month++;
                          }
                          _selectedDate = null;
                        });
                      },
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const StatusLegend(),
                    const SizedBox(height: AppSpacing.lg),
                    CalendarGrid(
                      year: _year,
                      month: _month,
                      bookings: _getBookings(),
                      selectedDate: _selectedDate,
                      onDateTap: (date) {
                        setState(() => _selectedDate = date);
                        final info = _getBookings()[date.day];
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => DateDetailSheet(
                            date: date,
                            bookingInfo: info,
                            onBookTap: () =>
                                Navigator.pop(context),
                          ),
                        );
                      },
                    ),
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
}