import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/lang.dart';

const downloadUrl = 'https://github.com/khubun83-art/razy-demo/releases/latest';
const contactEmail = 'aichao.cn.co@gmail.com';
const communityTh = 'https://discord.gg/aBrfF5Grt';
const communityEn = 'https://discord.gg/YUJ2YAFE4';

/// A QR code to get the app, and how to reach us.
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  /// Opens [url], or copies [text] when nothing can open it.
  Future<void> _open(BuildContext context, String url, String text) async {
    final messenger = ScaffoldMessenger.of(context);
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // No app for it.
    }
    if (!opened) {
      await Clipboard.setData(ClipboardData(text: text));
      messenger.showSnackBar(SnackBar(content: Text('คัดลอกแล้ว: $text')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(tr(context, 'โหลดแอพและติดต่อ', 'Get the app and contact')),
    ),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            tr(context, 'ให้เพื่อนสแกนเพื่อโหลดแอพ', 'Scan to get the app'),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Center(
            // White behind it, so it scans in the dark theme too.
            child: QrImageView(
              data: downloadUrl,
              size: 220,
              backgroundColor: Colors.white,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.download_rounded),
            title: Text(tr(context, 'ลิงก์ดาวน์โหลด', 'Download link')),
            subtitle: const Text(downloadUrl),
            onTap: () => _open(context, downloadUrl, downloadUrl),
          ),
          ListTile(
            leading: const Icon(Icons.mail_rounded),
            title: const Text('Email'),
            subtitle: const Text(contactEmail),
            onTap: () => _open(context, 'mailto:$contactEmail', contactEmail),
          ),
          for (final (label, url) in const [
            ('RazySupport (ไทย)', communityTh),
            ('RazySupport (English)', communityEn),
          ])
            ListTile(
              leading: const Icon(Icons.forum_rounded),
              title: Text(label),
              subtitle: Text(url),
              onTap: () => _open(context, url, url),
            ),
        ],
      ),
    ),
  );
}
