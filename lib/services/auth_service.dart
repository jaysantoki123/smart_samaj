import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api/api_config.dart';
import '../models/user_model.dart';

class AuthService extends ChangeNotifier {
  static final AuthService instance = AuthService._();
  AuthService._();

  static const String _keyToken = 'auth_token';
  static const String _keyRefreshToken = 'refresh_token';
  static const String _keyUserData = 'user_data';

  UserModel? _currentUser;
  String? _token;
  String? _refreshToken;

  UserModel? get currentUser => _currentUser;
  String? get token => _token;
  bool get isLoggedIn => _token != null && _currentUser != null;

  /// Initialize and load saved session from SharedPreferences
  Future<bool> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString(_keyToken);
      _refreshToken = prefs.getString(_keyRefreshToken);
      final userJsonStr = prefs.getString(_keyUserData);

      if (_token != null && userJsonStr != null) {
        final Map<String, dynamic> userMap = jsonDecode(userJsonStr);
        _currentUser = UserModel.fromJson(userMap);
        notifyListeners();
        return true;
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error initializing AuthService session: $e');
      }
    }
    return false;
  }

  /// Request OTP for mobile number
  Future<Map<String, dynamic>> sendOtp(String mobileNumber) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.sendOtp),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'mobile_number': mobileNumber}),
          )
          .timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'message': data['message'] ?? 'OTP sent successfully',
          'otp': data['otp'],
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Failed to send OTP',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Verify OTP and log user in
  Future<Map<String, dynamic>> verifyOtp(
      String mobileNumber, String otpCode) async {
    try {
      final response = await http
          .post(
            Uri.parse(ApiConfig.verifyOtp),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'mobile_number': mobileNumber,
              'otp_code': otpCode,
            }),
          )
          .timeout(ApiConfig.timeout);

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        _token = data['token'];
        _refreshToken = data['refresh_token'];
        _currentUser = UserModel.fromJson(data['user']);

        // Persist session
        final prefs = await SharedPreferences.getInstance();
        if (_token != null) await prefs.setString(_keyToken, _token!);
        if (_refreshToken != null) {
          await prefs.setString(_keyRefreshToken, _refreshToken!);
        }
        if (_currentUser != null) {
          await prefs.setString(
            _keyUserData,
            jsonEncode(_currentUser!.toJson()),
          );
        }

        notifyListeners();

        return {
          'success': true,
          'message': data['message'] ?? 'Login successful',
          'user': _currentUser,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Invalid OTP code',
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Network error: ${e.toString()}',
      };
    }
  }

  /// Logout current user and clear stored token
  Future<void> logout() async {
    try {
      if (_refreshToken != null) {
        await http
            .post(
              Uri.parse(ApiConfig.logout),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'refresh_token': _refreshToken}),
            )
            .timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Best effort remote logout call
    } finally {
      _token = null;
      _refreshToken = null;
      _currentUser = null;

      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyToken);
      await prefs.remove(_keyRefreshToken);
      await prefs.remove(_keyUserData);

      notifyListeners();
    }
  }
}
