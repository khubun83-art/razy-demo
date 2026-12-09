import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/challenges.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'blocks_page.dart';
import 'challenges_page.dart';
import 'run_page.dart';

/// The "make a bot" tab: choose blocks or code, each on its own page.
class CreatePage extends StatefulWidget {
  const CreatePage({super.key});

  @override
  State<CreatePage> createState() => _CreatePageState();
}

class _CreatePageState extends State<CreatePage> {
  // Held here so leaving the block page does not throw the blocks away.
  // The saved draft comes back when the app is opened again.
  late final List<TriggerBlock> _blocks =
      ProgressScope.read(context).draft ??
      [
        TriggerBlock(
          TriggerType.command,
          actions: [ActionBlock(ActionType.send)],
        ),
      ];

  void _open(Widget page) => Navigator.of(context).push(SmoothPageRoute(page));

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      Text('อยากสร้างบอทแบบไหน', style: TextStyle(color: context.colors.muted)),
      const SizedBox(height: 14),
      _choice(
        icon: Icons.extension_rounded,
        color: const Color(0xFFB45309),
        title: 'ต่อบล็อก',
        text: 'ลากบล็อกมาต่อกัน ไม่ต้องพิมพ์โค้ด',
        onTap: () => _open(BlocksPage(blocks: _blocks)),
      ),
      const SizedBox(height: 18),
      _choice(
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFF0F766E),
        title: 'ด่านฝึกต่อบล็อก',
        text:
            'ทำแล้ว ${ProgressScope.of(context).challengesDone}/${challenges.length} ด่าน ได้ XP ทุกด่าน',
        onTap: () => _open(const ChallengesPage()),
      ),
      const SizedBox(height: 18),
      _choice(
        icon: Icons.code_rounded,
        color: const Color(0xFF4F46E5),
        title: 'เขียนโค้ด',
        text: 'เขียน discord.py แล้วรันบอทในมือถือ',
        onTap: () => _open(const RunPage()),
      ),
      const SizedBox(height: 28),
      // A friendly note under the choices instead of an empty screen.
      Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(
            'image/Friendly blue-purple robot on transparency.png',
            width: 64,
            height: 64,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'เริ่มจาก "ต่อบล็อก" ถ้ายังไม่เคยเขียนโค้ด แล้วค่อยลองเขียนเองทีหลัง',
              style: TextStyle(color: context.colors.muted, height: 1.5),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _choice({
    required IconData icon,
    required Color color,
    required String title,
    required String text,
    required VoidCallback onTap,
  }) => Semantics(
    button: true,
    child: GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.darken(color),
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 48, color: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.white, fontSize: 22),
                  ),
                  Text(text, style: const TextStyle(color: Colors.white)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: Colors.white),
          ],
        ),
      ),
    ),
  );
}
