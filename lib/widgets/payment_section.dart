import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../data/slip.dart';
import '../state/app_config.dart';
import '../state/community.dart';
import '../theme.dart';
import 'primary_button.dart';

/// A picture from the gallery, shrunk to [width].
Future<Uint8List?> pickPicture(double width) async {
  final file = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: width,
    imageQuality: 85,
  );
  return file?.readAsBytes();
}

/// Scan the admin's QR, pay, and attach the slip.
class PaymentSection extends StatefulWidget {
  const PaymentSection({
    super.key,
    required this.store,
    required this.uid,
    required this.onPaid,
    this.note = '',
    this.pick = pickPicture,
  });

  final CommunityStore store;
  final String uid;
  final String note;
  final Future<void> Function() onPaid;

  /// Replaceable in tests.
  final Future<Uint8List?> Function(double width) pick;

  @override
  State<PaymentSection> createState() => _PaymentSectionState();
}

class _PaymentSectionState extends State<PaymentSection> {
  Map<String, String> _qr = const {};
  String _receiver = '';
  String _method = 'promptpay';
  Uint8List? _slip;
  bool _busy = false;
  String _message = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    var qr = const <String, String>{};
    var receiver = '';
    try {
      qr = await widget.store.payQr();
      receiver = await widget.store.payment();
    } catch (_) {
      // Not set up yet.
    }
    if (!mounted) return;
    setState(() {
      _qr = qr;
      _receiver = receiver;
    });
  }

  Future<void> _attach() async {
    final slip = await widget.pick(1080);
    if (slip == null || !mounted) return;
    final problem = slip.length > 600000
        ? 'รูปใหญ่เกินไป เลือกรูปอื่น'
        : slipProblem(slip, _method);
    setState(() {
      _slip = problem == null ? slip : null;
      _message = problem ?? '';
    });
  }

  Future<void> _send() async {
    final slip = _slip;
    if (slip == null || slip.length > 600000) return;
    setState(() => _busy = true);
    try {
      final found = await slipReference(slip);
      await widget.store.pay(
        widget.uid,
        _method,
        base64Encode(slip),
        found.ref,
        found.hasQr,
      );
      await widget.onPaid();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = 'ส่งไม่สำเร็จ สลิปนี้อาจถูกใช้แล้ว หรือเน็ตมีปัญหา';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = _qr[_method];
    final slip = _slip;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'ใบสมัครผ่านแล้ว จ่าย ${appConfig.devPrice} เพื่อเปิดสิทธิ์',
          style: const TextStyle(fontSize: 18),
        ),
        if (widget.note.isNotEmpty) Text('สลิปก่อนหน้าไม่ผ่าน: ${widget.note}'),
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
          const Text('ผู้ดูแลยังไม่ได้แนบ QR ช่องทางนี้')
        else
          Center(child: Image.memory(base64Decode(code), height: 240)),
        if (_receiver.isNotEmpty)
          Text('ชื่อผู้รับ: $_receiver', textAlign: TextAlign.center),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.attach_file_rounded),
          label: Text(slip == null ? 'แนบสลิป' : 'เปลี่ยนสลิป'),
          onPressed: _attach,
        ),
        if (slip != null) ...[
          const SizedBox(height: 8),
          Center(child: Image.memory(slip, height: 200)),
        ],
        if (_message.isNotEmpty) Text(_message),
        const SizedBox(height: 12),
        PrimaryButton(
          label: 'ส่งสลิป',
          onPressed: _busy || slip == null ? null : _send,
        ),
        const SizedBox(height: 8),
        Text(
          'รอบตรวจ: ส่ง 07:00–12:00 ตรวจเที่ยง, 12:00–19:00 ตรวจหนึ่งทุ่ม '
          'นอกเวลานี้ตรวจรอบถัดไป สลิปหนึ่งใบใช้ได้ครั้งเดียว',
          style: TextStyle(color: context.colors.muted, fontSize: 12),
        ),
      ],
    );
  }
}
