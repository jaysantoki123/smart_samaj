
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
      hallId: int.parse(json['hall_id'].toString()),
      name: json['name']?.toString() ?? '',
      capacity: int.tryParse(json['capacity'].toString()) ?? 0,
      pricePerDay:
          double.tryParse(json['price_per_day'].toString()) ?? 0,
      hasAC: json['has_ac'] == true ||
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
  });

  factory BookingPreview.fromJson(Map<String, dynamic> json) {
    return BookingPreview(
      sectionId: int.parse(json['section_id'].toString()),
      sectionName: json['section_name']?.toString() ?? '',
      bookingDate: json['booking_date'].toString(),
      endDate: json['end_date'].toString(),
      timeSlot: json['time_slot'].toString(),
      days: int.tryParse(json['days'].toString()) ?? 1,
      isAvailable: json['is_available'] == true,
      totalAmount:
          double.tryParse(json['total_amount'].toString()) ?? 0,
      advanceAmount:
          double.tryParse(json['advance_amount'].toString()) ?? 0,
    );
  }
}
