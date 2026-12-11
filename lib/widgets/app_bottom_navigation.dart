import 'package:flutter/material.dart';

import '../theme.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
    this.admin = false,
  });

  /// Adds the Discord care tab.
  final bool admin;

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: currentIndex,
    onDestinationSelected: onSelected,
    height: 72,
    backgroundColor: context.colors.surface,
    indicatorColor: context.colors.surfaceHigh,
    surfaceTintColor: Colors.transparent,
    destinations: [
      ...const [
        NavigationDestination(
          icon: Icon(Icons.home_rounded),
          label: 'หน้าหลัก',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_rounded),
          label: 'บทเรียน',
        ),
        NavigationDestination(
          icon: Icon(Icons.extension_rounded),
          label: 'สร้างบอท',
        ),
        NavigationDestination(
          icon: Icon(Icons.emoji_events_rounded),
          label: 'รางวัล',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_rounded),
          label: 'โปรไฟล์',
        ),
      ],
      if (admin)
        const NavigationDestination(
          icon: Icon(Icons.shield_rounded),
          label: 'ดูแล Discord',
        ),
    ],
  );
}
