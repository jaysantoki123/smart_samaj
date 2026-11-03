import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../localization/languages/lang.dart';

/// Status of a calendar date
enum BookingStatus { available, booked, pending }

/// Status of a user's booking request
enum UserBookingStatus { pending, approved, rejected, cancelled, completed }

/// Payment option selected by user (50% half payment or 100% full payment)
enum PaymentOption { half, full }

/// Current payment progress stage
enum PaymentStage { unpaid, firstHalfPaid, fullyPaid }

/// Admin payment verification status
enum PaymentVerificationStatus { none, pending, verified, rejected }

/// Simple model for calendar date info
class DateBookingInfo {
  final DateTime date;
  final BookingStatus status;
  final String? bookedBy;
  final String? eventType;
  final String? timeSlot;
  final String? contactNumber;

  const DateBookingInfo({
    required this.date,
    required this.status,
    this.bookedBy,
    this.eventType,
    this.timeSlot,
    this.contactNumber,
  });

  Color get statusColor {
    switch (status) {
      case BookingStatus.available:
        return AppColors.available;
      case BookingStatus.booked:
        return AppColors.booked;
      case BookingStatus.pending:
        return AppColors.pending;
    }
  }

  IconData get statusIcon {
    switch (status) {
      case BookingStatus.available:
        return Icons.event_available_rounded;
      case BookingStatus.booked:
        return Icons.event_busy_rounded;
      case BookingStatus.pending:
        return Icons.pending_actions_rounded;
    }
  }
}

/// Model for user's own booking with full payment support
class UserBooking {
  final String id;
  final String userName;
  final String mobileNumber;
  final String eventType;
  final DateTime eventDate;
  final DateTime? endDate;
  final String timeSlot;
  final String hallPart;
  final bool isAC;
  final int guestCount;
  final UserBookingStatus status;
  final DateTime bookedOn;
  final String? note;

  // ── Payment Details ────────────────────────
  final double totalAmount;
  final double paidAmount;
  final PaymentOption paymentOption;
  final PaymentStage paymentStage;
  
  // 1st Half Payment Details
  final String? firstHalfTxnId;
  final DateTime? firstHalfPaidAt;
  final PaymentVerificationStatus firstHalfStatus;

  // 2nd Half Payment Details
  final String? secondHalfTxnId;
  final DateTime? secondHalfPaidAt;
  final PaymentVerificationStatus secondHalfStatus;

  const UserBooking({
    required this.id,
    required this.userName,
    required this.mobileNumber,
    required this.eventType,
    required this.eventDate,
    this.endDate,
    required this.timeSlot,
    this.hallPart = 'Part A (Main Hall)',
    this.isAC = true,
    required this.guestCount,
    required this.status,
    required this.bookedOn,
    this.note,
    this.totalAmount = 10000.0,
    this.paidAmount = 0.0,
    this.paymentOption = PaymentOption.half,
    this.paymentStage = PaymentStage.unpaid,
    this.firstHalfTxnId,
    this.firstHalfPaidAt,
    this.firstHalfStatus = PaymentVerificationStatus.none,
    this.secondHalfTxnId,
    this.secondHalfPaidAt,
    this.secondHalfStatus = PaymentVerificationStatus.none,
  });

  /// Calculate remaining unpaid balance
  double get remainingAmount => (totalAmount - paidAmount).clamp(0.0, totalAmount);

  /// Check if second half payment is currently due/eligible
  bool get canPaySecondHalf {
    return (paymentOption == PaymentOption.half || paymentStage == PaymentStage.firstHalfPaid) &&
        paymentStage != PaymentStage.fullyPaid &&
        remainingAmount > 0 &&
        status != UserBookingStatus.cancelled &&
        status != UserBookingStatus.rejected;
  }

  /// Get color for booking status
  Color get statusColor {
    switch (status) {
      case UserBookingStatus.pending:
        return AppColors.pending;
      case UserBookingStatus.approved:
        return AppColors.available;
      case UserBookingStatus.rejected:
        return AppColors.error;
      case UserBookingStatus.cancelled:
        return AppColors.textSecondary;
      case UserBookingStatus.completed:
        return AppColors.info;
    }
  }

