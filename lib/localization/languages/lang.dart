import 'app_locale.dart';

/// ─────────────────────────────────────────────
/// Shortcut function to get translated strings
///
/// Usage anywhere in the app:
///   lang('app_name')     →  'સમાજસેતુ'
///   lang('login')        →  'લૉગિન'
/// ─────────────────────────────────────────────
String lang(String key) {
  return AppLocale().get(key);
}