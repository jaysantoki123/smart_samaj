import 'package:flutter/material.dart';
import 'bookings/my_bookings_screen.dart';
import 'bookings/booking_form_screen.dart';
import 'home/home_screen.dart';
import 'profile/profile_screen.dart';
import '../widgets/bottom_nav_bar.dart';

class MainShell extends StatefulWidget {
  /// Optional: jump directly to a specific tab
  /// 0 = Home, 1 = Book Hall, 2 = My Bookings, 3 = Profile
  final int initialTab;

  const MainShell({
    super.key,
    this.initialTab = 0,
  });

  @override
  State<MainShell> createState() => MainShellState();
}

class MainShellState extends State<MainShell> {
  late int _currentIndex;

  // ── All 4 tab screens ──────────────────────
  final List<Widget> _screens = const [
    HomeScreen(),
    BookingFormScreen(),
    MyBookingsScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  int get currentIndex => _currentIndex;

  // ── Public method to switch tabs ───────────
  // Can be called from child screens using:
  //   MainShell.of(context)?.switchTab(1);
  void switchTab(int index) {
    if (index < 0 || index >= _screens.length) return;
    setState(() => _currentIndex = index);
  }

  // ── Static method to get MainShellState ────
  static MainShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<MainShellState>();
  }

  // ── Handle tab tap ─────────────────────────
  void _onTabTapped(int index) {
    setState(() => _currentIndex = index);
  }

  // ── Handle back button ─────────────────────
  // Go to home tab first, then exit
  Future<bool> _onWillPop() async {
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return false; // Don't exit app
    }
    return true; // Exit app
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        // ── Current screen ───────────────────
        // IndexedStack keeps all tabs alive
        // No reload when switching tabs
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),

        // ── Reusable bottom nav bar ──────────
        bottomNavigationBar: BottomNavBar(
          currentIndex: _currentIndex,
          onTap: _onTabTapped,
        ),
      ),
    );
  }
}