  /// Get icon for booking status
  IconData get statusIcon {
    switch (status) {
      case UserBookingStatus.pending:
        return Icons.hourglass_top_rounded;
      case UserBookingStatus.approved:
        return Icons.check_circle_rounded;
      case UserBookingStatus.rejected:
        return Icons.cancel_rounded;
      case UserBookingStatus.cancelled:
        return Icons.block_rounded;
      case UserBookingStatus.completed:
        return Icons.task_alt_rounded;
    }
  }

  /// Get localized status label
  String get statusLabel {
    switch (status) {
      case UserBookingStatus.pending:
        return lang('pending');
      case UserBookingStatus.approved:
        return lang('approved');
      case UserBookingStatus.rejected:
        return lang('rejected');
      case UserBookingStatus.cancelled:
        return lang('cancelled');
      case UserBookingStatus.completed:
        return lang('completed');
    }
  }

  /// Payment status badge text
  String get paymentStatusLabel {
    switch (paymentStage) {
      case PaymentStage.unpaid:
        return lang('unpaid');
      case PaymentStage.firstHalfPaid:
        return lang('first_half_paid');
      case PaymentStage.fullyPaid:
        return lang('fully_paid');
    }
  }

  Color get paymentStatusColor {
    switch (paymentStage) {
      case PaymentStage.unpaid:
        return AppColors.error;
      case PaymentStage.firstHalfPaid:
        return AppColors.warning;
      case PaymentStage.fullyPaid:
        return AppColors.success;
    }
  }

  /// Check if booking is upcoming
  bool get isUpcoming {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return !eventDate.isBefore(today) &&
        status != UserBookingStatus.cancelled &&
        status != UserBookingStatus.rejected &&
        status != UserBookingStatus.completed;
  }

  /// Check if booking can be cancelled
  bool get canCancel {
    return status == UserBookingStatus.pending ||
        status == UserBookingStatus.approved;
  }

  /// Format date as DD/MM/YYYY
  String get formattedEventDate {
    final startStr = '${eventDate.day.toString().padLeft(2, '0')}/'
        '${eventDate.month.toString().padLeft(2, '0')}/'
        '${eventDate.year}';
    if (endDate != null) {
      final endStr = '${endDate!.day.toString().padLeft(2, '0')}/'
          '${endDate!.month.toString().padLeft(2, '0')}/'
          '${endDate!.year}';
      return '$startStr → $endStr';
    }
    return startStr;
  }

  String get formattedBookedOn {
    return '${bookedOn.day.toString().padLeft(2, '0')}/'
        '${bookedOn.month.toString().padLeft(2, '0')}/'
        '${bookedOn.year}';
  }

  /// Copy with helper to update booking state cleanly
  UserBooking copyWith({
    String? id,
    String? userName,
    String? mobileNumber,
    String? eventType,
    DateTime? eventDate,
    DateTime? endDate,
    String? timeSlot,
    String? hallPart,
    bool? isAC,
    int? guestCount,
    UserBookingStatus? status,
    DateTime? bookedOn,
    String? note,
    double? totalAmount,
    double? paidAmount,
    PaymentOption? paymentOption,
    PaymentStage? paymentStage,
    String? firstHalfTxnId,
    DateTime? firstHalfPaidAt,
    PaymentVerificationStatus? firstHalfStatus,
    String? secondHalfTxnId,
    DateTime? secondHalfPaidAt,
    PaymentVerificationStatus? secondHalfStatus,
  }) {
    return UserBooking(
      id: id ?? this.id,
      userName: userName ?? this.userName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      eventType: eventType ?? this.eventType,
      eventDate: eventDate ?? this.eventDate,
      endDate: endDate ?? this.endDate,
      timeSlot: timeSlot ?? this.timeSlot,
      hallPart: hallPart ?? this.hallPart,
      isAC: isAC ?? this.isAC,
      guestCount: guestCount ?? this.guestCount,
      status: status ?? this.status,
      bookedOn: bookedOn ?? this.bookedOn,
      note: note ?? this.note,
      totalAmount: totalAmount ?? this.totalAmount,
      paidAmount: paidAmount ?? this.paidAmount,
      paymentOption: paymentOption ?? this.paymentOption,
      paymentStage: paymentStage ?? this.paymentStage,
      firstHalfTxnId: firstHalfTxnId ?? this.firstHalfTxnId,
      firstHalfPaidAt: firstHalfPaidAt ?? this.firstHalfPaidAt,
      firstHalfStatus: firstHalfStatus ?? this.firstHalfStatus,
      secondHalfTxnId: secondHalfTxnId ?? this.secondHalfTxnId,
      secondHalfPaidAt: secondHalfPaidAt ?? this.secondHalfPaidAt,
      secondHalfStatus: secondHalfStatus ?? this.secondHalfStatus,
    );
  }
}

