import 'package:flutter/material.dart';

import '../state/progress.dart';
import '../widgets/course_picker.dart';
import '../widgets/lesson_path.dart';

const _ink = Color(0xFF15213A);
const _page = Color(0xFFF4F6FC);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    return ColoredBox(
      color: _page,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            decoration: const BoxDecoration(
              color: _ink,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Image.asset(
                      'image/Friendly blue-purple robot on transparency.png',
                      width: 48,
                      height: 48,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'สวัสดี 👋',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            progress.studiedToday
                                ? 'วันนี้เรียนแล้ว เก่งมาก!'
                                : 'เรียนสักบทเพื่อรักษาสถิติต่อเนื่อง',
                            style: const TextStyle(
                              color: Color(0xFFCFD7E7),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _LevelCard(progress: progress),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                _Stat(
                  icon: Icons.local_fire_department_rounded,
                  color: const Color(0xFFEF6C00),
                  label: 'ต่อเนื่อง',
                  value: '${progress.streak} วัน',
                ),
                const SizedBox(width: 10),
                _Stat(
                  icon: Icons.favorite_rounded,
                  color: const Color(0xFFF43F5E),
                  label: 'หัวใจ',
                  value: '${progress.hearts}/${LearnerProgress.maxHearts}',
                ),
                const SizedBox(width: 10),
                _Stat(
                  icon: Icons.bolt_rounded,
                  color: const Color(0xFFF59E0B),
                  label: 'XP รวม',
                  value: '${progress.xp}',
                ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 20, 16, 12),
            child: CoursePicker(),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
            child: LessonPath(course: progress.course),
          ),
        ],
      ),
    );
  }
}

class _LevelCard extends StatelessWidget {
  const _LevelCard({required this.progress});

  final LearnerProgress progress;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Text(
              'เลเวล ${progress.level}',
              style: const TextStyle(
                color: _ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            const Spacer(),
            Text(
              '${progress.xpIntoLevel} / ${LearnerProgress.xpPerLevel} XP',
              style: const TextStyle(color: _ink, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: progress.xpIntoLevel / LearnerProgress.xpPerLevel,
            minHeight: 9,
            color: const Color(0xFF8D36F2),
            backgroundColor: const Color(0xFFE2E8F0),
          ),
        ),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDCE3F2)),
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          Text(
            value,
            style: const TextStyle(
              color: _ink,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(label, style: const TextStyle(color: _ink, fontSize: 11)),
        ],
      ),
    ),
  );
}
