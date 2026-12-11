import 'dart:convert';

import 'package:flutter/material.dart';

import '../state/app_config.dart';
import '../state/community.dart';
import '../widgets/payment_section.dart';
import '../state/raffle.dart';
import '../widgets/primary_button.dart';

/// The admin's settings for the whole app, saved in the database.
class AppSettingsPage extends StatefulWidget {
  const AppSettingsPage({super.key});

  @override
  State<AppSettingsPage> createState() => _AppSettingsPageState();
}

class _AppSettingsPageState extends State<AppSettingsPage> {
  late final _values = <String, String>{
    for (final e in appConfig.toMap().entries) e.key: '${e.value}',
  };
  String _news = '';
  String _payment = '';
  bool _loading = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    await loadAppConfig();
    try {
      _news = await FirestoreRaffle().news();
      _payment = await FirestoreCommunity().payment();
    } catch (_) {
      // Saving will report the problem.
    }
    if (!mounted) return;
    setState(() {
      for (final e in appConfig.toMap().entries) {
        _values[e.key] = '${e.value}';
      }
      _loading = false;
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    var text = 'บันทึกแล้ว';
    final bad = [
      for (final k in const ['communityTh', 'communityEn', 'download'])
        if (!_values[k]!.trim().startsWith('https://')) k,
    ];
    if (bad.isNotEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('ลิงก์ต้องขึ้นต้นด้วย https://')),
      );
      setState(() => _busy = false);
      return;
    }
    try {
      await saveAppConfig(
        AppConfig.fromMap({
          ..._values,
          'welcomeBonus': int.tryParse(_values['welcomeBonus']!.trim()),
        }),
      );
      await FirestoreRaffle().setNews(_news.trim());
      await FirestoreCommunity().setPayment(_payment.trim());
    } catch (e) {
      text = 'บันทึกไม่สำเร็จ: ${e.toString().split('\n').first} '
          '(ตรวจว่า Publish กฎ Firestore ล่าสุดแล้ว และบัญชีเป็นแอดมิน)';
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
    if (mounted) setState(() => _busy = false);
  }

  /// Saved at once, separately from the other settings.
  Future<void> _attach(String method) async {
    final messenger = ScaffoldMessenger.of(context);
    var text = 'แนบ QR แล้ว';
    try {
      final image = await pickPicture(700);
      if (image == null) return;
      await FirestoreCommunity().setPayQr(method, base64Encode(image));
    } catch (_) {
      text = 'แนบไม่สำเร็จ ลองรูปที่เล็กลง และตรวจกฎ Firestore';
    }
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }

  Widget _field(String label, String value, ValueChanged<String> onChanged) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextFormField(
          initialValue: value,
          onChanged: onChanged,
          decoration: InputDecoration(labelText: label),
        ),
      );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ตั้งค่าแอพ')),
    body: SafeArea(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _field('ประกาศบนหน้าแรก', _news, (v) => _news = v),
                for (final (key, label) in const [
                  ('email', 'อีเมลติดต่อ'),
                  ('communityTh', 'ลิงก์ Discord ไทย'),
                  ('communityEn', 'ลิงก์ Discord อังกฤษ'),
                  ('download', 'ลิงก์โหลดแอพ (QR)'),
                  ('devPrice', 'ค่าสมัคร Dev'),
                  ('welcomeBonus', 'เหรียญต้อนรับบัญชีใหม่'),
                ])
                  _field(label, _values[key]!, (v) => _values[key] = v),
                _field(
                  'ชื่อผู้รับเงิน (ตามที่ขึ้นในสลิป)',
                  _payment,
                  (v) => _payment = v,
                ),
                PrimaryButton(label: 'บันทึก', onPressed: _busy ? null : _save),
                const Divider(height: 32),
                const Text('QR รับเงินค่า Dev'),
                for (final m in payMethods.entries)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.qr_code_2_rounded),
                      label: Text('แนบ QR ${m.value}'),
                      onPressed: () => _attach(m.key),
                    ),
                  ),
              ],
            ),
    ),
  );
}
