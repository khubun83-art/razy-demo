import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../state/reminders.dart';
import '../widgets/app_bottom_navigation.dart';
import 'create_page.dart';
import 'home_page.dart';
import 'lessons_page.dart';
import 'profile_page.dart';
import 'rewards_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;

  /// Fades a tab in when it is chosen.
  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1,
  );
  ReminderSync? _reminderSync;

  static const _titles = [
    'หน้าหลัก',
    'บทเรียน',
    'สร้างบอท',
    'รางวัล',
    'โปรไฟล์',
  ];

  @override
  void initState() {
    super.initState();
    // Keeps the daily reminder matching the learner's settings.
    _reminderSync = ReminderSync(ProgressScope.read(context), reminders)
      ..start();
  }

  @override
  void dispose() {
    _reminderSync?.dispose();
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      HomePage(),
      LessonsPage(),
      CreatePage(),
      RewardsPage(),
      ProfilePage(),
    ];

    return Scaffold(
      appBar: _selectedIndex == 0
          ? null
          : AppBar(title: Text(_titles[_selectedIndex])),
      body: SafeArea(
        // Home has no AppBar, so keep content below the status bar there.
        // Other tabs use an AppBar that already handles the top system inset.
        top: _selectedIndex == 0,
        child: FadeTransition(
          opacity: CurvedAnimation(parent: _fade, curve: Curves.easeOut),
          child: IndexedStack(index: _selectedIndex, children: pages),
        ),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _selectedIndex,
        onSelected: (index) {
          if (index == _selectedIndex) return;
          setState(() => _selectedIndex = index);
          _fade.forward(from: 0);
        },
      ),
    );
  }
}
