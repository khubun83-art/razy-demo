import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/lang.dart';
import '../data/slip.dart';
import '../state/community.dart';
import '../state/donations.dart';
import '../widgets/payment_section.dart';
import '../widgets/primary_button.dart';

/// Buy the maker a coffee: scan, pay, attach the slip.
class DonatePage extends StatefulWidget {
  const DonatePage({super.key, required this.uid, required this.name});

  final String uid;
  final String name;

  @override
  State<DonatePage> createState() => _DonatePageState();
}

class _DonatePageState extends State<DonatePage> {
  Map<String, String> _qr = const {};
  String _receiver = '';
  String _method = 'promptpay';
  Uint8List? _slip;
  String _message = '';
  bool _busy = false;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final store = FirestoreCommunity();
      final qr = await store.payQr();
      final receiver = await store.payment();
      if (!mounted) return;
      setState(() {
        _qr = qr;
        _receiver = receiver;
      });
    } catch (_) {
      // The page says there is no QR yet.
    }
  }

  Future<void> _attach() async {
    final slip = await pickPicture(1080);
    if (slip == null || !mounted) return;
    final found = slip.length > 600000
        ? 'รูปใหญ่เกินไป เลือกรูปอื่น'
        : slipProblem(slip, _method);
    setState(() {
      _slip = found == null ? slip : null;
      _message = found == null
          ? ''
          : tr(context, found, 'Not a transfer slip with a readable QR');
    });
  }

  Future<void> _send() async {
    final slip = _slip;
    if (slip == null || slip.length > 600000) return;
    final failed = tr(
      context,
      'ส่งไม่สำเร็จ สลิปนี้อาจถูกใช้แล้ว หรือเน็ตมีปัญหา',
      'Not sent. This slip may be used already, or you are offline',
    );
    setState(() => _busy = true);
    try {
      final found = await slipReference(slip);
      await Donations().send(
        widget.uid,
        widget.name,
        _method,
        base64Encode(slip),
        found.ref,
      );
      if (mounted) setState(() => _done = true);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = failed;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = _qr[_method];
    final slip = _slip;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'เลี้ยงกาแฟ', 'Buy me a coffee'))),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (_done)
              Text(
                tr(context, 'ขอบคุณมาก ได้รับสลิปแล้ว', 'Thank you!'),
                style: const TextStyle(fontSize: 20),
              )
            else ...[
              Text(
                tr(
                  context,
                  'กาแฟ 1 บาท ให้เท่าไรก็ได้ ไม่ได้ของตอบแทนในแอพ',
                  'A 1 baht coffee, any amount. It unlocks nothing',
                ),
              ),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                showSelectedIcon: false,
                segments: [
                  for (final m in payMethods.entries)
                    ButtonSegment(value: m.key, label: Text(m.value)),
                ],
                selected: {_method},
                onSelectionChanged: (v) => setState(() {
                  _method = v.first;
                  _slip = null;
                }),
              ),
              const SizedBox(height: 12),
              if (code == null)
                Text(tr(context, 'ยังไม่มี QR ช่องทางนี้', 'No QR yet'))
              else
                Center(child: Image.memory(base64Decode(code), height: 240)),
              if (_receiver.isNotEmpty)
                Text(_receiver, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                icon: const Icon(Icons.attach_file_rounded),
                label: Text(tr(context, 'แนบสลิป', 'Attach slip')),
                onPressed: _attach,
              ),
              if (slip != null) Center(child: Image.memory(slip, height: 200)),
              if (_message.isNotEmpty) Text(_message),
              const SizedBox(height: 12),
              PrimaryButton(
                label: tr(context, 'ส่งสลิป', 'Send'),
                onPressed: _busy || slip == null ? null : _send,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
