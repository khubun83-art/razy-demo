import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/templates.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'blocks_page.dart';
import 'combine_page.dart';
import 'dev_portal_page.dart';
import 'server_setup_page.dart';
import 'token_page.dart';

/// The admin's tab: looking after a Discord server, and nothing else.
class DiscordAdminPage extends StatelessWidget {
  const DiscordAdminPage({super.key});

  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(SmoothPageRoute(page));

  /// Combined or saved bots open in the block builder to check and run.
  Future<void> _combine(BuildContext context) async {
    final navigator = Navigator.of(context);
    final blocks = await navigator.push<List<TriggerBlock>>(
      MaterialPageRoute(builder: (_) => const CombinePage(admin: true)),
    );
    if (blocks != null) {
      navigator.push(SmoothPageRoute(BlocksPage(blocks: blocks)));
    }
  }

  Widget _item(
    BuildContext context,
    IconData icon,
    String title,
    String text,
    VoidCallback onTap,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Container(
      decoration: cardDecoration(context),
      child: Material(
        type: MaterialType.transparency,
        child: ListTile(
          leading: Icon(icon, color: AppColors.accent),
          title: Text(title),
          subtitle: Text(text),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final progress = ProgressScope.of(context);
    final care = botTemplates.where((t) => t.adminOnly);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _item(
          context,
          Icons.build_rounded,
          'ตั้งเซิร์ฟเวอร์ (/setup)',
          'ห้องคำสั่ง ห้องรับยศ /clear /ticket',
          () => _open(context, const ServerSetupPage()),
        ),
        _item(
          context,
          Icons.dashboard_customize_rounded,
          'สร้างเทมเพลตรวม',
          'เปิดสวิตช์หลายแบบ ตั้งชื่อ แล้วสร้าง',
          () => _combine(context),
        ),
        for (final template in care)
          _item(
            context,
            template.icon,
            template.title,
            template.text,
            () => _open(context, BlocksPage(blocks: template.build({}))),
          ),
        _item(
          context,
          Icons.key_rounded,
          'Token ของบอท',
          'บันทึกและเลือกบอทที่จะรัน',
          () => _open(context, const TokenPage()),
        ),
        _item(
          context,
          Icons.smart_toy_rounded,
          'ตั้งค่าบอทใน Discord',
          'สิทธิ์ ยศ และการชวนเข้าเซิร์ฟเวอร์',
          () => _open(context, const DevPortalPage()),
        ),
        if (progress.projectNames.isNotEmpty) const Text('บอทที่สร้างไว้'),
        for (final name in progress.projectNames)
          ListTile(
            leading: const Icon(Icons.folder_rounded),
            title: Text(name),
            onTap: () => _open(
              context,
              BlocksPage(blocks: progress.loadProject(name) ?? []),
            ),
          ),
      ],
    );
  }
}
