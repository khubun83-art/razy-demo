import 'package:flutter/material.dart';

import '../theme.dart';
import 'sunny_scene.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => NavigationBar(
    selectedIndex: currentIndex,
    onDestinationSelected: onSelected,
    height: 72,
    backgroundColor: context.colors.surface,
    indicatorColor: HomeColors.sun,
    destinations: const [
      NavigationDestination(icon: Icon(Icons.home_rounded), label: 'หน้าหลัก'),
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
      NavigationDestination(icon: Icon(Icons.person_rounded), label: 'โปรไฟล์'),
    ],
  );
}
