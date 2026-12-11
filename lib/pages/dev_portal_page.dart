import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../theme.dart';
import '../widgets/primary_button.dart';

const devPortalUrl = 'https://discord.com/developers/applications';

const _steps = [
  (
    'สร้างแอป',
    'เปิด Developer Portal เข้าสู่ระบบ Discord แล้วกด New Application ตั้งชื่อบอท',
  ),
  (
    'เอา Token',
    'เมนู Bot กด Reset Token แล้ว Copy จะเห็นครั้งเดียว ใครได้ไปคุมบอทได้ ห้ามส่งในแชตหรือแคปหน้าจอ',
  ),
  (
    'เปิด Intents',
    'ในเมนู Bot เปิด Message Content Intent และ Server Members Intent แล้วกด Save',
  ),
  (
    'ชวนบอทเข้าเซิร์ฟเวอร์',
    'เมนู OAuth2 > URL Generator ติ๊ก bot และ applications.commands เลือกสิทธิ์ที่บอทต้องใช้ แล้วเปิดลิงก์ด้านล่างสุด',
  ),
  ('ใส่ Token ในแอป', 'โปรไฟล์ > Token ของบอท วาง Token แล้วกลับไปกดรันบอท'),
  (
    'ถ้า Token หลุด',
    'กลับมาที่เมนู Bot แล้วกด Reset Token อันเก่าจะใช้ไม่ได้ทันที',
  ),
];

/// How to get a bot from Discord, with a button to the real site.
class DevPortalPage extends StatelessWidget {
  const DevPortalPage({super.key});

  Future<void> _open(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(devPortalUrl),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // No browser to hand it to.
    }
    if (!opened) {
      await Clipboard.setData(const ClipboardData(text: devPortalUrl));
      messenger.showSnackBar(
        const SnackBar(content: Text('เปิดไม่ได้ คัดลอกลิงก์ให้แล้ว')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('สร้างบอทใน Discord')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          PrimaryButton(
            label: 'เปิด Developer Portal',
            onPressed: () => _open(context),
          ),
          const SizedBox(height: 16),
          for (final (i, (title, text)) in _steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: cardDecoration(context),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.accent,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          Text(text),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