/// Central Reactive Store for Bookings & Payments
class BookingStore extends ChangeNotifier {
  BookingStore._() {
    _initDefaultBookings();
  }
  static final BookingStore instance = BookingStore._();

  List<UserBooking> _bookings = [];

  List<UserBooking> get bookings => List.unmodifiable(_bookings);
  List<UserBooking> get userBookings => List.unmodifiable(_bookings);

  /// Generates a map of day -> DateBookingInfo for the given year and month
  Map<int, DateBookingInfo> getBookingsForMonth(int year, int month) {
    final Map<int, DateBookingInfo> map = {};

    for (final booking in _bookings) {
      if (booking.status == UserBookingStatus.cancelled ||
          booking.status == UserBookingStatus.rejected) {
        continue;
      }

      final start = booking.eventDate;
      final end = booking.endDate ?? booking.eventDate;

      DateTime current = DateTime(start.year, start.month, start.day);
      final last = DateTime(end.year, end.month, end.day);

      while (!current.isAfter(last)) {
        if (current.year == year && current.month == month) {
          final bStatus = (booking.status == UserBookingStatus.approved ||
                  booking.status == UserBookingStatus.completed)
              ? BookingStatus.booked
              : BookingStatus.pending;

          map[current.day] = DateBookingInfo(
            date: DateTime(current.year, current.month, current.day),
            status: bStatus,
            bookedBy: booking.userName,
            eventType: booking.eventType,
            timeSlot: booking.timeSlot,
            contactNumber: booking.mobileNumber,
          );
        }
        current = current.add(const Duration(days: 1));
      }
    }

    return map;
  }

  void _initDefaultBookings() {
    final now = DateTime.now();
    _bookings = [
      UserBooking(
        id: 'BK001',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: 'Wedding',
        eventDate: now.add(const Duration(days: 15)),
        timeSlot: 'Full Day',
        hallPart: 'Part A (Main Hall)',
        isAC: true,
        guestCount: 300,
        status: UserBookingStatus.approved,
        bookedOn: now.subtract(const Duration(days: 10)),
        totalAmount: 12000.0,
        paidAmount: 6000.0,
        paymentOption: PaymentOption.half,
        paymentStage: PaymentStage.firstHalfPaid,
        firstHalfTxnId: '987654321012',
        firstHalfPaidAt: now.subtract(const Duration(days: 10)),
        firstHalfStatus: PaymentVerificationStatus.verified,
      ),
      UserBooking(
        id: 'BK002',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: 'Engagement',
        eventDate: now.add(const Duration(days: 30)),
        timeSlot: 'Evening',
        hallPart: 'Part B (Side Hall)',
        isAC: false,
        guestCount: 150,
        status: UserBookingStatus.pending,
        bookedOn: now.subtract(const Duration(days: 3)),
        note: 'સાંજે 4 વાગ્યા પછી',
        totalAmount: 8000.0,
        paidAmount: 4000.0,
        paymentOption: PaymentOption.half,
        paymentStage: PaymentStage.firstHalfPaid,
        firstHalfTxnId: '123456789012',
        firstHalfPaidAt: now.subtract(const Duration(days: 3)),
        firstHalfStatus: PaymentVerificationStatus.pending,
      ),
      UserBooking(
        id: 'BK003',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: 'Birthday Party',
        eventDate: now.add(const Duration(days: 45)),
        timeSlot: 'Evening',
        hallPart: 'Part B (Side Hall)',
        isAC: true,
        guestCount: 80,
        status: UserBookingStatus.pending,
        bookedOn: now.subtract(const Duration(days: 1)),
        totalAmount: 7000.0,
        paidAmount: 7000.0,
        paymentOption: PaymentOption.full,
        paymentStage: PaymentStage.fullyPaid,
        firstHalfTxnId: '556677889900',
        firstHalfPaidAt: now.subtract(const Duration(days: 1)),
        firstHalfStatus: PaymentVerificationStatus.verified,
      ),
      UserBooking(
        id: 'BK004',
        userName: 'રાજેશભાઈ પટેલ',
        mobileNumber: '+91 98765 43210',
        eventType: 'Community Meeting',
        eventDate: now.subtract(const Duration(days: 20)),
        timeSlot: 'Morning',
        hallPart: 'Part A (Main Hall)',
        isAC: false,
        guestCount: 50,
        status: UserBookingStatus.completed,
        bookedOn: now.subtract(const Duration(days: 30)),
        totalAmount: 6000.0,
        paidAmount: 6000.0,
        paymentOption: PaymentOption.half,
        paymentStage: PaymentStage.fullyPaid,
        firstHalfTxnId: '112233445566',
        firstHalfPaidAt: now.subtract(const Duration(days: 30)),
        firstHalfStatus: PaymentVerificationStatus.verified,
        secondHalfTxnId: '998877665544',
        secondHalfPaidAt: now.subtract(const Duration(days: 19)),
        secondHalfStatus: PaymentVerificationStatus.verified,
      ),
    ];
  }

