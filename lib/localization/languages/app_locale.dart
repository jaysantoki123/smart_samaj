import 'package:flutter/material.dart';
import 'gu.dart';
import 'en.dart';

/// Supported languages
enum AppLanguage { gujarati, english }

/// ─────────────────────────────────────────────
/// Locale manager using ChangeNotifier
/// so the entire app rebuilds on language change
/// ─────────────────────────────────────────────
class AppLocale extends ChangeNotifier {
  // ── Singleton ──────────────────────────────
  static final AppLocale _instance = AppLocale._internal();
  factory AppLocale() => _instance;
  AppLocale._internal();

  // ── Current language (default Gujarati) ────
  AppLanguage _currentLanguage = AppLanguage.gujarati;

  AppLanguage get currentLanguage => _currentLanguage;

  bool get isGujarati => _currentLanguage == AppLanguage.gujarati;
  bool get isEnglish => _currentLanguage == AppLanguage.english;

  // ── Active strings map ─────────────────────
  Map<String, String> get _strings {
    switch (_currentLanguage) {
      case AppLanguage.gujarati:
        return gu;
      case AppLanguage.english:
        return en;
    }
  }

  // ── Get a translated string by key ─────────
  String get(String key) {
    return _strings[key] ?? key;
  }

  // ── Change language and notify listeners ───
  void changeLanguage(AppLanguage language) {
    if (_currentLanguage == language) return;
    _currentLanguage = language;
    notifyListeners();
  }

  // ── Toggle between Gujarati and English ────
  void toggleLanguage() {
    _currentLanguage = isGujarati
        ? AppLanguage.english
        : AppLanguage.gujarati;
    notifyListeners();
  }
}