import 'package:flutter/material.dart';

import '../data/admin_stats.dart';
import '../data/courses.dart';
import '../theme.dart';
import '../widgets/bar_chart.dart';

/// Numbers about all learners and the survey answers, for admins.
class AdminPage extends StatefulWidget {
  const AdminPage({super.key, required this.load});

  final Future<AdminStats> Function() load;

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late Future<AdminStats> _stats = widget.load();
  String? _kind;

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

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(text, style: const TextStyle(fontSize: 17)),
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
    final shown = [
      for (final c in s.comments)
        if (_kind == null || c.kind == _kind) c,
    ];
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
        _section('ผู้เรียนแบ่งตาม XP (คน)'),
        BarChart(labels: xpBucketLabels, values: s.xpBuckets, unit: 'คน'),
        _section('บทที่จบแยกตามคอร์ส'),
        BarChart(
          labels: [for (final c in courses) c.name],
          values: [for (final c in courses) s.byCourse[c.id] ?? 0],
          unit: 'บท',
        ),
        _section('ความพึงพอใจ'),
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
          const SizedBox(height: 8),
          BarChart(
            labels: const ['1 ★', '2 ★', '3 ★', '4 ★', '5 ★'],
            values: s.ratingCounts,
            unit: 'คน',
          ),
        ],
        _section('ความเห็นแบ่งตามเรื่อง'),
        BarChart(
          labels: [for (final k in feedbackKinds.values) k],
          values: [for (final k in feedbackKinds.keys) s.kindCounts[k] ?? 0],
          unit: 'ข้อความ',
        ),
        _section('ความเห็นล่าสุด'),
        Wrap(
          spacing: 8,
          children: [
            ChoiceChip(
              label: const Text('ทั้งหมด'),
              selected: _kind == null,
              onSelected: (_) => setState(() => _kind = null),
            ),
            for (final entry in feedbackKinds.entries)
              ChoiceChip(
                label: Text(entry.value),
                selected: _kind == entry.key,
                onSelected: (_) => setState(() => _kind = entry.key),
              ),
          ],
        ),
        if (shown.isEmpty) const Text('ยังไม่มีข้อความ'),
        for (final c in shown.take(30))
          ListTile(
            dense: true,
            leading: Text('${c.rating} ★'),
            title: Text(c.text),
            subtitle: Text(
              '${feedbackKinds[c.kind]} • '
              '${c.at.length >= 10 ? c.at.substring(0, 10) : c.at}',
            ),
          ),
      ],
    );
  }
}
