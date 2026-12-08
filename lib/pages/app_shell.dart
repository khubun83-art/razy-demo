import 'package:flutter/material.dart';

import '../widgets/app_bottom_navigation.dart';
import 'builder_page.dart';
import 'home_page.dart';
import 'lessons_page.dart';
import 'profile_page.dart';
import 'rewards_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _titles = [
    'หน้าหลัก',
    'บทเรียน',
    'สร้างบอท',
    'รางวัล',
    'โปรไฟล์',
  ];

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      HomePage(),
      LessonsPage(),
      BuilderPage(),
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
        child: IndexedStack(index: _selectedIndex, children: pages),
      ),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}
