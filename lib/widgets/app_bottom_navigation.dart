import 'package:flutter/material.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({
    super.key,
    required this.currentIndex,
    required this.onSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
    currentIndex: currentIndex,
    onTap: onSelected,
    type: BottomNavigationBarType.fixed,
    backgroundColor: Colors.white,
    selectedItemColor: const Color(0xFF4657F5),
    unselectedItemColor: const Color(0xFF71809A),
    elevation: 10,
    items: const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        label: 'หน้าหลัก',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.menu_book_outlined),
        label: 'บทเรียน',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.emoji_events_outlined),
        label: 'รางวัล',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        label: 'โปรไฟล์',
      ),
    ],
  );
}
