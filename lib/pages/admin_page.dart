import 'package:flutter/material.dart';

import '../data/admin_stats.dart';
import '../data/courses.dart';
import '../theme.dart';

/// Numbers about all learners and the survey answers, for admins.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key, required this.load});

  final Future<AdminStats> Function() load;

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late Future<AdminStats> _stats = widget.load();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('สถิติผู้ดูแล'),
      actions: [
        IconButton(
          tooltip: 'โหลดใหม่',
          onPressed: () => setState(() => _stats = widget.load()),
          icon: const Icon(Icons.refresh_rounded),
        ),
      ],
    ),
    body: FutureBuilder<AdminStats>(
      future: _stats,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'อ่านสถิติไม่ได้ ต้องเป็นผู้ดูแลที่ตั้งค่าไว้ใน Firebase และต่ออินเทอร์เน็ต',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return _body(context, snapshot.data!);
      },
    ),
  );

  Widget _tile(BuildContext context, String label, String value) => Container(
    width: 150,
    padding: const EdgeInsets.all(14),
    decoration: cardDecoration(context),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(fontSize: 24)),
        Text(
          label,
          style: TextStyle(color: context.colors.muted, fontSize: 12),
        ),
      ],
    ),
  );

  Widget _body(BuildContext context, AdminStats s) {
    final top = s.ratingCounts.fold(0, (a, b) => a > b ? a : b);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _tile(context, 'ผู้เรียนทั้งหมด', '${s.learners}'),
            _tile(context, 'เรียนวันนี้', '${s.activeToday}'),
            _tile(context, 'XP รวม', '${s.totalXp}'),
            _tile(context, 'XP เฉลี่ยต่อคน', s.averageXp.toStringAsFixed(1)),
            _tile(context, 'บทที่จบรวม', '${s.lessons}'),
          ],
        ),
        const SizedBox(height: 20),
        const Text('บทที่จบแยกตามคอร์ส', style: TextStyle(fontSize: 17)),
        for (final course in courses)
          ListTile(
            dense: true,
            leading: Icon(course.icon, color: course.color),
            title: Text(course.name),
            trailing: Text('${s.byCourse[course.id] ?? 0}'),
          ),
        const SizedBox(height: 20),
        const Text('ความพึงพอใจ', style: TextStyle(fontSize: 17)),
        const SizedBox(height: 8),
        if (s.averageRating == null)
          const Text('ยังไม่มีคนตอบแบบสอบถาม')
        else ...[
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.yellow, size: 32),
              const SizedBox(width: 6),
              Text(
                s.averageRating!.toStringAsFixed(1),
                style: const TextStyle(fontSize: 28),
              ),
              Text('  จาก ${s.answers} คน'),
            ],
          ),
          for (var i = 5; i >= 1; i--)
            Row(
              children: [
                SizedBox(width: 28, child: Text('$i ★')),
                Expanded(
                  child: LinearProgressIndicator(
                    value: top == 0 ? 0 : s.ratingCounts[i - 1] / top,
                    color: AppColors.yellow,
                    backgroundColor: context.colors.surfaceHigh,
                  ),
                ),
                SizedBox(
                  width: 36,
                  child: Text(
                    '${s.ratingCounts[i - 1]}',
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
        ],
        const SizedBox(height: 20),
        const Text('ความเห็นล่าสุด', style: TextStyle(fontSize: 17)),
        if (s.comments.isEmpty) const Text('ยังไม่มีข้อความ'),
        for (final c in s.comments.take(30))
          ListTile(
            dense: true,
            leading: Text('${c.rating} ★'),
            title: Text(c.text),
            subtitle: Text(c.at.length >= 10 ? c.at.substring(0, 10) : c.at),
          ),
      ],
    );
  }
}
