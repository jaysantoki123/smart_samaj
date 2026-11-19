import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_theme.dart';
import '../../localization/languages/lang.dart';
import '../../models/booking_model.dart';
import '../../utils/calendar_helper.dart';
import '../../widgets/bookings/form_field_wrapper.dart';
import '../../widgets/bookings/event_type_selector.dart';
import '../../screens/bookings/payment_screen.dart';
import '../../services/booking_service.dart';
import '../../services/auth_service.dart';
import '../../models/booking_api_models.dart';
import '../calendar/calendar_screen.dart';
import '../main_shell.dart';

class BookingFormScreen extends StatefulWidget {
  /// Optional pre-selected date from calendar
  final DateTime? preSelectedDate;

  const BookingFormScreen({super.key, this.preSelectedDate});

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  // ── Form Key ───────────────────────────────
  final _formKey = GlobalKey<FormState>();

  // ── Controllers ────────────────────────────
  final _nameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _guestsController = TextEditingController();
  final _noteController = TextEditingController();

  // ── State ──────────────────────────────────
  BookingEventType? _selectedEventType;
  BookingHallSection? _selectedSection;

  List<BookingEventType> _eventTypes = [];
  List<BookingHallSection> _sections = [];

  BookingPreview? _bookingPreview;

  bool _isLoadingOptions = true;
  String? _optionsError;

  final int _hallId = 1;
  DateTime? _fromDate;
  DateTime? _toDate;
  bool _isDateRange = false; // false = single day, true = date range
  String? _selectedTimeSlot;
  bool _isAC = true; // AC preference within the section
  PaymentOption _selectedPaymentOption =
      PaymentOption.half; // 50% advance default
  bool _isLoading = false;
  bool _showReview = false;

  // ── Errors ─────────────────────────────────
  String? _eventTypeError;
  String? _fromDateError;
  String? _toDateError;
  String? _timeSlotError;
  String? _hallPartError;

  // ── Time Slot Options ──────────────────────
  List<Map<String, dynamic>> get _timeSlots => [
    {
      'key': 'morning',
      'icon': Icons.wb_sunny_rounded,
      'label': lang('morning'),
      'time': '8:00 AM - 2:00 PM',
    },
    {
      'key': 'evening',
      'icon': Icons.nights_stay_rounded,
      'label': lang('evening'),
      'time': '4:00 PM - 10:00 PM',
    },
    {
      'key': 'full_day',
      'icon': Icons.calendar_today_rounded,
      'label': lang('full_day'),
      'time': '8:00 AM - 10:00 PM',
    },
  ];

  @override
  void initState() {
    super.initState();

    _fromDate = widget.preSelectedDate;

    final user = AuthService.instance.currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _mobileController.text = user.mobileNumber
          .replaceAll('+91', '')
          .replaceAll(' ', '')
          .trim();
    }

