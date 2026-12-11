import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/lang.dart';
import '../data/templates.dart';
import '../state/community.dart';
import '../state/progress.dart';
import '../state/raffle.dart';
import 'app_settings_page.dart';
import 'claims_page.dart';
import 'survey_results_page.dart';
import 'raffle_page.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'admin_hub_page.dart';
import 'blocks_page.dart';
import 'combine_page.dart';
import 'dev_portal_page.dart';
import 'server_setup_page.dart';
import 'token_page.dart';

/// The admin's tab: the Discord server and the app, in groups.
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

  Widget _group(String title) => Padding(
    padding: const EdgeInsets.only(top: 8, bottom: 10),
    child: Text(title, style: const TextStyle(fontSize: 17)),
  );

  Widget _item(
    BuildContext context,
    IconData icon,
    String title,
    String text,
    VoidCallback onTap,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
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
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _group(tr(context, 'เซิร์ฟเวอร์ Discord', 'Discord server')),
        _item(
          context,
          Icons.build_rounded,
          tr(context, 'ตั้งเซิร์ฟเวอร์ (/setup)', 'Server setup (/setup)'),
          'ห้อง ยศ /clear /ticket',
          () => _open(context, const ServerSetupPage()),
        ),
        _item(
          context,
          Icons.cleaning_services_rounded,
          tr(context, 'บอทดูแลห้อง', 'Room care bot'),
          'กันสแปม คำหยาบ ลิงก์ ห้องส่วนตัว',
          () => _open(context, const ServerSetupPage(care: true)),
        ),
        _group(tr(context, 'เทมเพลต', 'Templates')),
        _item(
          context,
          Icons.dashboard_customize_rounded,
          'สร้างเทมเพลตรวม',
          'เปิดสวิตช์หลายแบบ ตั้งชื่อ แล้วสร้าง',
          () => _combine(context),
        ),
        for (final template in botTemplates.where((t) => t.adminOnly))
          _item(
            context,
            template.icon,
            template.title,
            template.text,
            () => _open(context, BlocksPage(blocks: template.build({}))),
          ),
        for (final name in progress.projectNames)
          ListTile(
            leading: const Icon(Icons.folder_rounded),
            title: Text(name),
            onTap: () => _open(
              context,
              BlocksPage(blocks: progress.loadProject(name) ?? []),
            ),
          ),
        _group(tr(context, 'บอทและ Token', 'Bot and tokens')),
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
        if (user != null) ...[
          _group(tr(context, 'ตั้งค่าแอป', 'App settings')),
          _item(
            context,
            Icons.settings_rounded,
            'ตั้งค่าแอพ',
            'ประกาศ ลิงก์ อีเมล ค่า Dev เหรียญต้อนรับ',
            () => _open(context, const AppSettingsPage()),
          ),
          _item(
            context,
            Icons.payments_rounded,
            'คำขอรับรางวัล',
            'ดูเบอร์ที่ต้องโอน แล้วกดว่าส่งแล้ว',
            () => _open(context, ClaimsPage(store: FirestoreRaffle())),
          ),
          _item(
            context,
            Icons.insights_rounded,
            'ผลความพึงพอใจ',
            'ค่าเฉลี่ย S.D. และแก้คำถาม',
            () => _open(context, const SurveyResultsPage()),
          ),
          _item(
            context,
            Icons.casino_rounded,
            'กิจกรรมวงล้อ',
            'เปิดรอบ หมุน และสร้างโค้ดรางวัล',
            () => _open(
              context,
              RafflePage(
                store: FirestoreRaffle(),
                uid: user.uid,
                name: user.displayName ?? 'ผู้ดูแล',
                admin: true,
              ),
            ),
          ),
          _group(tr(context, 'ผู้ใช้และแอป', 'Users and app')),
          AdminReviews(
            store: FirestoreCommunity(),
            uid: user.uid,
            name: user.displayName ?? 'ผู้ดูแล',
          ),
        ],
      ],
    );
  }
}
