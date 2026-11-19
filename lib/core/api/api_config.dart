import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  /// Default API base URL depending on platform
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:5000/api';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.101.217.56:5000/api';
    } else {
      return 'http://localhost:5000/api';
    }
  }

  static String get sendOtp => '$baseUrl/auth/send-otp';
  static String get verifyOtp => '$baseUrl/auth/verify-otp';
  static String get logout => '$baseUrl/auth/logout';
  static String get refresh => '$baseUrl/auth/refresh';

  // ── Request Timeout ─────────────────────────
  static const Duration timeout = Duration(seconds: 15);
}
