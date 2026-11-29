import 'package:flutter/material.dart';

const _ink = Color(0xFF15213A);
const _blue = Color(0xFF4657F5);
const _page = Color(0xFFF4F6FC);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: _page,
    child: ListView(
      padding: EdgeInsets.zero,
      children: const [
        _HomeHeader(),
        SizedBox(height: 14),
        _StatsRow(),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
          child: Text(
            'เส้นทางการเรียนรู้',
            style: TextStyle(
              color: _ink,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        _LearningPath(),
        SizedBox(height: 20),
      ],
    ),
  );
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
    decoration: const BoxDecoration(
      color: _ink,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white70, width: 1.5),
                gradient: const LinearGradient(
                  colors: [Color(0xFF6678FF), Color(0xFF9D63F5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: const Icon(
                Icons.person_rounded,
                color: Colors.white,
                size: 29,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'สวัสดี 👋',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'พร้อมเรียนรู้สิ่งใหม่วันนี้ไหม?',
                    style: TextStyle(color: Color(0xFFCFD7E7), fontSize: 12),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () =>
                  _showDemoMessage(context, 'ยังไม่มีการแจ้งเตือนใหม่'),
              tooltip: 'การแจ้งเตือน',
              icon: const Icon(Icons.notifications_none, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 18),
        const _LevelCard(),
      ],
    ),
  );
}

class _LevelCard extends StatelessWidget {
  const _LevelCard();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(15, 12, 15, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [
        BoxShadow(
          color: Color(0x22000000),
          blurRadius: 14,
          offset: Offset(0, 5),
        ),
      ],
    ),
    child: Column(
      children: [
        const Row(
          children: [
            Text(
              'เลเวล 1',
              style: TextStyle(
                color: _ink,
                fontWeight: FontWeight.w700,
                fontSize: 16,
              ),
            ),
            Spacer(),
            Text(
              '0 / 600 XP',
              style: TextStyle(
                color: _ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: const LinearProgressIndicator(
            value: 0,
            minHeight: 9,
            backgroundColor: Color(0xFFDCE2F2),
            color: _blue,
          ),
        ),
      ],
    ),
  );
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Row(
      children: const [
        Expanded(
          child: _StatCard(
            emoji: '🔥',
            label: 'สตรีคต่อเนื่อง',
            value: '0 วัน',
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: _StatCard(emoji: '⭐', label: 'บทเรียนที่เรียน', value: '0 บท'),
        ),
      ],
    ),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.emoji,
    required this.label,
    required this.value,
  });
  final String emoji;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    height: 70,
    padding: const EdgeInsets.symmetric(horizontal: 10),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(
          color: Color(0x100E2150),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(emoji, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 8),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFF7A8498), fontSize: 10),
              ),
              Text(
                value,
                style: const TextStyle(
                  color: _ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _LearningPath extends StatelessWidget {
  const _LearningPath();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Column(
      children: [
        _CourseCard(
          icon: Icons.smart_toy_rounded,
          iconColor: const Color(0xFF5865F2),
          title: 'สร้าง Discord Bot',
          subtitle: 'ด้วยภาษา Python',
          progress: 0,
          progressLabel: '0%',
          unlocked: true,
          onTap: () =>
              _showDemoMessage(context, 'เดโม: กำลังเปิดบทเรียน Discord Bot'),
        ),
        const SizedBox(height: 10),
        _CourseCard(
          icon: Icons.terminal_rounded,
          iconColor: const Color(0xFF64748B),
          title: 'จัดการคำสั่ง (Command)',
          subtitle: 'และ Event',
          locked: true,
          onTap: () => _showDemoMessage(
            context,
            'บทเรียนนี้จะปลดล็อกเมื่อเรียนบทก่อนหน้าจบ',
          ),
        ),
        const SizedBox(height: 10),
        _CourseCard(
          icon: Icons.storage_rounded,
          iconColor: const Color(0xFF64748B),
          title: 'ระบบฐานข้อมูล',
          subtitle: 'และการเก็บข้อมูล',
          locked: true,
          onTap: () => _showDemoMessage(
            context,
            'บทเรียนนี้จะปลดล็อกเมื่อเรียนบทก่อนหน้าจบ',
          ),
        ),
      ],
    ),
  );
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    this.progress,
    this.progressLabel,
    this.unlocked = false,
    this.locked = false,
    required this.onTap,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final double? progress;
  final String? progressLabel;
  final bool unlocked;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: unlocked
        ? const Color(0xFFE8F8F2)
        : Colors.white.withValues(alpha: .78),
    borderRadius: BorderRadius.circular(17),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: unlocked ? const Color(0xFFB7E9D2) : const Color(0xFFDCE3F2),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: iconColor,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icon, color: Colors.white, size: 27),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: _ink,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _ink, fontSize: 12),
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 7,
                              backgroundColor: const Color(0xFFD4E1E2),
                              color: const Color(0xFF19A765),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          progressLabel ?? '',
                          style: const TextStyle(
                            color: _ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              locked ? Icons.lock_outline_rounded : Icons.chevron_right_rounded,
              color: locked ? const Color(0xFF71809A) : const Color(0xFF188D51),
            ),
          ],
        ),
      ),
    ),
  );
}

void _showDemoMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
}
