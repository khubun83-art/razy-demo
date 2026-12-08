import 'package:flutter/material.dart';

import '../state/progress.dart';

class RewardsPage extends StatelessWidget {
  const RewardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final unlocked = progress.unlockedAchievements.map((a) => a.id).toSet();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'ปลดล็อกแล้ว ${unlocked.length} / ${achievements.length}',
          style: const TextStyle(fontSize: 16),
        ),
        const SizedBox(height: 12),
        for (final a in achievements)
          Card(
            color: const Color(0xFF2B3A55),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: unlocked.contains(a.id)
                    ? a.color
                    : const Color(0xFF475569),
                child: Icon(
                  unlocked.contains(a.id) ? a.icon : Icons.lock_rounded,
                  color: Colors.white,
                ),
              ),
              title: Text(a.title),
              subtitle: Text(a.description),
            ),
          ),
      ],
    );
  }
}
