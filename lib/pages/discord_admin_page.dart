import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/lang.dart';
import '../data/support_server.dart';
import '../data/templates.dart';
import '../state/community.dart';
import '../state/progress.dart';
import '../state/raffle.dart';
import '../state/stats.dart';
import '../theme.dart';
import '../widgets/smooth_page_route.dart';
import 'admin_hub_page.dart';
import 'admin_page.dart';
import 'app_settings_page.dart';
import 'ban_page.dart';
import 'blocks_page.dart';
import 'claims_page.dart';
import 'combine_page.dart';
import 'dev_portal_page.dart';
import 'donations_page.dart';
import 'raffle_page.dart';
import 'run_page.dart';
import 'server_setup_page.dart';
import 'survey_results_page.dart';
import 'token_page.dart';

void _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(SmoothPageRoute(page));

typedef _Item = (IconData, String, String, VoidCallback);

Widget _card(BuildContext context, _Item item) => Padding(
  padding: const EdgeInsets.only(bottom: 10),
  child: Container(
    decoration: cardDecoration(context),
    child: Material(
      type: MaterialType.transparency,
      child: ListTile(
        leading: Icon(item.$1, color: AppColors.accent),
        title: Text(item.$2),
        subtitle: Text(item.$3),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: item.$4,
      ),
    ),
  ),
);

/// The admin's tab: one box per kind of work; each opens its own page.
class DiscordAdminPage extends StatelessWidget {
  const DiscordAdminPage({super.key});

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

  List<Widget> _discord(BuildContext context) {
    final progress = ProgressScope.of(context);
    return [
      for (final item in <_Item>[
        (
          Icons.support_agent_rounded,
          'เซิร์ฟเวอร์ RazySupport',
          'สมัคร /faq /ticket กันสแปม ห้องอ่านอย่างเดียว',
          () {
            progress.saveProject('RazySupport server', supportBlocks());
            _open(context, RunPage(code: generatePython(supportBlocks())));
          },
        ),
        (
          Icons.build_rounded,
          'ตั้งเซิร์ฟเวอร์ (/setup)',
          'ห้อง ยศ /clear /ticket /ban',
          () => _open(context, const ServerSetupPage()),
        ),
        (
          Icons.cleaning_services_rounded,
          'บอทดูแลห้อง',
          'กันสแปม คำหยาบ ลิงก์ ห้องส่วนตัว',
          () => _open(context, const ServerSetupPage(care: true)),
        ),
        (
          Icons.dashboard_customize_rounded,
          'สร้างเทมเพลตรวม',
          'เปิดสวิตช์หลายแบบ ตั้งชื่อ แล้วสร้าง',
          () => _combine(context),
        ),
        for (final template in botTemplates.where((t) => t.adminOnly))
          (
            template.icon,
            template.title,
            template.text,
            () => _open(context, BlocksPage(blocks: template.build({}))),
          ),
        (
          Icons.key_rounded,
          'Token ของบอท',
          'บันทึกและเลือกบอทที่จะรัน',
          () => _open(context, const TokenPage()),
        ),
        (
          Icons.smart_toy_rounded,
          'ตั้งค่าบอทใน Discord',
          'สิทธิ์ ยศ และการชวนเข้าเซิร์ฟเวอร์',
          () => _open(context, const DevPortalPage()),
        ),
      ])
        _card(context, item),
      for (final name in progress.projectNames)
        ListTile(
          leading: const Icon(Icons.folder_rounded),
          title: Text(name),
          onTap: () => _open(
            context,
            BlocksPage(blocks: progress.loadProject(name) ?? []),
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = Firebase.apps.isEmpty
        ? null
        : FirebaseAuth.instance.currentUser;
    final name = user?.displayName ?? 'ผู้ดูแล';

    _Item group(
      IconData icon,
      String title,
      String text,
      List<Widget> Function(BuildContext) children,
    ) => (
      icon,
      title,
      text,
      () => _open(context, _AdminGroup(title: title, children: children)),
    );

    List<Widget> cards(BuildContext context, List<_Item> items) => [
      for (final item in items) _card(context, item),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final item in [
          group(
            Icons.forum_rounded,
            tr(context, 'ดูแล Discord', 'Discord'),
            'ตั้งเซิร์ฟเวอร์ ดูแลห้อง เทมเพลต Token',
            _discord,
          ),
          if (user != null) ...[
            (
              Icons.bar_chart_rounded,
              tr(context, 'สถิติ', 'Statistics'),
              'ผู้เรียน บทเรียน และความเห็น',
              () => _open(context, const AdminPage(load: loadAdminStats)),
            ),
            group(
              Icons.casino_rounded,
              tr(context, 'ชิงโชค', 'Prize draw'),
              'เปิดรอบ หมุนวงล้อ จ่ายรางวัล',
              (context) => cards(context, [
                (
                  Icons.casino_rounded,
                  'วงล้อและโค้ดรางวัล',
                  'เปิดรอบ หมุน และสร้างโค้ด',
                  () => _open(
                    context,
                    RafflePage(
                      store: FirestoreRaffle(),
                      uid: user.uid,
                      name: name,
                      admin: true,
                    ),
                  ),
                ),
                (
                  Icons.payments_rounded,
                  'ผู้ได้รางวัล',
                  'โอนแล้วแนบสลิปและฝากข้อความ',
                  () => _open(context, ClaimsPage(store: FirestoreRaffle())),
                ),
              ]),
            ),
            (
              Icons.assignment_rounded,
              tr(context, 'รายงาน', 'Reports'),
              'ผลความพึงพอใจ ค่าเฉลี่ย S.D.',
              () => _open(context, const SurveyResultsPage()),
            ),
            (
              Icons.gavel_rounded,
              tr(context, 'แบนผู้ใช้', 'Bans'),
              'ระงับหรือคืนสิทธิ์บัญชีในแอพ',
              () => _open(context, const BanPage()),
            ),
            group(
              Icons.code_rounded,
              tr(context, 'นักพัฒนา', 'Developers'),
              'ใบสมัคร สลิป และเทมเพลตรอตรวจ',
              (context) => [
                AdminReviews(
                  store: FirestoreCommunity(),
                  uid: user.uid,
                  name: name,
                ),
              ],
            ),
            (
              Icons.coffee_rounded,
              tr(context, 'โดเนท', 'Donations'),
              'ดูสลิปค่ากาแฟ',
              () => _open(context, const DonationsPage()),
            ),
            (
              Icons.settings_rounded,
              tr(context, 'ตั้งค่าแอป', 'App settings'),
              'ประกาศ ลิงก์ QR รับเงิน ค่า Dev',
              () => _open(context, const AppSettingsPage()),
            ),
          ],
        ])
          _card(context, item),
      ],
    );
  }
}

class _AdminGroup extends StatelessWidget {
  const _AdminGroup({required this.title, required this.children});

  final String title;
  final List<Widget> Function(BuildContext) children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: children(context),
      ),
    ),
  );
}