  /// Add a new booking
  void addBooking(UserBooking booking) {
    _bookings.insert(0, booking);
    notifyListeners();
  }

  /// Update 1st Half Payment UTR/Txn ID
  void updateFirstHalfPayment({
    required String bookingId,
    required String txnId,
    required double amountPaid,
    required bool isFullPayment,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;

    final existing = _bookings[idx];
    final now = DateTime.now();

    _bookings[idx] = existing.copyWith(
      paidAmount: amountPaid,
      paymentOption: isFullPayment ? PaymentOption.full : PaymentOption.half,
      paymentStage: isFullPayment ? PaymentStage.fullyPaid : PaymentStage.firstHalfPaid,
      firstHalfTxnId: txnId,
      firstHalfPaidAt: now,
      firstHalfStatus: PaymentVerificationStatus.pending,
    );
    notifyListeners();
  }

  /// Update 2nd Half Payment UTR/Txn ID
  void updateSecondHalfPayment({
    required String bookingId,
    required String txnId,
    required double amountPaid,
  }) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;

    final existing = _bookings[idx];
    final now = DateTime.now();

    _bookings[idx] = existing.copyWith(
      paidAmount: existing.totalAmount,
      paymentStage: PaymentStage.fullyPaid,
      secondHalfTxnId: txnId,
      secondHalfPaidAt: now,
      secondHalfStatus: PaymentVerificationStatus.pending,
    );
    notifyListeners();
  }

  /// Admin Verify 1st Half
  void verifyFirstHalf(String bookingId) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    _bookings[idx] = _bookings[idx].copyWith(
      firstHalfStatus: PaymentVerificationStatus.verified,
    );
    notifyListeners();
  }

  /// Admin Reject 1st Half
  void rejectFirstHalf(String bookingId) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    _bookings[idx] = _bookings[idx].copyWith(
      firstHalfStatus: PaymentVerificationStatus.rejected,
    );
    notifyListeners();
  }

  /// Admin Verify 2nd Half
  void verifySecondHalf(String bookingId) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    _bookings[idx] = _bookings[idx].copyWith(
      secondHalfStatus: PaymentVerificationStatus.verified,
    );
    notifyListeners();
  }

  /// Admin Reject 2nd Half
  void rejectSecondHalf(String bookingId) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    _bookings[idx] = _bookings[idx].copyWith(
      secondHalfStatus: PaymentVerificationStatus.rejected,
    );
    notifyListeners();
  }

  /// Update Booking Status (e.g. Approve, Reject, Cancel)
  void updateBookingStatus(String bookingId, UserBookingStatus status) {
    final idx = _bookings.indexWhere((b) => b.id == bookingId);
    if (idx == -1) return;
    _bookings[idx] = _bookings[idx].copyWith(status: status);
    notifyListeners();
  }

  /// Get booking by ID
  UserBooking? getBookingById(String id) {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (_) {
      return null;
    }
  }
}