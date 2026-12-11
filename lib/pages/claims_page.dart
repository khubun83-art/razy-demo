import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/raffle.dart';
import '../widgets/payment_section.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';

/// Prizes people have claimed, for the admin to pay.
class ClaimsPage extends StatefulWidget {
  const ClaimsPage({super.key, required this.store});

  final RaffleStore store;

  @override
  State<ClaimsPage> createState() => _ClaimsPageState();
}

class _ClaimsPageState extends State<ClaimsPage> {
  late Future<List<PrizeCode>> _claims = widget.store.claims();

  Future<void> _send(PrizeCode claim) async {
    await Navigator.of(
      context,
    ).push(SmoothPageRoute(SendPrizePage(store: widget.store, claim: claim)));
    if (mounted) setState(() => _claims = widget.store.claims());
  }

  String _state(PrizeCode c) => c.paid
      ? 'ส่งแล้ว'
      : c.claimedBy.isEmpty
      ? 'ยังไม่ได้กดรับ'
      : 'รอส่งรางวัล';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ผู้ได้รางวัล')),
    body: SafeArea(
      child: FutureBuilder(
        future: _claims,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('โหลดไม่ได้ ตรวจกฎ Firestore'));
          }
          final claims = snapshot.data;
          if (claims == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (claims.isEmpty) {
            return const Center(child: Text('ยังไม่มีคนได้รางวัล'));
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              for (final c in claims)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    c.name.isEmpty
                        ? c.prize.title
                        : '${c.name} ได้ ${c.prize.title}',
                  ),
                  subtitle: Text(
                    '${_state(c)}  โค้ด ${c.code}'
                    '${c.phone.isEmpty ? '' : '\nTrueMoney ${c.phone}'}',
                  ),
                  trailing: Icon(
                    c.paid
                        ? Icons.check_circle_rounded
                        : Icons.chevron_right_rounded,
                  ),
                  onTap: c.claimedBy.isEmpty ? null : () => _send(c),
                ),
            ],
          );
        },
      ),
    ),
  );
}

/// Attach the transfer slip and leave a message for the winner.
class SendPrizePage extends StatefulWidget {
  const SendPrizePage({
    super.key,
    required this.store,
    required this.claim,
    this.pick = pickPicture,
  });

  final RaffleStore store;
  final PrizeCode claim;

  /// Replaceable in tests.
  final Future<Uint8List?> Function(double width) pick;

  @override
  State<SendPrizePage> createState() => _SendPrizePageState();
}

class _SendPrizePageState extends State<SendPrizePage> {
  late String _slip = widget.claim.slip;
  late String _note = widget.claim.note;
  String _message = '';
  bool _busy = false;

  Future<void> _attach() async {
    final picture = await widget.pick(900);
    if (picture == null || !mounted) return;
    setState(() {
      if (picture.length > 600000) {
        _message = 'รูปใหญ่เกินไป เลือกรูปอื่น';
      } else {
        _slip = base64Encode(picture);
        _message = '';
      }
    });
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await widget.store.markPaid(
        widget.claim.code,
        slip: _slip,
        note: _note.trim(),
      );
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _message = 'บันทึกไม่สำเร็จ ลองใหม่อีกครั้ง';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final claim = widget.claim;
    return Scaffold(
      appBar: AppBar(title: const Text('ส่งรางวัล')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              '${claim.name.isEmpty ? claim.code : claim.name} ได้ ${claim.prize.title}',
              style: const TextStyle(fontSize: 20),
            ),
            if (claim.phone.isNotEmpty)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('TrueMoney ${claim.phone}'),
                trailing: const Icon(Icons.copy_rounded),
                onTap: () =>
                    Clipboard.setData(ClipboardData(text: claim.phone)),
              ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              icon: const Icon(Icons.attach_file_rounded),
              label: Text(_slip.isEmpty ? 'แนบสลิปโอน' : 'เปลี่ยนสลิป'),
              onPressed: _attach,
            ),
            if (_slip.isNotEmpty) ...[
              const SizedBox(height: 8),
              Center(child: Image.memory(base64Decode(_slip), height: 260)),
            ],
            const SizedBox(height: 12),
            TextFormField(
              key: const ValueKey('prize-note'),
              initialValue: _note,
              onChanged: (v) => _note = v,
              maxLength: 200,
              decoration: const InputDecoration(
                labelText: 'ฝากข้อความถึงผู้ชนะ',
              ),
            ),
            if (_message.isNotEmpty) Text(_message),
            PrimaryButton(
              label: 'บันทึกว่าส่งแล้ว',
              onPressed: _busy ? null : _save,
            ),
          ],
        ),
      ),
    );
  }
}
