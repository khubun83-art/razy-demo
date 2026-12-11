import 'dart:convert';

import 'package:flutter/material.dart';

import '../state/app_config.dart';
import '../state/community.dart';
import '../widgets/smooth_page_route.dart';
import 'bot_lab_page.dart';
import '../widgets/shared_code.dart';

/// Statistics, the draw, applications and templates, inside the admin tab.
class AdminReviews extends StatefulWidget {
  const AdminReviews({
    super.key,
    required this.store,
    required this.uid,
    required this.name,
  });

  final CommunityStore store;
  final String uid;
  final String name;

  @override
  State<AdminReviews> createState() => _AdminReviewsState();
}

class _AdminReviewsState extends State<AdminReviews> {
  List<DevApplication> _applications = const [];
  List<SharedTemplate> _templates = const [];
  List<SharedTemplate> _published = const [];
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final applications = await widget.store.applications();
      final templates = await widget.store.waitingTemplates();
      final published = await widget.store.approvedTemplates();
      if (!mounted) return;
      setState(() {
        _applications = applications;
        _templates = templates;
        _published = published;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'โหลดไม่ได้ ตรวจกฎ Firestore และอินเทอร์เน็ต');
    }
  }

  Future<void> _do(Future<void> Function() change) async {
    try {
      await change();
    } catch (_) {
      if (mounted) setState(() => _error = 'ทำไม่สำเร็จ ลองใหม่');
      return;
    }
    await _load();
  }

  void _open(Widget page) => Navigator.of(context).push(SmoothPageRoute(page));

  /// The admin compares the receiver and amount before confirming.
  Future<void> _checkSlip(DevApplication a) async {
    var receiver = '';
    try {
      receiver = await widget.store.payment();
    } catch (_) {
      // Shown as unknown below.
    }
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('สลิปของ ${a.name}'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              Text(
                'ตรวจให้ตรง: ผู้รับ ${receiver.isEmpty ? '(ยังไม่ได้ตั้ง)' : receiver} '
                'ยอด ${appConfig.devPrice} ผ่าน ${payMethods[a.method] ?? a.method}\n'
                '${a.slipQr ? 'สลิปนี้มี QR และยังไม่เคยใช้ในแอพ' : 'อ่าน QR ในสลิปไม่ได้ ให้เช็กยอดในแอพธนาคารก่อน'}',
              ),
              const SizedBox(height: 12),
              if (a.slip.isNotEmpty) Image.memory(base64Decode(a.slip)),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('สลิปไม่ถูก'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('รับเงินแล้ว'),
          ),
        ],
      ),
    );
    if (ok == null) return;
    await _do(
      () => ok
          ? widget.store.confirmPayment(a.uid)
          : widget.store.refuseSlip(a.uid, 'ชื่อผู้รับหรือยอดไม่ตรง'),
    );
  }

  Widget _decide(ValueChanged<bool> onDecide) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        tooltip: 'อนุมัติ',
        icon: const Icon(Icons.check_circle_rounded),
        onPressed: () => onDecide(true),
      ),
      IconButton(
        tooltip: 'ไม่อนุมัติ',
        icon: const Icon(Icons.cancel_rounded),
        onPressed: () => onDecide(false),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_error != null) Text(_error!),
        Text('ใบสมัครนักพัฒนา (${_applications.length})'),
        for (final a in _applications)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${a.name} • ${a.account}'),
            subtitle: Text(
              'ติดต่อ ${a.contact} • อายุ ${a.age}\n${a.about}'
              '${a.status == 'paid' ? '\nส่งสลิปแล้ว แตะเพื่อตรวจ' : ''}',
            ),
            onTap: a.status == 'paid' ? () => _checkSlip(a) : null,
            trailing: a.status == 'paid'
                ? const Icon(Icons.receipt_long_rounded)
                : _decide((ok) => _do(() => widget.store.decide(a.uid, ok))),
          ),
        const Divider(height: 32),
        Text('เทมเพลตรอตรวจ (${_templates.length})'),
        for (final t in _templates)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.title),
            subtitle: Text('โดย ${t.author} • แตะเพื่อลอง'),
            onTap: () async {
              if (t.code.isEmpty) return _open(BotLabPage(blocks: t.blocks));
              // Code must be read before it can be approved.
              if (await reviewCode(
                context,
                t.title,
                t.code,
                action: 'อนุมัติ',
              )) {
                await _do(() => widget.store.decideTemplate(t.id, true));
              }
            },
            trailing: t.code.isEmpty
                ? _decide(
                    (ok) => _do(() => widget.store.decideTemplate(t.id, ok)),
                  )
                : IconButton(
                    tooltip: 'ไม่ผ่าน ${t.title}',
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () =>
                        _do(() => widget.store.decideTemplate(t.id, false)),
                  ),
          ),
        if (_published.isNotEmpty) ...[
          const Divider(height: 32),
          Text('เทมเพลตที่เผยแพร่อยู่ (${_published.length})'),
        ],
        for (final t in _published)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.title),
            subtitle: Text('โดย ${t.author}'),
            trailing: IconButton(
              tooltip: 'เอาออก ${t.title}',
              icon: const Icon(Icons.delete_outline_rounded),
              onPressed: () =>
                  _do(() => widget.store.decideTemplate(t.id, false)),
            ),
          ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('โหลดใหม่'),
          ),
        ),
      ],
    ),
  );
}
