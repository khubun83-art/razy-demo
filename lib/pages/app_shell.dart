import 'package:flutter/material.dart';

import '../widgets/app_bottom_navigation.dart';
import 'home_page.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  static const _titles = ['บทเรียน', 'บทเรียน', 'รางวัล', 'โปรไฟล์'];

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const HomePage(),
      const _PlaceholderPage(icon: Icons.menu_book_rounded, title: 'บทเรียน'),
      const _PlaceholderPage(icon: Icons.emoji_events_rounded, title: 'รางวัล'),
      const _PlaceholderPage(icon: Icons.person_outline, title: 'โปรไฟล์'),
    ];

    return Scaffold(
      appBar: _selectedIndex == 0
          ? null
          : AppBar(title: Text(_titles[_selectedIndex])),
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: AppBottomNavigation(
        currentIndex: _selectedIndex,
        onSelected: (index) => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class _PlaceholderPage extends StatelessWidget {
  const _PlaceholderPage({required this.icon, required this.title});
  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 48, color: const Color(0xFFD8A4FF)),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 6),
        const Text(
          'ส่วนนี้เพิ่มเนื้อหาได้ภายหลัง',
          style: TextStyle(color: Color(0xFF8490A3)),
        ),
      ],
    ),
  );
}
