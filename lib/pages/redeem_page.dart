import 'dart:convert';

import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../state/app_config.dart';
import '../state/raffle.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'about_page.dart';
import 'satisfaction_page.dart';

/// Type a prize code, meet its condition, then take the prize.
class RedeemPage extends StatefulWidget {
  const RedeemPage({
    super.key,
    required this.store,
    required this.uid,
    this.code = '',
  });

  final RaffleStore store;
  final String uid;
  final String code;

  @override
  State<RedeemPage> createState() => _RedeemPageState();
}

class _RedeemPageState extends State<RedeemPage> {
  late String _code = widget.code;
  PrizeCode? _found;
  bool _surveyed = false;
  String _phone = '';
  String _message = '';
  bool _busy = false;

  Future<void> _check() async {
    final code = _code.trim().toUpperCase();
    // A slash would point somewhere else in the database.
    if (!RegExp(r'^[A-Z0-9]{6,20}$').hasMatch(code)) {
      setState(() => _message = 'ใส่โค้ดให้ถูกต้อง');
      return;
    }
    setState(() => _busy = true);
    PrizeCode? found;
    var surveyed = false;
    var message = '';
    try {
      found = await widget.store.lookup(code, widget.uid);
      if (found == null) {
        message = 'ไม่มีโค้ดนี้ หรือมีคนใช้ไปแล้ว';
      } else if (found.prize.needSurvey) {
        surveyed = await widget.store.surveyed(widget.uid);
      }
    } catch (_) {
      message = 'ตรวจไม่ได้ ลองใหม่อีกครั้ง';
    }
    if (!mounted) return;
    setState(() {
      _found = found;
      _surveyed = surveyed;
      _message = message;
      _busy = false;
    });
  }

  Future<void> _claim(PrizeCode found) async {
    if (found.prize.money && !validPhone(_phone)) {
      setState(() => _message = 'ใส่เบอร์ TrueMoney Wallet 10 หลัก');
      return;
    }
    setState(() => _busy = true);
    try {
      await widget.store.claim(
        found.code,
        widget.uid,
        found.prize.money ? _phone : '',
      );
      await _check();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = 'รับไม่สำเร็จ ลองใหม่อีกครั้ง';
      });
    }
  }

  Future<void> _survey() async {
    await Navigator.of(context)
        .push(SmoothPageRoute(SatisfactionPage(uid: widget.uid)));
    if (mounted) await _check();
  }

  List<Widget> _prize(PrizeCode found) {
    final prize = found.prize;
    final contact =
        'แจ้งที่ห้อง support ใน Discord หรืออีเมล ${appConfig.email}';
    return [
      Text(prize.title, style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 12),
      if (found.claimedBy == widget.uid) ...[
        Text(
          found.paid
              ? 'ส่งรางวัลให้แล้ว'
              : prize.money
              ? 'จะโอนเข้า TrueMoney ${found.phone} ภายใน 24 ชั่วโมง\n'
                    'ถ้าไม่ได้รับ $contact'
              : 'รับสิทธิ์แล้ว ผู้ดูแลจะติดต่อให้\nสอบถาม $contact',
        ),
        if (found.paid && found.note.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text('ข้อความจากผู้ดูแล: ${found.note}'),
        ],
        if (found.paid && found.slip.isNotEmpty) ...[
          const SizedBox(height: 8),
          Image.memory(base64Decode(found.slip), height: 320),
        ],
        TextButton(
          onPressed: () =>
              Navigator.of(context).push(SmoothPageRoute(const AboutPage())),
          child: const Text('ช่องทางติดต่อ'),
        ),
      ] else if (prize.needSurvey && !_surveyed) ...[
        const Text('ก่อนรับรางวัล กรุณาตอบแบบประเมินความพึงพอใจ'),
        const SizedBox(height: 8),
        PrimaryButton(label: 'ตอบแบบประเมิน', onPressed: _survey),
      ] else ...[
        if (prize.money) ...[
          const Text('รับผ่าน TrueMoney Wallet'),
          TextFormField(
            key: const ValueKey('redeem-phone'),
            keyboardType: TextInputType.phone,
            onChanged: (v) => _phone = v.trim(),
            decoration: const InputDecoration(
              labelText: 'เบอร์โทรของ TrueMoney',
              helperText: 'ผู้ดูแลเห็นเบอร์นี้เพื่อโอนเงินเท่านั้น',
            ),
          ),
          const SizedBox(height: 8),
        ],
        PrimaryButton(
          label: 'ยืนยันรับรางวัล',
          onPressed: _busy ? null : () => _claim(found),
        ),
      ],
    ];
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(tr(context, 'รับรางวัล', 'Redeem a prize'))),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextFormField(
            initialValue: _code,
            onChanged: (v) => _code = v,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              labelText: tr(context, 'โค้ดรางวัล', 'Prize code'),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: _busy ? null : _check,
            child: Text(tr(context, 'ตรวจโค้ด', 'Check code')),
          ),
          const SizedBox(height: 16),
          Text(_message),
          if (_found != null) ..._prize(_found!),
        ],
      ),
    ),
  );
}
