import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../widgets/primary_button.dart';

/// Terms of use. With [onAccept] the learner must agree to go on.
class TermsPage extends StatefulWidget {
  const TermsPage({super.key, this.onAccept, this.developer = false});

  final VoidCallback? onAccept;
  final bool developer;

  @override
  State<TermsPage> createState() => _TermsPageState();
}

class _TermsPageState extends State<TermsPage> {
  bool _agreed = false;

  static const _th = [
    'แอพเก็บอีเมล ชื่อ และความคืบหน้าการเรียน เพื่อให้ใช้งานได้',
    'Token บอทเก็บในเครื่องแบบเข้ารหัส อย่าส่งให้ใคร',
    'บอทที่คุณรันต้องทำตามกฎของ Discord ห้ามใช้สแปมหรือก่อกวน',
    'กิจกรรมใช้เหรียญในแอพเท่านั้น ไม่ใช้เงินจริงซื้อสิทธิ์',
    'ขอลบข้อมูลได้โดยติดต่อผู้ดูแล',
  ];
  static const _en = [
    'The app keeps your email, name and learning progress to work.',
    'Bot tokens stay encrypted on this device. Never share them.',
    'Your bots must follow Discord rules: no spam or harassment.',
    'Events use in-app coins only. Tickets are never sold for money.',
    'Contact the admin to have your data deleted.',
  ];
  static const _developer = [
    'ค่าสมัครจ่ายครั้งเดียว ถ้าใบสมัครไม่ผ่านจะได้เงินคืน',
    'โค้ดและเทมเพลตต้องเป็นของคุณ หรือมีสิทธิ์ใช้',
    'ห้ามมีโค้ดที่เก็บหรือส่ง Token และข้อมูลผู้ใช้ จะถูกยกเลิกสิทธิ์',
    'ผู้ดูแลแก้หรือเอาเทมเพลตออกได้',
  ];

  static const _developerEn = [
    'The fee is paid once and refunded if the application is rejected.',
    'Code and templates must be yours, or you must have the right to use them.',
    'Code that collects or sends tokens or user data ends your access.',
    'The admin may edit or remove templates.',
  ];

  @override
  Widget build(BuildContext context) {
    final english = tr(context, 'th', 'en') == 'en';
    final points = widget.developer
        ? (english ? _developerEn : _developer)
        : (english ? _en : _th);
    final accept = widget.onAccept;
    return PopScope(
      canPop: accept == null,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: accept == null,
          title: Text(tr(context, 'ข้อกำหนดการใช้งาน', 'Terms of use')),
        ),
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              for (final (i, point) in points.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text('${i + 1}. $point'),
                ),
              if (accept != null) ...[
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  value: _agreed,
                  onChanged: (v) => setState(() => _agreed = v ?? false),
                  title: Text(
                    tr(context, 'ฉันอ่านและยอมรับ', 'I have read and agree'),
                  ),
                ),
                PrimaryButton(
                  label: tr(context, 'ตกลง', 'Continue'),
                  onPressed: _agreed
                      ? () {
                          accept();
                          // PopScope blocks back; this closes it anyway.
                          Navigator.of(context).pop();
                        }
                      : null,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
