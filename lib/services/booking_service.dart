import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/api/api_config.dart';
import '../models/booking_api_models.dart';
import 'auth_service.dart';

class BookingApiException implements Exception {
  final String message;
  final int? statusCode;

  BookingApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class BookingApiService {
  BookingApiService._();

  static final BookingApiService instance = BookingApiService._();

  Map<String, String> get _headers {
    final token = AuthService.instance.token;

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }

    return headers;
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    dynamic decoded;
    try {
      decoded = jsonDecode(response.body);
    } catch (_) {
      throw BookingApiException(
        'Server returned an invalid response (Status ${response.statusCode})',
        statusCode: response.statusCode,
      );
    }

    if (decoded is! Map<String, dynamic>) {
      throw BookingApiException(
        'Invalid server response format',
        statusCode: response.statusCode,
      );
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decoded['success'] != true) {
      final message =
          decoded['message']?.toString() ??
          'Operation failed (${response.statusCode})';
      throw BookingApiException(message, statusCode: response.statusCode);
    }

    return decoded;
  }

  Never _handleError(dynamic error) {
    if (error is BookingApiException) {
      throw error;
    } else if (error is SocketException) {
      throw BookingApiException(
        'Unable to connect to server. Please check your internet.',
      );
    } else if (error is TimeoutException) {
      throw BookingApiException('Request timed out. Please try again.');
    } else {
      throw BookingApiException(
        error.toString().replaceFirst('Exception: ', ''),
      );
    }
  }

  // GET /api/halls/:id/sections
  Future<List<BookingHallSection>> fetchHallSections(int hallId) async {
    try {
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
            (json) =>
                BookingHallSection.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      _handleError(e);
    }
  }

  // GET /api/bookings/event-types
  Future<List<BookingEventType>> fetchEventTypes() async {
    try {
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
            (json) =>
                BookingEventType.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      _handleError(e);
    }
  }

  // GET /api/calendar?month=YYYY-MM&hall_id=1
  Future<List<CalendarDayAvailability>> fetchMonthlyCalendar({
    required String month,
    int hallId = 1,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}/calendar?month=$month&hall_id=$hallId',
            ),
            headers: _headers,
          )
          .timeout(ApiConfig.timeout);

      final result = _decodeResponse(response);
      final List<dynamic> rows = result['data'] ?? [];

      return rows
          .map(
            (json) => CalendarDayAvailability.fromJson(
              Map<String, dynamic>.from(json),
            ),
          )
          .toList();
    } catch (e) {
      _handleError(e);
    }
  }

  // GET /api/calendar/date/:date?hall_id=1
  Future<List<DateSectionDetail>> fetchDateSections({
    required String date,
    int hallId = 1,
  }) async {
    try {
      final response = await http
          .get(
            Uri.parse(
              '${ApiConfig.baseUrl}/calendar/date/$date?hall_id=$hallId',
            ),
            headers: _headers,
          )
          .timeout(ApiConfig.timeout);

      final result = _decodeResponse(response);
      final List<dynamic> rows = result['sections'] ?? [];

      return rows
          .map(
            (json) =>
                DateSectionDetail.fromJson(Map<String, dynamic>.from(json)),
          )
          .toList();
    } catch (e) {
      _handleError(e);
    }
  }

  // POST /api/bookings/preview
  Future<BookingPreview> previewBooking({
    required int hallId,
    required int sectionId,
    required String bookingDate,
    required String endDate,
    required String timeSlot,
  }) async {
    try {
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

      return BookingPreview.fromJson(Map<String, dynamic>.from(result['data']));
    } catch (e) {
      _handleError(e);
    }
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
    try {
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
    } catch (e) {
      _handleError(e);
    }
  }

  // GET /api/bookings/my
  Future<List<Map<String, dynamic>>> fetchMyBookings() async {
    try {
      final response = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/bookings/my'), headers: _headers)
          .timeout(ApiConfig.timeout);

      final result = _decodeResponse(response);
      final List<dynamic> rows = result['data'] ?? [];

      return rows.map((row) => Map<String, dynamic>.from(row)).toList();
    } catch (e) {
      _handleError(e);
    }
  }

  // GET /api/bookings/:id
  Future<Map<String, dynamic>> fetchBookingById(dynamic id) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/bookings/$id'),
            headers: _headers,
          )
          .timeout(ApiConfig.timeout);

      final result = _decodeResponse(response);
      return Map<String, dynamic>.from(result['data']);
    } catch (e) {
      _handleError(e);
    }
  }

  // PUT /api/bookings/:id/cancel
  Future<void> cancelBooking(dynamic id, String reason) async {
    try {
      final response = await http
          .put(
            Uri.parse('${ApiConfig.baseUrl}/bookings/$id/cancel'),
            headers: _headers,
            body: jsonEncode({'cancel_reason': reason}),
          )
          .timeout(ApiConfig.timeout);

      _decodeResponse(response);
    } catch (e) {
      _handleError(e);
    }
  }

  // POST /api/payments
  Future<Map<String, dynamic>> submitPayment({
    required int bookingId,
    required double amount,
    required String utrNumber,
    String? paymentMode,
    String? screenshotPath,
  }) async {
    try {
      if (screenshotPath != null &&
          screenshotPath.isNotEmpty &&
          File(screenshotPath).existsSync()) {
        final request = http.MultipartRequest(
          'POST',
          Uri.parse('${ApiConfig.baseUrl}/payments'),
        );

        final token = AuthService.instance.token;
        if (token != null) {
          request.headers['Authorization'] = 'Bearer $token';
        }

        request.fields['booking_id'] = bookingId.toString();
        request.fields['amount'] = amount.toStringAsFixed(2);
        request.fields['utr_number'] = utrNumber;
        request.fields['payment_mode'] = paymentMode ?? 'UPI';

        request.files.add(
          await http.MultipartFile.fromPath('screenshot', screenshotPath),
        );

        final streamed = await request.send().timeout(ApiConfig.timeout);
        final response = await http.Response.fromStream(streamed);
        final result = _decodeResponse(response);
        return Map<String, dynamic>.from(result['data'] ?? result);
      } else {
        final response = await http
            .post(
              Uri.parse('${ApiConfig.baseUrl}/payments'),
              headers: _headers,
              body: jsonEncode({
                'booking_id': bookingId,
                'amount': amount,
                'utr_number': utrNumber,
                'payment_mode': paymentMode ?? 'UPI',
              }),
            )
            .timeout(ApiConfig.timeout);

        final result = _decodeResponse(response);
        return Map<String, dynamic>.from(result['data'] ?? result);
      }
    } catch (e) {
      _handleError(e);
    }
  }

  // GET /api/payments/:bookingId
  Future<Map<String, dynamic>> fetchPayment(int bookingId) async {
    try {
      final response = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/payments/$bookingId'),
            headers: _headers,
          )
          .timeout(ApiConfig.timeout);

      final result = _decodeResponse(response);
      return Map<String, dynamic>.from(result['data']);
    } catch (e) {
      _handleError(e);
    }
  }
}
