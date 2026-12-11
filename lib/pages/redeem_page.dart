import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/lang.dart';
import '../state/raffle.dart';
import '../widgets/primary_button.dart';

/// Type a prize code to see what you won.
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
  String? _reward;
  String _message = '';
  bool _busy = false;

  Future<void> _redeem() async {
    final code = _code.trim().toUpperCase();
    // A slash would point somewhere else in the database.
    if (!RegExp(r'^[A-Z0-9]{6,20}$').hasMatch(code)) {
      setState(() => _message = 'ใส่โค้ดให้ถูกต้อง');
      return;
    }
    setState(() => _busy = true);
    String? reward;
    var message = '';
    try {
      reward = await widget.store.redeem(code, widget.uid);
      if (reward == null) message = 'ไม่มีโค้ดนี้ หรือมีคนใช้ไปแล้ว';
    } catch (_) {
      message = 'ตรวจไม่ได้ ลองใหม่อีกครั้ง';
    }
    if (!mounted) return;
    setState(() {
      _reward = reward;
      _message = message;
      _busy = false;
    });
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
          PrimaryButton(
            label: tr(context, 'รับรางวัล', 'Redeem'),
            onPressed: _busy ? null : _redeem,
          ),
          const SizedBox(height: 16),
          Text(_message),
          if (_reward != null) ...[
            const Text('รางวัลของคุณ', style: TextStyle(fontSize: 18)),
            SelectableText(_reward!),
            TextButton.icon(
              icon: const Icon(Icons.copy_rounded),
              label: const Text('คัดลอก'),
              onPressed: () => Clipboard.setData(ClipboardData(text: _reward!)),
            ),
          ],
        ],
      ),
    ),
  );
}
