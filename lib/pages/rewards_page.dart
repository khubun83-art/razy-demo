import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../theme.dart';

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
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: .9,
          children: [
            for (final a in achievements)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: cardDecoration(
                  context,
                  border: unlocked.contains(a.id) ? a.color : null,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: unlocked.contains(a.id)
                          ? a.color
                          : context.colors.surfaceHigh,
                      child: Icon(
                        unlocked.contains(a.id) ? a.icon : Icons.lock_rounded,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(a.title, textAlign: TextAlign.center),
                    Text(
                      a.description,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: TextStyle(
                        color: context.colors.muted,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
