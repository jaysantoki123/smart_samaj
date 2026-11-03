class HomeData {
  final Hall hall;
  final Availability availability;
  final List<Notice> notices;

  HomeData({
    required this.hall,
    required this.availability,
    required this.notices,
  });

  factory HomeData.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>;

    return HomeData(
      hall: Hall.fromJson(data['hall']),
      availability: Availability.fromJson(
        data['today_availability'],
      ),
      notices: (data['latest_notices'] as List)
          .map((e) => Notice.fromJson(e))
          .toList(),
    );
  }
}

class Hall {
  final String name;
  final String address;
  final String phone;
  final String status;
  final List<String> images;

  Hall({
    required this.name,
    required this.address,
    required this.phone,
    required this.status,
    required this.images,
  });

  factory Hall.fromJson(Map<String, dynamic> json) {
    return Hall(
      name: json['name'] ?? '',
      address: json['address'] ?? '',
      phone: json['contact_number'] ?? '',
      status: json['status'] ?? '',
      images: List<String>.from(json['images'] ?? []),
    );
  }
}

class Availability {
  final int totalSections;
  final int availableSections;
  final bool isFullyBooked;

  Availability({
    required this.totalSections,
    required this.availableSections,
    required this.isFullyBooked,
  });

  factory Availability.fromJson(Map<String, dynamic> json) {
    return Availability(
      totalSections: json['total_sections'] ?? 0,
      availableSections: json['available_sections'] ?? 0,
      isFullyBooked: json['is_fully_booked'] == true,
    );
  }
}

class Notice {
  final int id;
  final String title;
  final String content;
  final bool isPinned;

  Notice({
    required this.id,
    required this.title,
    required this.content,
    required this.isPinned,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id'],
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      isPinned: json['is_pinned'] == true ||
          json['is_pinned'] == 1,
    );
  }
}