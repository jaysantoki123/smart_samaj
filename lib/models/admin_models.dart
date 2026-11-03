import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import '../localization/languages/lang.dart';

// ── Hall Section Model ─────────────────────────────────────────────────────
class HallSection {
  final String id;
  String name;
  int capacity;
  bool hasAC;

  HallSection({
    required this.id,
    required this.name,
    required this.capacity,
    required this.hasAC,
  });

  /// Translatable display key — used in booking form
  String get locKey => id; // fallback: show name directly if not in lang map

  IconData get icon {
    switch (id) {
      case 'part_a':
        return Icons.meeting_room_rounded;
      case 'part_b':
        return Icons.holiday_village_rounded;
      default:
        return Icons.domain_rounded;
    }
  }
}

/// In-memory singleton store — replace with DB/API layer later
class HallSectionStore extends ChangeNotifier {
  HallSectionStore._();
  static final HallSectionStore instance = HallSectionStore._();

  // ignore: prefer_final_fields
  List<HallSection> _sections = [
    HallSection(id: 'part_a', name: 'Part A (Main Hall)', capacity: 200, hasAC: true),
    HallSection(id: 'part_b', name: 'Part B (Side Hall)', capacity: 200, hasAC: false),
  ];

  List<HallSection> get sections => List.unmodifiable(_sections);

  void add(HallSection s) {
    _sections.add(s);
    notifyListeners();
  }

  void remove(String id) {
    _sections.removeWhere((s) => s.id == id);
    notifyListeners();
  }

  void update(String id, {String? name, int? capacity, bool? hasAC}) {
    final idx = _sections.indexWhere((s) => s.id == id);
    if (idx == -1) return;
    if (name != null) _sections[idx].name = name;
    if (capacity != null) _sections[idx].capacity = capacity;
    if (hasAC != null) _sections[idx].hasAC = hasAC;
    notifyListeners();
  }
}

/// Blocked date model
class BlockedDate {
  final String id;
  final DateTime fromDate;
  final DateTime toDate;
  final String reason;

  const BlockedDate({
    required this.id,
    required this.fromDate,
    required this.toDate,
    required this.reason,
  });

  bool get isSingleDay =>
      fromDate.year == toDate.year &&
      fromDate.month == toDate.month &&
      fromDate.day == toDate.day;

  String get formattedFromDate =>
      '${fromDate.day.toString().padLeft(2, '0')}/'
      '${fromDate.month.toString().padLeft(2, '0')}/'
      '${fromDate.year}';

  String get formattedToDate =>
      '${toDate.day.toString().padLeft(2, '0')}/'
      '${toDate.month.toString().padLeft(2, '0')}/'
      '${toDate.year}';

  String get dateDisplay =>
      isSingleDay ? formattedFromDate : '$formattedFromDate - $formattedToDate';
}

/// Notice type
enum NoticeType { holiday, maintenance, important, info }

/// Notice model
class NoticeItem {
  final String id;
  final String title;
  final String description;
  final NoticeType type;
  final DateTime createdAt;

  const NoticeItem({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.createdAt,
  });

  Color get typeColor {
    switch (type) {
      case NoticeType.holiday:
        return AppColors.warning;
      case NoticeType.maintenance:
        return AppColors.info;
      case NoticeType.important:
        return AppColors.error;
      case NoticeType.info:
        return AppColors.success;
    }
  }

  IconData get typeIcon {
    switch (type) {
      case NoticeType.holiday:
        return Icons.celebration_rounded;
      case NoticeType.maintenance:
        return Icons.build_rounded;
      case NoticeType.important:
        return Icons.priority_high_rounded;
      case NoticeType.info:
        return Icons.info_outline_rounded;
    }
  }

  String get typeLabel {
    switch (type) {
      case NoticeType.holiday:
        return lang('holiday');
      case NoticeType.maintenance:
        return lang('maintenance');
      case NoticeType.important:
        return lang('important');
      case NoticeType.info:
        return lang('info_notice');
    }
  }

  String get formattedDate =>
      '${createdAt.day.toString().padLeft(2, '0')}/'
      '${createdAt.month.toString().padLeft(2, '0')}/'
      '${createdAt.year}';
}