import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/challenges.dart';
import '../data/lang.dart';
import '../data/templates.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'blocks_page.dart';
import 'challenges_page.dart';
import 'combine_page.dart';
import 'run_page.dart';
import 'dev_apply_page.dart';
import '../state/community.dart';
import 'server_setup_page.dart';
import 'templates_page.dart';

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

  /// The developer application's status; null before applying.
  String? _rank;

  bool get _signedIn =>
      Firebase.apps.isNotEmpty && FirebaseAuth.instance.currentUser != null;

  @override
  void initState() {
    super.initState();
    _loadRank();
  }

  Future<void> _loadRank() async {
    if (!_signedIn) return;
    try {
      final found = await FirestoreCommunity().application(
        FirebaseAuth.instance.currentUser!.uid,
      );
      if (mounted) setState(() => _rank = found?.status);
    } catch (_) {
      // Offline: shown as not applied.
    }
  }

  Future<void> _developer() async {
    final user = FirebaseAuth.instance.currentUser!;
    await Navigator.of(context).push(
      SmoothPageRoute(
        DevApplyPage(
          store: FirestoreCommunity(),
          uid: user.uid,
          account: user.email ?? user.uid,
        ),
      ),
    );
    await _loadRank();
  }

  Future<void> _useTemplate() async {
    final chosen = await Navigator.of(context).push<List<TriggerBlock>>(
      MaterialPageRoute(builder: (_) => const TemplatesPage()),
    );
    if (chosen != null) await _use(chosen);
  }

  /// Puts [chosen] in the builder, asking before dropping what is there.
  Future<void> _use(List<TriggerBlock> chosen) async {
    if (!mounted) return;
    if (_blocks.isNotEmpty) {
      final replace = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            tr(context, 'แทนบล็อกที่ต่อไว้?', 'Replace your blocks?'),
          ),
          content: Text(
            tr(
              context,
              'ถ้าอยากเก็บของเดิม ให้บันทึกเป็นโปรเจกต์ก่อน',
              'Save them as a project first to keep them',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(tr(context, 'ยกเลิก', 'Cancel')),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(tr(context, 'แทนที่', 'Replace')),
            ),
          ],
        ),
      );
      if (replace != true || !mounted) return;
    }
    _blocks
      ..clear()
      ..addAll(chosen);
    _open(BlocksPage(blocks: _blocks));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
    children: [
      Text(
        tr(context, 'อยากสร้างบอทแบบไหน', 'What kind of bot?'),
        style: TextStyle(color: context.colors.muted),
      ),
      const SizedBox(height: 14),
      _choice(
        icon: Icons.extension_rounded,
        color: AppColors.accent,
        title: tr(context, 'ต่อบล็อก', 'Block builder'),
        text: tr(
          context,
          'ลากบล็อกมาต่อกัน ไม่ต้องพิมพ์โค้ด',
          'Drag blocks together, no typing',
        ),
        onTap: () => _open(BlocksPage(blocks: _blocks)),
      ),
      const SizedBox(height: 12),
      _choice(
        icon: Icons.build_rounded,
        color: const Color(0xFF7C2D12),
        title: tr(context, 'ตั้งเซิร์ฟเวอร์ (/setup)', 'Server setup (/setup)'),
        text: tr(
          context,
          'เปิดสวิตช์ รันบอท แล้วให้บอทสร้างห้องและยศ',
          'Flip switches, run, and the bot builds rooms and roles',
        ),
        onTap: () => _open(const ServerSetupPage()),
      ),
      const SizedBox(height: 12),
      _choice(
        icon: Icons.dashboard_customize_rounded,
        color: const Color(0xFFB45309),
        title: tr(context, 'เทมเพลตบอท', 'Bot templates'),
        text: tr(
          context,
          'ช่วยเหลือ เกม รับยศ ต้อนรับ แก้แค่ชื่อ ห้อง ยศ',
          'Help, games, roles, welcome: edit name, room, role',
        ),
        onTap: _useTemplate,
      ),
      if (_rank == 'approved') ...[
        const SizedBox(height: 12),
        _choice(
          icon: Icons.workspace_premium_rounded,
          color: const Color(0xFF854D0E),
          title: tr(context, 'ส่งเทมเพลตของฉัน', 'Publish my template'),
          text: tr(
            context,
            'ยศนักพัฒนา: ส่งบล็อกหรือโค้ดให้คนอื่นใช้',
            'Developer: share your blocks or code',
          ),
          onTap: _developer,
        ),
      ],
      const SizedBox(height: 12),
      _choice(
        icon: Icons.emoji_events_rounded,
        color: const Color(0xFF0F766E),
        title: tr(context, 'ด่านฝึกต่อบล็อก', 'Block challenges'),
        text:
            'ทำแล้ว ${ProgressScope.of(context).challengesDone}/${challenges.length} ด่าน ได้ XP ทุกด่าน',
        onTap: () => _open(const ChallengesPage()),
      ),
      const SizedBox(height: 12),
      _choice(
        icon: Icons.code_rounded,
        color: const Color(0xFF2563EB),
        title: tr(context, 'เขียนโค้ด', 'Write code'),
        text: tr(
          context,
          'เขียน discord.py แล้วรันบอทในมือถือ',
          'Write discord.py and run it on your phone',
        ),
        onTap: () => _open(const RunPage()),
      ),
      ..._saved(),
      const SizedBox(height: 24),
      Text(tr(context, 'เทมเพลต', 'Templates'), style: TextStyle(fontSize: 17)),
      ListTile(
        contentPadding: EdgeInsets.zero,
        leading: const Icon(
          Icons.dashboard_customize_rounded,
          color: AppColors.accent,
        ),
        title: Text(tr(context, 'รวมหลายเทมเพลต (Mix)', 'Mix templates')),
        subtitle: Text(
          tr(
            context,
            'เปิดสวิตช์หลายแบบ แล้วสร้างเป็นบอทเดียว',
            'Switch several on and build one bot',
          ),
        ),
        onTap: () async {
          final chosen = await Navigator.of(context).push<List<TriggerBlock>>(
            MaterialPageRoute(builder: (_) => const CombinePage()),
          );
          if (chosen != null) await _use(chosen);
        },
      ),
      for (final template in botTemplates.where((t) => !t.adminOnly))
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(template.icon, color: AppColors.accent),
          title: Text(template.title),
          subtitle: Text(template.text),
          onTap: () async {
            final chosen = await fillTemplate(context, template);
            if (chosen != null) await _use(chosen);
          },
        ),
      if (_signedIn && _rank != 'approved')
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.workspace_premium_rounded),
          title: Text(
            tr(context, 'อยากแชร์เทมเพลตของคุณ?', 'Want to share templates?'),
          ),
          subtitle: Text(switch (_rank) {
            'pending' => tr(context, 'ใบสมัครรออนุมัติ', 'Waiting for review'),
            'accepted' => tr(
              context,
              'ผ่านแล้ว รอจ่ายเงิน',
              'Accepted, pay now',
            ),
            'paid' => tr(context, 'รอตรวจสลิป', 'Checking your slip'),
            _ => tr(context, 'สมัครเป็นนักพัฒนา', 'Apply as a developer'),
          }),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: _developer,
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
              tr(
                context,
                'เริ่มจาก "ต่อบล็อก" ถ้ายังไม่เคยเขียนโค้ด แล้วค่อยลองเขียนเองทีหลัง',
                'New to code? Start with the block builder',
              ),
              style: TextStyle(color: context.colors.muted, height: 1.5),
            ),
          ),
        ],
      ),
    ],
  );

  /// The learner's saved bots, newest last.
  List<Widget> _saved() {
    final progress = ProgressScope.of(context);
    return [
      const SizedBox(height: 24),
      Text(
        tr(context, 'สิ่งที่สร้างไว้', 'Saved bots'),
        style: TextStyle(fontSize: 17),
      ),
      if (progress.projectNames.isEmpty)
        Text(
          tr(
            context,
            'ยังไม่มี กดรูปแผ่นดิสก์ในหน้าต่อบล็อกเพื่อบันทึก',
            'None yet. Tap the disk icon in the builder to save',
          ),
          style: TextStyle(color: context.colors.muted, fontSize: 13),
        ),
      for (final name in progress.projectNames)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.folder_rounded),
          title: Text(name),
          onTap: () => _use(progress.loadProject(name) ?? []),
        ),
    ];
  }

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
        padding: const EdgeInsets.all(18),
        decoration: cardDecoration(context),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 26, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    text,
                    style: TextStyle(color: context.colors.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: context.colors.muted),
          ],
        ),
      ),
    ),
  );
}
