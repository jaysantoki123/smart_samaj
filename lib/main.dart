import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/theme/app_theme.dart';
import 'localization/languages/app_locale.dart';
// import 'screens/splash_screen.dart';
import 'screens/main_shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Lock portrait only
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // Status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      // Top status bar
      statusBarColor: Color(0xFFF5F5F5),
      statusBarIconBrightness: Brightness.dark,

      // Bottom navigation bar
      systemNavigationBarColor: Color(0xFFF5F5F5),
      systemNavigationBarIconBrightness: Brightness.dark,

      // Android gesture navigation divider
      systemNavigationBarDividerColor: Color(0xFFF5F5F5),
    ),
  );

  runApp(const SamajSetuApp());
}

class SamajSetuApp extends StatefulWidget {
  const SamajSetuApp({super.key});

  @override
  State<SamajSetuApp> createState() => _SamajSetuAppState();
}

class _SamajSetuAppState extends State<SamajSetuApp> {
  final AppLocale _appLocale = AppLocale();

  @override
  void initState() {
    super.initState();
    // Rebuild entire app when language changes
    _appLocale.addListener(_onLanguageChanged);
  }

  void _onLanguageChanged() {
    setState(() {});
  }

  @override
  void dispose() {
    _appLocale.removeListener(_onLanguageChanged);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // ── App title from localization ────────
      title: _appLocale.get('app_name'),

      // ── Hide debug banner ─────────────────
      debugShowCheckedModeBanner: false,

      // ── Theme ─────────────────────────────
      theme: AppTheme.lightTheme,

      // ── Start with Splash ─────────────────
      home: const MainShell(),
    );
  }
}
