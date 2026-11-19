class BookingEventType {
  final int id;
  final String name;
  final String? description;

  const BookingEventType({
    required this.id,
    required this.name,
    this.description,
  });

  factory BookingEventType.fromJson(Map<String, dynamic> json) {
    return BookingEventType(
      id: int.parse(json['id'].toString()),
      name: json['name']?.toString() ?? '',
      description: json['description']?.toString(),
    );
  }
}

class BookingHallSection {
  final int id;
  final int hallId;
  final String name;
  final int capacity;
  final double pricePerDay;
  final bool hasAC;
  final String? description;

  const BookingHallSection({
    required this.id,
    required this.hallId,
    required this.name,
    required this.capacity,
    required this.pricePerDay,
    required this.hasAC,
    this.description,
  });

  factory BookingHallSection.fromJson(Map<String, dynamic> json) {
    return BookingHallSection(
      id: int.parse(json['id'].toString()),
      hallId: int.tryParse(json['hall_id']?.toString() ?? '') ?? 1,
      name: json['name']?.toString() ?? '',
      capacity: int.tryParse(json['capacity']?.toString() ?? '') ?? 0,
      pricePerDay:
          double.tryParse(json['price_per_day']?.toString() ?? '') ?? 0.0,
      hasAC:
          json['has_ac'] == true ||
          json['has_ac'] == 1 ||
          json['has_ac']?.toString() == '1',
      description: json['description']?.toString(),
    );
  }
}

class BookingPreview {
  final int sectionId;
  final String sectionName;
  final String bookingDate;
  final String endDate;
  final String timeSlot;
  final int days;
  final bool isAvailable;
  final double totalAmount;
  final double advanceAmount;
  final double fullAmount;

  const BookingPreview({
    required this.sectionId,
    required this.sectionName,
    required this.bookingDate,
    required this.endDate,
    required this.timeSlot,
    required this.days,
    required this.isAvailable,
    required this.totalAmount,
    required this.advanceAmount,
    required this.fullAmount,
  });

  factory BookingPreview.fromJson(Map<String, dynamic> json) {
    final total =
        double.tryParse(json['total_amount']?.toString() ?? '') ?? 0.0;
    final advance =
        double.tryParse(json['advance_amount']?.toString() ?? '') ??
        (total * 0.5);
    final full =
        double.tryParse(json['full_amount']?.toString() ?? '') ?? total;

    return BookingPreview(
      sectionId: int.tryParse(json['section_id']?.toString() ?? '') ?? 0,
      sectionName: json['section_name']?.toString() ?? '',
      bookingDate: json['booking_date']?.toString() ?? '',
      endDate:
          json['end_date']?.toString() ??
          json['booking_date']?.toString() ??
          '',
      timeSlot: json['time_slot']?.toString() ?? 'full_day',
      days: int.tryParse(json['days']?.toString() ?? '') ?? 1,
      isAvailable: json['is_available'] == true,
      totalAmount: total,
      advanceAmount: advance,
      fullAmount: full,
    );
  }
}

class BookingCreationResponse {
  final int id;
  final String bookingNumber;
  final String status;
  final double totalAmount;
  final double advanceAmount;
  final String paymentOption;

  const BookingCreationResponse({
    required this.id,
    required this.bookingNumber,
    required this.status,
    required this.totalAmount,
    required this.advanceAmount,
    required this.paymentOption,
  });

  factory BookingCreationResponse.fromJson(Map<String, dynamic> json) {
    return BookingCreationResponse(
      id: int.parse(json['id'].toString()),
      bookingNumber: json['booking_number']?.toString() ?? '',
      status: json['status']?.toString() ?? 'pending',
      totalAmount:
          double.tryParse(json['total_amount']?.toString() ?? '') ?? 0.0,
      advanceAmount:
          double.tryParse(json['advance_amount']?.toString() ?? '') ?? 0.0,
      paymentOption: json['payment_option']?.toString() ?? 'half',
    );
  }
}

class CalendarDayAvailability {
  final String date;
  final String status; // 'available', 'partial', 'booked'
  final int totalSections;
  final int bookedSections;
  final int availableSections;

  const CalendarDayAvailability({
    required this.date,
    required this.status,
    required this.totalSections,
    required this.bookedSections,
    required this.availableSections,
  });

  factory CalendarDayAvailability.fromJson(Map<String, dynamic> json) {
    return CalendarDayAvailability(
      date: json['date']?.toString() ?? '',
      status: json['status']?.toString() ?? 'available',
      totalSections:
          int.tryParse(json['total_sections']?.toString() ?? '') ?? 0,
      bookedSections:
          int.tryParse(json['booked_sections']?.toString() ?? '') ?? 0,
      availableSections:
          int.tryParse(json['available_sections']?.toString() ?? '') ?? 0,
    );
  }
}

class DateSectionDetail {
  final int sectionId;
  final String sectionName;
  final int capacity;
  final double pricePerDay;
  final bool isAvailable;
  final String? eventName;
  final String? eventType;
  final String? bookedBy;
  final String? contactNumber;
  final String? status;

  const DateSectionDetail({
    required this.sectionId,
    required this.sectionName,
    required this.capacity,
    required this.pricePerDay,
    required this.isAvailable,
    this.eventName,
    this.eventType,
    this.bookedBy,
    this.contactNumber,
    this.status,
  });

  factory DateSectionDetail.fromJson(Map<String, dynamic> json) {
    final details = json['booking_details'] is Map
        ? Map<String, dynamic>.from(json['booking_details'])
        : null;
    return DateSectionDetail(
      sectionId: int.tryParse(json['section_id']?.toString() ?? '') ?? 0,
      sectionName: json['section_name']?.toString() ?? '',
      capacity: int.tryParse(json['capacity']?.toString() ?? '') ?? 0,
      pricePerDay:
          double.tryParse(json['price_per_day']?.toString() ?? '') ?? 0.0,
      isAvailable: json['is_available'] == true,
      eventName: details?['event_name']?.toString(),
      eventType: details?['event_type']?.toString(),
      bookedBy: details?['booked_by']?.toString(),
      contactNumber: details?['contact_number']?.toString(),
      status: details?['status']?.toString(),
    );
  }
}
