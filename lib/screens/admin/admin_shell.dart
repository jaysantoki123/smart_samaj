import 'package:flutter/material.dart';
import '../../../widgets/admin/admin_bottom_nav.dart';
import '../../../screens/admin/admin_home/admin_home_screen.dart';
import '../../../screens/admin/admin_bookings/admin_bookings_screen.dart';
import '../../../screens/admin/admin_calendar/admin_calendar_screen.dart';
import '../../../screens/admin/manage_hall/manage_hall_screen.dart';
import '../../../screens/admin/admin_settings/admin_settings_screen.dart';

import '../../../screens/admin/admin_payments/admin_payments_screen.dart';

class AdminShell extends StatefulWidget {
  final int initialTab;

  const AdminShell({super.key, this.initialTab = 0});

  @override
  State<AdminShell> createState() => AdminShellState();
}

class AdminShellState extends State<AdminShell> {
  late int _currentIndex;

  final List<Widget> _screens = const [
    AdminHomeScreen(),
    AdminBookingsScreen(),
    AdminPaymentsScreen(),
    AdminCalendarScreen(),
    ManageHallScreen(),
    AdminSettingsScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialTab;
  }

  void switchTab(int index) {
    if (index < 0 || index >= _screens.length) return;
    setState(() => _currentIndex = index);
  }

  static AdminShellState? of(BuildContext context) {
    return context.findAncestorStateOfType<AdminShellState>();
  }

  Future<bool> _onWillPop() async {
    if (_currentIndex != 0) {
      setState(() => _currentIndex = 0);
      return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _currentIndex,
          children: _screens,
        ),
        bottomNavigationBar: AdminBottomNav(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
        ),
      ),
    );
  }
}