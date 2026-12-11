import 'package:flutter/material.dart';

import '../state/community.dart';
import '../state/raffle.dart';
import '../state/stats.dart';
import '../widgets/smooth_page_route.dart';
import 'admin_page.dart';
import 'bot_lab_page.dart';
import '../widgets/shared_code.dart';
import 'raffle_page.dart';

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
  String _payment = '';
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
        ListTile(
          leading: const Icon(Icons.insights_rounded),
          title: const Text('สถิติและความเห็น'),
          onTap: () => _open(const AdminPage(load: loadAdminStats)),
        ),
        ListTile(
          leading: const Icon(Icons.redeem_rounded),
          title: const Text('จัดการชิงโชค'),
          onTap: () => _open(
            RafflePage(
              store: FirestoreRaffle(),
              uid: widget.uid,
              name: widget.name,
              admin: true,
            ),
          ),
        ),
        if (_error != null) Text(_error!),
        const Divider(height: 32),
        Text('ใบสมัครนักพัฒนา (${_applications.length})'),
        for (final a in _applications)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text('${a.name} • ${a.account}'),
            subtitle: SelectableText(
              '${payMethods[a.method] ?? a.method}: ${a.proof}\nติดต่อ ${a.contact} • อายุ ${a.age}\n${a.about}',
            ),
            trailing: _decide(
              (ok) => _do(() => widget.store.decide(a.uid, ok)),
            ),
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
        const Divider(height: 32),
        TextField(
          onChanged: (v) => _payment = v,
          decoration: const InputDecoration(
            labelText: 'ช่องทางรับเงินค่า Dev (พร้อมเพย์/บัญชี)',
            helperText: 'ผู้สมัครจะเห็นข้อความนี้',
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () {
              final text = _payment.trim();
              if (text.isNotEmpty) _do(() => widget.store.setPayment(text));
            },
            child: const Text('บันทึกช่องทางรับเงิน'),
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