    _loadBookingOptions();
  }

  Future<void> _loadBookingOptions() async {
    try {
      final results = await Future.wait([
        BookingApiService.instance.fetchEventTypes(),
        BookingApiService.instance.fetchHallSections(_hallId),
      ]);

      if (!mounted) return;

      setState(() {
        _eventTypes = results[0] as List<BookingEventType>;
        _sections = results[1] as List<BookingHallSection>;
        _isLoadingOptions = false;
        _optionsError = null;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isLoadingOptions = false;
        _optionsError = error.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _mobileController.dispose();
    _guestsController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // ── Invalidate Stale Preview on any input change ──
  void _invalidatePreview() {
    if (_bookingPreview != null) {
      _bookingPreview = null;
    }
  }

  // ── Validate All Fields ────────────────────
  bool _validateAll() {
    bool isValid = true;

    // Form field validation
    if (!(_formKey.currentState?.validate() ?? false)) {
      isValid = false;
    }

    // Event type
    if (_selectedEventType == null) {
      setState(() => _eventTypeError = lang('field_required'));
      isValid = false;
    } else {
      setState(() => _eventTypeError = null);
    }

    // Hall section
    if (_selectedSection == null) {
      setState(() => _hallPartError = lang('field_required'));
      isValid = false;
    } else {
      setState(() => _hallPartError = null);
    }

    final today = DateTime(
      DateTime.now().year,
      DateTime.now().month,
      DateTime.now().day,
    );

    // From date
    if (_fromDate == null) {
      setState(() => _fromDateError = lang('field_required'));
      isValid = false;
    } else if (_fromDate!.isBefore(today)) {
      setState(() => _fromDateError = lang('select_future_date'));
      isValid = false;
    } else {
      setState(() => _fromDateError = null);
    }

    // To date (only if date range mode)
    if (_isDateRange) {
      if (_toDate == null) {
        setState(() => _toDateError = lang('field_required'));
        isValid = false;
      } else if (_fromDate != null && _toDate!.isBefore(_fromDate!)) {
        setState(() => _toDateError = lang('error_to_before_from'));
        isValid = false;
      } else {
        setState(() => _toDateError = null);
      }
    } else {
      setState(() => _toDateError = null);
    }

    // Time slot
    if (_selectedTimeSlot == null) {
      setState(() => _timeSlotError = lang('field_required'));
      isValid = false;
    } else {
      setState(() => _timeSlotError = null);
    }

    return isValid;
  }

  // ── Go Back To Form ────────────────────────
  void _editForm() {
    setState(() => _showReview = false);
  }

  // ── Calculate Total Hall Price ───────────────
  double get _calculatedTotalPrice {
    return _bookingPreview?.totalAmount ?? 0.0;
  }

  double get _calculatedAdvancePrice {
    return _bookingPreview?.advanceAmount ?? (_calculatedTotalPrice * 0.5);
  }

  String _formatDateForApi(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  // ── Review booking action: validates & checks backend preview ──
  Future<void> _showReviewSheet() async {
    if (!_validateAll()) return;
    if (_isLoading) return;

    setState(() => _isLoading = true);

    try {
      final startDateStr = _formatDateForApi(_fromDate!);
      final endDateStr = _formatDateForApi(
        _isDateRange ? _toDate! : _fromDate!,
      );

      final preview = await BookingApiService.instance.previewBooking(
        hallId: _hallId,
        sectionId: _selectedSection!.id,
        bookingDate: startDateStr,
        endDate: endDateStr,
        timeSlot: _selectedTimeSlot!,
      );

      if (!mounted) return;

      if (!preview.isAvailable) {
        setState(() {
          _isLoading = false;
          _bookingPreview = null;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lang('date_not_available')),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      setState(() {
        _bookingPreview = preview;
        _isLoading = false;
        _showReview = true;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  // ── Final booking submission: persists to MySQL & navigates to payment ──
  Future<void> _submitBooking() async {
    if (_isLoading) return;

    if (_selectedSection == null ||
        _selectedEventType == null ||
        _fromDate == null ||
        _selectedTimeSlot == null ||
        _bookingPreview == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lang('field_required')),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final startDateStr = _formatDateForApi(_fromDate!);
      final endDateStr = _formatDateForApi(
        _isDateRange ? _toDate! : _fromDate!,
      );

      final result = await BookingApiService.instance.createBooking(
        hallId: _hallId,
        sectionId: _selectedSection!.id,
        eventTypeId: _selectedEventType!.id,
        bookingDate: startDateStr,
        endDate: endDateStr,
        eventName: _selectedEventType!.name,
        guestCount: int.parse(_guestsController.text.trim()),
        timeSlot: _selectedTimeSlot!,
        isAC: _selectedSection!.hasAC && _isAC,
        paymentOption: _selectedPaymentOption == PaymentOption.half
            ? 'half'
            : 'full',
        specialNote: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
      );

      if (!mounted) return;

      final bookingId = result['id'].toString();
      final totalAmt =
          double.tryParse(result['total_amount']?.toString() ?? '') ??
          _bookingPreview!.totalAmount;

      final newBooking = UserBooking(
        id: bookingId,
        userName: _nameController.text.trim(),
        mobileNumber: '+91 ${_mobileController.text.trim()}',
        eventType: _selectedEventType!.name,
        eventDate: _fromDate!,
        endDate: _isDateRange ? _toDate : null,
        timeSlot: _getTimeSlotLabel(_selectedTimeSlot!),
        hallPart: _selectedSection!.name,
        isAC: _selectedSection!.hasAC && _isAC,
        guestCount: int.parse(_guestsController.text.trim()),
        status: UserBookingStatus.pending,
        bookedOn: DateTime.now(),
        note: _noteController.text.trim().isEmpty
            ? null
            : _noteController.text.trim(),
        totalAmount: totalAmt,
        paidAmount: 0.0,
        paymentOption: _selectedPaymentOption,
        paymentStage: PaymentStage.unpaid,
      );

      // Keep reactive store updated
      BookingStore.instance.addBooking(newBooking);

      setState(() => _isLoading = false);

      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => PaymentScreen(booking: newBooking)),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // ── Date Picker ────────────────────────────
  Future<DateTime?> _openDatePicker(
    DateTime? initial, {
    DateTime? firstDate,
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial ?? (firstDate ?? now).add(const Duration(days: 1)),
      firstDate: firstDate ?? now,
      lastDate: now.add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: AppColors.textOnPrimary,
              surface: AppColors.background,
              onSurface: AppColors.textPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    return picked;
  }

  Future<void> _pickFromDate() async {
    final picked = await _openDatePicker(_fromDate);
    if (picked != null) {
      setState(() {
        _fromDate = picked;
        _fromDateError = null;
        _invalidatePreview();
        // If toDate is now before fromDate, clear it
        if (_toDate != null && _toDate!.isBefore(picked)) {
          _toDate = null;
        }
      });
    }
  }

  Future<void> _pickToDate() async {
    final picked = await _openDatePicker(
      _toDate,
      firstDate: _fromDate ?? DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _toDate = picked;
        _toDateError = null;
        _invalidatePreview();
      });
    }
  }

  // ── Get time slot label ────────────────────
  String _getTimeSlotLabel(String key) {
    final slot = _timeSlots.firstWhere(
      (s) => s['key'] == key,
      orElse: () => _timeSlots.first,
    );
    return '${slot['label']} (${slot['time']})';
  }

  void _handleBack() {
    if (_showReview) {
      setState(() => _showReview = false);
      return;
    }

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      final mainShell = MainShellState.of(context);
      if (mainShell != null) {
        mainShell.switchTab(0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (_showReview) {
          setState(() => _showReview = false);
          return false;
        }
        if (!Navigator.canPop(context)) {
          final mainShell = MainShellState.of(context);
          if (mainShell != null && mainShell.currentIndex != 0) {
            mainShell.switchTab(0);
            return false;
          }
        }
        return true;
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          title: Text(lang('book_community_hall')),
          leading: IconButton(
            onPressed: _handleBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
        ),
        body: _showReview ? _buildReviewView() : _buildFormView(),
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// FORM VIEW
  /// ─────────────────────────────────────────
  Widget _buildFormView() {
    return Column(
      children: [
        // ── Progress Indicator ────────────────
        _buildProgress(1, 2),

        // ── Scrollable Form ──────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Subtitle
                  Text(
                    lang('fill_details'),
                    style: AppTextStyles.secondaryText,
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 1. Name ────────────────
                  FormFieldWrapper(
                    label: lang('your_name'),
                    icon: Icons.person_rounded,
                    child: TextFormField(
                      controller: _nameController,
                      textCapitalization: TextCapitalization.words,
                      style: AppTextStyles.body,
                      decoration: InputDecoration(hintText: lang('enter_name')),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return lang('field_required');
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 2. Mobile ──────────────
                  FormFieldWrapper(
                    label: lang('your_mobile'),
                    icon: Icons.phone_android_rounded,
                    child: TextFormField(
                      controller: _mobileController,
                      keyboardType: TextInputType.phone,
                      maxLength: 10,
                      style: AppTextStyles.body.copyWith(letterSpacing: 1.5),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: lang('enter_mobile'),
                        counterText: '',
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(
                            left: AppSpacing.lg,
                            right: AppSpacing.sm,
                          ),
                          child: Text(
                            '+91 ',
                            style: AppTextStyles.body.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ),
                        prefixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return lang('field_required');
                        }
                        if (val.trim().length != 10) {
                          return lang('error_invalid_mobile');
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 3. Event Type ──────────
                  FormFieldWrapper(
                    label: lang('select_event'),
                    icon: Icons.celebration_rounded,
                    child: EventTypeSelector(
                      eventTypes: _eventTypes,
                      selectedType: _selectedEventType,
                      error: _eventTypeError,
                      onSelected: (event) {
                        setState(() {
                          _selectedEventType = event;
                          _eventTypeError = null;
                          _invalidatePreview();
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 4. Hall Section ────────
                  FormFieldWrapper(
                    label: lang('select_hall_section'),
                    icon: Icons.meeting_room_rounded,
                    child: _buildHallSection(),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 5. Date Picker ─────────
                  FormFieldWrapper(
                    label: lang('select_date_for_event'),
                    icon: Icons.calendar_month_rounded,
                    child: _buildDateSection(),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 6. Time Slot ───────────
                  FormFieldWrapper(
                    label: lang('select_time_slot'),
                    icon: Icons.access_time_rounded,
                    child: _buildTimeSlotSelector(),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 7. Guests ──────────────
                  FormFieldWrapper(
                    label: lang('how_many_guests'),
                    icon: Icons.people_rounded,
                    helperText: '${lang('min_guests')} | ${lang('max_guests')}',
                    child: TextFormField(
                      controller: _guestsController,
                      keyboardType: TextInputType.number,
                      maxLength: 3,
                      style: AppTextStyles.body.copyWith(letterSpacing: 1.5),
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        hintText: lang('enter_guests'),
                        counterText: '',
                        suffixIcon: Padding(
                          padding: const EdgeInsets.only(right: AppSpacing.lg),
                          child: Text(
                            lang('persons'),
                            style: AppTextStyles.secondaryText,
                          ),
                        ),
                        suffixIconConstraints: const BoxConstraints(
                          minWidth: 0,
                          minHeight: 0,
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return lang('field_required');
                        }
                        final num = int.tryParse(val.trim());
                        if (num == null || num < 10 || num > 500) {
                          return lang('error_invalid_guests');
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xl),

                  // ── 8. Note (Optional) ─────
                  FormFieldWrapper(
                    label: lang('any_special_note'),
                    icon: Icons.notes_rounded,
                    isRequired: false,
                    child: TextFormField(
                      controller: _noteController,
                      maxLines: 3,
                      maxLength: 200,
                      style: AppTextStyles.body,
                      decoration: InputDecoration(
                        hintText: lang('enter_note'),
                        alignLabelWithHint: true,
                      ),
                    ),
                  ),

                  const SizedBox(height: AppSpacing.xxxl),
                ],
              ),
            ),
          ),
        ),

        // ── Bottom Button ────────────────────
        _buildBottomButton(
          label: lang('review_booking'),
          icon: Icons.visibility_rounded,
          onTap: _showReviewSheet,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// Hall Section Selector
  /// ─────────────────────────────────────────
  Widget _buildHallSection() {
    if (_isLoadingOptions) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_optionsError != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _optionsError!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),
          TextButton.icon(
            onPressed: () {
              setState(() {
                _isLoadingOptions = true;
                _optionsError = null;
              });
              _loadBookingOptions();
            },
            icon: const Icon(Icons.refresh),
            label: Text(lang('retry')),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ..._sections.map((section) {
          final isSelected = _selectedSection?.id == section.id;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSection = section;
                  _hallPartError = null;
                  _isAC = section.hasAC;
                  _invalidatePreview();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.background,
                  borderRadius: AppRadius.mediumBR,
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                    const SizedBox(width: AppSpacing.md),

                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: AppRadius.smallBR,
                      ),
                      child: const Icon(
                        Icons.meeting_room_rounded,
                        color: AppColors.primary,
                      ),
                    ),

                    const SizedBox(width: AppSpacing.md),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.name,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${lang('capacity')}: '
                            '${section.capacity} ${lang('persons')}',
                            style: AppTextStyles.caption,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            section.hasAC
                                ? lang('with_ac')
                                : lang('without_ac'),
                            style: AppTextStyles.caption.copyWith(
                              color: section.hasAC
                                  ? AppColors.info
                                  : AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₹${section.pricePerDay.toStringAsFixed(0)} / day',
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),

        if (_sections.isEmpty)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(lang('no_data'), style: AppTextStyles.caption),
          ),

        if (_hallPartError != null)
          Text(
            _hallPartError!,
            style: AppTextStyles.caption.copyWith(color: AppColors.error),
          ),

        if (_selectedSection != null && _selectedSection!.hasAC) ...[
          const SizedBox(height: AppSpacing.md),
          Text(lang('ac_preference'), style: AppTextStyles.caption),
          const SizedBox(height: AppSpacing.sm),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppRadius.mediumBR,
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                _buildACTab(
                  label: lang('with_ac'),
                  icon: Icons.ac_unit_rounded,
                  isSelected: _isAC,
                  onTap: () {
                    setState(() {
                      _isAC = true;
                      _invalidatePreview();
                    });
                  },
                ),
                _buildACTab(
                  label: lang('without_ac'),
                  icon: Icons.air_rounded,
                  isSelected: !_isAC,
                  onTap: () {
                    setState(() {
                      _isAC = false;
                      _invalidatePreview();
                    });
                  },
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  /// AC / Non-AC toggle tab
  Widget _buildACTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 2,
            horizontal: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: AppRadius.mediumBR,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected
                      ? AppColors.textOnPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Date Section (toggle + pickers)
  /// ─────────────────────────────────────────
  Widget _buildDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ── Booking Type Toggle ───────────────
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadius.mediumBR,
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              _buildToggleTab(
                label: lang('single_day'),
                icon: Icons.calendar_today_rounded,
                isSelected: !_isDateRange,
                onTap: () {
                  setState(() {
                    _isDateRange = false;
                    _toDate = null;
                    _toDateError = null;
                    _invalidatePreview();
                  });
                },
              ),
              _buildToggleTab(
                label: lang('date_range'),
                icon: Icons.date_range_rounded,
                isSelected: _isDateRange,
                onTap: () {
                  setState(() {
                    _isDateRange = true;
                    _invalidatePreview();
                  });
                },
              ),
            ],
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Quick Availability Calendar Link ──
        GestureDetector(
          onTap: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const CalendarScreen()));
          },
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: AppRadius.smallBR,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.event_available_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    lang('view_availability'),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.primary,
                  size: 12,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: AppSpacing.md),

        // ── Date Picker(s) ────────────────────
        if (!_isDateRange) ...[
          _buildSingleDateTile(
            date: _fromDate,
            hint: lang('select_date'),
            error: _fromDateError,
            onTap: _pickFromDate,
          ),
        ] else ...[
          // From Date
          _buildSingleDateTile(
            date: _fromDate,
            hint: lang('select_from_date'),
            error: _fromDateError,
            onTap: _pickFromDate,
            label: lang('from_date'),
          ),
          const SizedBox(height: AppSpacing.md),
          // To Date
          _buildSingleDateTile(
            date: _toDate,
            hint: lang('select_to_date'),
            error: _toDateError,
            onTap: _pickToDate,
            label: lang('to_date'),
          ),
          // Duration chip
          if (_fromDate != null && _toDate != null) ...[
            const SizedBox(height: AppSpacing.sm),
            _buildDurationChip(),
          ],
        ],
      ],
    );
  }

  /// Single toggle tab button
  Widget _buildToggleTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(
            vertical: AppSpacing.sm + 2,
            horizontal: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : Colors.transparent,
            borderRadius: AppRadius.mediumBR,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: isSelected
                    ? AppColors.textOnPrimary
                    : AppColors.textSecondary,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: AppTextStyles.caption.copyWith(
                  color: isSelected
                      ? AppColors.textOnPrimary
                      : AppColors.textSecondary,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// A single date picker tile
  Widget _buildSingleDateTile({
    required DateTime? date,
    required String hint,
    required String? error,
    required VoidCallback onTap,
    String? label,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        GestureDetector(
          onTap: onTap,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: AppRadius.mediumBR,
              border: Border.all(
                color: error != null
                    ? AppColors.error
                    : date != null
                    ? AppColors.primary
                    : AppColors.border,
                width: date != null ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.event_rounded,
                  color: date != null
                      ? AppColors.primary
                      : AppColors.textSecondary,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: date != null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${date.day.toString().padLeft(2, '0')}/'
                              '${date.month.toString().padLeft(2, '0')}/'
                              '${date.year}',
                              style: AppTextStyles.cardTitle.copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${CalendarHelper.getMonthName(date.month)} ${date.year}',
                              style: AppTextStyles.caption,
                            ),
                          ],
                        )
                      : Text(
                          hint,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                ),
                const Icon(
                  Icons.arrow_drop_down_rounded,
                  color: AppColors.textSecondary,
                  size: 28,
                ),
              ],
            ),
          ),
        ),
        if (error != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: Text(
              error,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }

  /// Duration info chip shown below the two date pickers
  Widget _buildDurationChip() {
    final days = _toDate!.difference(_fromDate!).inDays + 1;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.08),
        borderRadius: AppRadius.smallBR,
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSpacing.xs),
          Text(
            '$days ${lang('days_selected')}',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Time Slot Selector
  /// ─────────────────────────────────────────
  Widget _buildTimeSlotSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...(_timeSlots.map((slot) {
          final key = slot['key'] as String;
          final icon = slot['icon'] as IconData;
          final label = slot['label'] as String;
          final time = slot['time'] as String;
          final isSelected = _selectedTimeSlot == key;

          return Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedTimeSlot = key;
                  _timeSlotError = null;
                  _invalidatePreview();
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.primary.withValues(alpha: 0.08)
                      : AppColors.background,
                  borderRadius: AppRadius.mediumBR,
                  border: Border.all(
                    color: isSelected
                        ? AppColors.primary
                        : _timeSlotError != null
                        ? AppColors.error
                        : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    // Radio circle
                    Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: 2,
                        ),
                        color: isSelected
                            ? AppColors.primary
                            : Colors.transparent,
                      ),
                      child: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              size: 14,
                              color: AppColors.textOnPrimary,
                            )
                          : null,
                    ),

                    const SizedBox(width: AppSpacing.md),

                    // Icon
                    Icon(
                      icon,
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textSecondary,
                      size: 24,
                    ),

                    const SizedBox(width: AppSpacing.md),

                    // Label + time
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            label,
                            style: AppTextStyles.body.copyWith(
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w400,
                              color: isSelected
                                  ? AppColors.primary
                                  : AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(time, style: AppTextStyles.caption),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        })),

        // Error
        if (_timeSlotError != null) ...[
          Padding(
            padding: const EdgeInsets.only(left: AppSpacing.sm),
            child: Text(
              _timeSlotError!,
              style: AppTextStyles.caption.copyWith(color: AppColors.error),
            ),
          ),
        ],
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// REVIEW VIEW
  /// ─────────────────────────────────────────
  Widget _buildReviewView() {
    return Column(
      children: [
        // ── Progress ─────────────────────────
        _buildProgress(2, 2),

        // ── Scrollable Review ────────────────
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.pagePadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        lang('review_details'),
                        style: AppTextStyles.secondaryText,
                      ),
                    ),
                    // Edit button
                    GestureDetector(
                      onTap: _editForm,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: AppRadius.smallBR,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.edit_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Text(
                              lang('edit'),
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

                const SizedBox(height: AppSpacing.xl),

                // ── Review Card ──────────────
                _buildReviewCard(),

                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        ),

        // ── Proceed to Payment Button ──────────
        _buildBottomButton(
          label: lang('proceed_to_payment'),
          icon: Icons.arrow_forward_rounded,
          onTap: _submitBooking,
          isLoading: _isLoading,
        ),
      ],
    );
  }

  // ── Helper: format a date ─────────────────
  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/'
      '${d.year}';

  /// Review card with all details
  Widget _buildReviewCard() {
    final fromStr = _formatDate(_fromDate!);
    final dateStr = _isDateRange && _toDate != null
        ? '$fromStr → ${_formatDate(_toDate!)}'
        : fromStr;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: AppRadius.cardBR,
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.card),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.fact_check_rounded,
                  color: AppColors.primary,
                  size: 24,
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  lang('booking_details'),
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.primary,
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
                _reviewRow(
                  Icons.person_rounded,
                  lang('name'),
                  _nameController.text.trim(),
                ),
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.phone_rounded,
                  lang('mobile_number'),
                  '+91 ${_mobileController.text.trim()}',
                ),
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.celebration_rounded,
                  lang('event_type'),
                  _selectedEventType!.name,
                ),
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.meeting_room_rounded,
                  lang('hall_section'),
                  _selectedSection!.hasAC
                      ? '${_selectedSection!.name} · ${_isAC ? lang('with_ac') : lang('without_ac')}'
                      : '${_selectedSection!.name} · ${lang('without_ac')}',
                ),
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.calendar_month_rounded,
                  _isDateRange ? lang('date_range') : lang('event_date'),
                  dateStr,
                ),
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.access_time_rounded,
                  lang('time_slot'),
                  _getTimeSlotLabel(_selectedTimeSlot!),
                ),
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.people_rounded,
                  lang('guests'),
                  '${_guestsController.text.trim()} ${lang('persons')}',
                ),
                if (_noteController.text.trim().isNotEmpty) ...[
                  const Divider(height: AppSpacing.xl),
                  _reviewRow(
                    Icons.notes_rounded,
                    lang('note'),
                    _noteController.text.trim(),
                  ),
                ],
                const Divider(height: AppSpacing.xl),
                _reviewRow(
                  Icons.payments_rounded,
                  lang('total_amount'),
                  '₹${_calculatedTotalPrice.toStringAsFixed(0)}',
                ),

                _reviewRow(
                  Icons.account_balance_wallet_rounded,
                  'Advance amount',
                  '₹${_calculatedAdvancePrice.toStringAsFixed(0)}',
                ),
                const Divider(height: AppSpacing.xl),

                const SizedBox(height: AppSpacing.lg),
                const Divider(),
                const SizedBox(height: AppSpacing.md),

                // Payment Method Selector
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    lang('select_payment_option'),
                    style: AppTextStyles.cardTitle.copyWith(fontSize: 16),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),

                // 50% Half Payment Card
                InkWell(
                  onTap: () {
                    setState(() => _selectedPaymentOption = PaymentOption.half);
                  },
                  borderRadius: AppRadius.smallBR,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: _selectedPaymentOption == PaymentOption.half
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : AppColors.surface,
                      borderRadius: AppRadius.smallBR,
                      border: Border.all(
                        color: _selectedPaymentOption == PaymentOption.half
                            ? AppColors.primary
                            : AppColors.border,
                        width: _selectedPaymentOption == PaymentOption.half
                            ? 2
                            : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Radio<PaymentOption>(
                          value: PaymentOption.half,
                          groupValue: _selectedPaymentOption,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedPaymentOption = val);
                            }
                          },
                          activeColor: AppColors.primary,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    lang('pay_first_half'),
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Text(
                                    '₹${_calculatedAdvancePrice.toStringAsFixed(0)}',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lang('first_half_desc'),
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: AppSpacing.sm),

                // 100% Full Payment Card
                InkWell(
                  onTap: () {
                    setState(() => _selectedPaymentOption = PaymentOption.full);
                  },
                  borderRadius: AppRadius.smallBR,
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: _selectedPaymentOption == PaymentOption.full
                          ? AppColors.primary.withValues(alpha: 0.08)
                          : AppColors.surface,
                      borderRadius: AppRadius.smallBR,
                      border: Border.all(
                        color: _selectedPaymentOption == PaymentOption.full
                            ? AppColors.primary
                            : AppColors.border,
                        width: _selectedPaymentOption == PaymentOption.full
                            ? 2
                            : 1,
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Radio<PaymentOption>(
                          value: PaymentOption.full,
                          groupValue: _selectedPaymentOption,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() => _selectedPaymentOption = val);
                            }
                          },
                          activeColor: AppColors.primary,
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    lang('pay_full'),
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  Text(
                                    '₹${_calculatedTotalPrice.toStringAsFixed(0)}',
                                    style: AppTextStyles.body.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                lang('full_pay_desc'),
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Single review row
  Widget _reviewRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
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
                style: AppTextStyles.body.copyWith(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// ─────────────────────────────────────────
  /// Progress Indicator
  /// ─────────────────────────────────────────
  Widget _buildProgress(int current, int total) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.pagePadding,
        vertical: AppSpacing.md,
      ),
      color: AppColors.background,
      child: Column(
        children: [
          // Step text
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${lang('step')} $current ${lang('of')} $total',
                style: AppTextStyles.secondaryText.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppSpacing.sm),

          // Progress bar
          Row(
            children: List.generate(total, (index) {
              final isActive = index < current;
              return Expanded(
                child: Container(
                  height: 4,
                  margin: EdgeInsets.only(
                    right: index < total - 1 ? AppSpacing.xs : 0,
                  ),
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.primary : AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  /// ─────────────────────────────────────────
  /// Bottom Action Button
  /// ─────────────────────────────────────────
  Widget _buildBottomButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    bool isLoading = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.pagePadding),
      decoration: BoxDecoration(
        color: AppColors.background,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSize.buttonHeight,
          child: ElevatedButton(
            onPressed: isLoading ? null : onTap,
            child: isLoading
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.textOnPrimary,
                      ),
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(icon, size: 22),
                      const SizedBox(width: AppSpacing.md),
                      Text(label, style: AppTextStyles.buttonText),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
