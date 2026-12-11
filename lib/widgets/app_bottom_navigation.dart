import 'package:flutter/material.dart';

import '../data/lang.dart';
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
      ...[
        NavigationDestination(
          icon: const Icon(Icons.home_rounded),
          label: tr(context, 'หน้าหลัก', 'Home'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.menu_book_rounded),
          label: tr(context, 'บทเรียน', 'Lessons'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.extension_rounded),
          label: tr(context, 'สร้างบอท', 'Create'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.emoji_events_rounded),
          label: tr(context, 'รางวัล', 'Rewards'),
        ),
        NavigationDestination(
          icon: const Icon(Icons.person_rounded),
          label: tr(context, 'โปรไฟล์', 'Profile'),
        ),
      ],
      if (admin)
        NavigationDestination(
          icon: const Icon(Icons.shield_rounded),
          label: tr(context, 'แอดมิน', 'Admin'),
        ),
    ],
  );
}
