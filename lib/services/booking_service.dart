
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/api/api_config.dart';
import '../models/booking_api_models.dart';
import 'auth_service.dart';

class BookingApiService {
  BookingApiService._();

  static final BookingApiService instance =
      BookingApiService._();

  Map<String, String> get _headers {
    final token = AuthService.instance.token;

    if (token == null || token.isEmpty) {
      throw Exception('Please login before booking');
    }

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception('Invalid server response');
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      throw Exception(
        decoded['message'] ?? 'Something went wrong',
      );
    }

    return decoded;
  }

  // GET /api/halls/:id/sections
  Future<List<BookingHallSection>> fetchHallSections(
    int hallId,
  ) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/halls/$hallId/sections'),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);

    final result = _decodeResponse(response);
    final List<dynamic> rows = result['data'] ?? [];

    return rows
        .map(
          (json) => BookingHallSection.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  // GET /api/bookings/event-types
  Future<List<BookingEventType>> fetchEventTypes() async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/bookings/event-types'),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);

    final result = _decodeResponse(response);
    final List<dynamic> rows = result['data'] ?? [];

    return rows
        .map(
          (json) => BookingEventType.fromJson(
            Map<String, dynamic>.from(json),
          ),
        )
        .toList();
  }

  // POST /api/bookings/preview
  Future<BookingPreview> previewBooking({
    required int hallId,
    required int sectionId,
    required String bookingDate,
    required String endDate,
    required String timeSlot,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/bookings/preview'),
          headers: _headers,
          body: jsonEncode({
            'hall_id': hallId,
            'section_id': sectionId,
            'booking_date': bookingDate,
            'end_date': endDate,
            'time_slot': timeSlot,
          }),
        )
        .timeout(ApiConfig.timeout);

    final result = _decodeResponse(response);

    return BookingPreview.fromJson(
      Map<String, dynamic>.from(result['data']),
    );
  }

  // POST /api/bookings
  Future<Map<String, dynamic>> createBooking({
    required int hallId,
    required int sectionId,
    required int eventTypeId,
    required String bookingDate,
    required String endDate,
    required String eventName,
    required int guestCount,
    required String timeSlot,
    required bool isAC,
    required String paymentOption,
    String? specialNote,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}/bookings'),
          headers: _headers,
          body: jsonEncode({
            'hall_id': hallId,
            'section_id': sectionId,
            'event_type_id': eventTypeId,
            'booking_date': bookingDate,
            'end_date': endDate,
            'event_name': eventName,
            'guest_count': guestCount,
            'time_slot': timeSlot,
            'is_ac': isAC,
            'payment_option': paymentOption,
            'special_note': specialNote,
          }),
        )
        .timeout(ApiConfig.timeout);

    final result = _decodeResponse(response);

    return Map<String, dynamic>.from(result['data']);
  }

  // GET /api/bookings/my
  Future<List<Map<String, dynamic>>> fetchMyBookings() async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}/bookings/my'),
          headers: _headers,
        )
        .timeout(ApiConfig.timeout);

    final result = _decodeResponse(response);
    final List<dynamic> rows = result['data'] ?? [];

    return rows
        .map((row) => Map<String, dynamic>.from(row))
        .toList();
  }
}
