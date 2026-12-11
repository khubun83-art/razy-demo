import 'package:flutter/material.dart';

import '../state/app_config.dart';
import '../state/community.dart';
import '../state/progress.dart';
import '../state/raffle.dart' show validGiftLink;
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'blocks_page.dart';
import 'dev_code_page.dart';
import 'terms_page.dart';

/// Shown to approved developers: how each part works.
const devGuide = [
  (
    'แบบต่อบล็อก',
    '1. กด "ต่อบล็อก"\n2. เพิ่มตัวเริ่ม เช่นคำสั่ง /hello แล้วใส่การทำงาน\n'
        '3. กด "ลองคุยกับบอท" จนทำงานถูก\n4. บันทึกเป็นโปรเจกต์\n'
        '5. กลับมาหน้านี้ แตะชื่อโปรเจกต์เพื่อส่ง',
  ),
  (
    'แบบเขียนโค้ด',
    '1. กด "เขียนโค้ด"\n2. เขียน discord.py อ่าน Token จาก os.environ["DISCORD_TOKEN"]\n'
        '3. กด "ทดลองรัน" ให้บอทออนไลน์และคำสั่งใช้ได้\n4. ตั้งชื่อ แล้วกด "ส่งตรวจ"',
  ),
  (
    'หลังส่ง',
    'ผู้ดูแลอ่านและตรวจก่อน เมื่ออนุมัติจะขึ้นในหน้าเทมเพลตพร้อมชื่อคุณ '
        'โค้ดที่เก็บหรือส่ง Token ของผู้ใช้ จะถูกปฏิเสธ',
  ),
];

/// Apply to build templates with us; approved developers send them from here.
class DevApplyPage extends StatefulWidget {
  const DevApplyPage({
    super.key,
    required this.store,
    required this.uid,
    required this.account,
  });

  final CommunityStore store;
  final String uid;
  final String account;

  @override
  State<DevApplyPage> createState() => _DevApplyPageState();
}

class _DevApplyPageState extends State<DevApplyPage> {
  DevApplication? _application;
  bool _loading = true;
  bool _failed = false;
  bool _busy = false;
  String _method = 'angpao';
  String _name = '';
  String _contact = '';
  String _age = '';
  String _about = '';
  String _proof = '';
  String _payment = '';
  bool _agreed = false;
  bool _parent = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    DevApplication? found;
    var failed = false;
    try {
      found = await widget.store.application(widget.uid);
    } catch (_) {
      failed = true;
    }
    var payment = '';
    try {
      payment = await widget.store.payment();
    } catch (_) {
      // Not set up yet.
    }
    if (!mounted) return;
    _payment = payment;
    setState(() {
      _application = found;
      _failed = failed;
      _loading = false;
    });
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _send() async {
    final name = _name.trim(), proof = _proof.trim();
    final contact = _contact.trim(), about = _about.trim();
    final age = int.tryParse(_age.trim()) ?? 0;
    if ([name, contact, about, proof].any((v) => v.isEmpty) || age < 1) {
      return _say('กรอกให้ครบ');
    }
    if (_method == 'angpao' && !validGiftLink(proof)) {
      return _say('ใส่ลิงก์อั่งเปา https://gift.truemoney.com/...');
    }
    if (age < 18 && !_parent) return _say('ต้องให้ผู้ปกครองยินยอมก่อน');
    if (!_agreed) return _say('ติ๊กยอมรับข้อกำหนดก่อนส่ง');
    setState(() => _busy = true);
    try {
      await widget.store.apply(
        DevApplication(
          uid: widget.uid,
          name: name,
          account: widget.account,
          method: _method,
          proof: proof,
          contact: contact,
          age: age,
          about: about,
        ),
      );
      await _load();
    } catch (_) {
      if (mounted) _say('ส่งไม่สำเร็จ ลองใหม่');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit(String title) async {
    final blocks = ProgressScope.read(context).loadProject(title);
    if (blocks == null) return;
    try {
      await widget.store.submit(
        widget.uid,
        _application?.name ?? '',
        title,
        blocks,
      );
      if (mounted) _say('ส่ง "$title" ให้ผู้ดูแลตรวจแล้ว');
    } catch (_) {
      if (mounted) _say('ส่งไม่สำเร็จ ลองใหม่');
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('นักพัฒนา')),
    body: SafeArea(
      child: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(padding: const EdgeInsets.all(16), children: _body()),
    ),
  );

  List<Widget> _body() {
    final muted = TextStyle(color: context.colors.muted, fontSize: 12);
    if (_failed) return const [Text('โหลดไม่ได้ ตรวจอินเทอร์เน็ตแล้วลองใหม่')];
    final status = _application?.status;
    if (status == 'pending') {
      return const [Text('ส่งใบสมัครแล้ว รออนุมัติภายใน 3 วันทำการ')];
    }
    if (status == 'approved') {
      final names = ProgressScope.of(context).projectNames;
      return [
        const Text('คุณเป็นนักพัฒนาแล้ว', style: TextStyle(fontSize: 18)),
        Text('Dev key ใช้กับ /getrole ห้ามให้คนอื่น', style: muted),
        SelectableText(_application?.key ?? ''),
        const SizedBox(height: 12),
        const Text('ทำเทมเพลตยังไง', style: TextStyle(fontSize: 17)),
        for (final (title, text) in devGuide)
          ExpansionTile(
            tilePadding: EdgeInsets.zero,
            title: Text(title),
            expandedCrossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(text)],
          ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.extension_rounded),
          label: const Text('ต่อบล็อก'),
          onPressed: () =>
              Navigator.of(context)
                  .push(SmoothPageRoute(const BlocksPage(blocks: []))),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          icon: const Icon(Icons.code_rounded),
          label: const Text('เขียนโค้ด'),
          onPressed: () => Navigator.of(context).push(
            SmoothPageRoute(
              DevCodePage(
                onSend: (title, code) => widget.store.submit(
                  widget.uid,
                  _application?.name ?? '',
                  title,
                  const [],
                  code: code,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text('เลือกโปรเจกต์ที่บันทึกไว้ เพื่อส่งเป็นเทมเพลต', style: muted),
        if (names.isEmpty) const Text('ยังไม่มีโปรเจกต์ที่บันทึกไว้'),
        for (final name in names)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(name),
            trailing: const Icon(Icons.upload_rounded),
            onTap: () => _submit(name),
          ),
      ];
    }
    return [
      if (status == 'rejected')
        const Text('ใบสมัครก่อนหน้าไม่ผ่าน สมัครใหม่ได้'),
      Text(
        'ค่าสมัคร ${appConfig.devPrice} ครั้งเดียว ใช้ได้ตลอด อนุมัติภายใน 3 วันทำการ',
      ),
      const SizedBox(height: 12),
      _field('dev-name', 'ชื่อ', (v) => _name = v, 60),
      _field(
        'dev-contact',
        'ติดต่อ (อีเมลหรือ Discord)',
        (v) => _contact = v,
        80,
      ),
      _field('dev-age', 'อายุ', (v) => _age = v, 3, number: true),
      _field('dev-about', 'อยากทำเทมเพลตอะไร', (v) => _about = v, 300),
      const Padding(
        padding: EdgeInsets.only(top: 4, bottom: 8),
        child: Text('วิธีจ่ายเงิน', style: TextStyle(fontSize: 17)),
      ),
      for (final m in payMethods.entries)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Container(
            decoration: cardDecoration(
              context,
              border: _method == m.key ? AppColors.accent : null,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: ListTile(
                title: Text(m.value),
                trailing: Icon(
                  _method == m.key
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: _method == m.key
                      ? AppColors.accent
                      : context.colors.muted,
                ),
                onTap: () => setState(() {
                  _method = m.key;
                  _proof = '';
                }),
              ),
            ),
          ),
        ),
      if (_method != 'angpao')
        Padding(
          padding: const EdgeInsets.only(top: 4, bottom: 12),
          child: SelectableText(
            _payment.isEmpty ? 'ผู้ดูแลยังไม่ได้ใส่ช่องทางรับเงิน' : _payment,
          ),
        ),
      _field(
        'dev-proof-$_method',
        _method == 'angpao'
            ? 'ลิงก์อั่งเปา ${appConfig.devPrice}'
            : 'โอนเมื่อไร จากชื่อบัญชีอะไร',
        (v) => _proof = v,
        200,
      ),
      if ((int.tryParse(_age.trim()) ?? 18) < 18)
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _parent,
          onChanged: (v) => setState(() => _parent = v ?? false),
          title: const Text('ผู้ปกครองยินยอมให้สมัครและจ่ายเงิน'),
        ),
      TextButton(
        onPressed: () =>
            Navigator.of(context)
                .push(SmoothPageRoute(const TermsPage(developer: true))),
        child: const Text('อ่านข้อกำหนดนักพัฒนา'),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _agreed,
        onChanged: (v) => setState(() => _agreed = v ?? false),
        title: Text('ยอมรับข้อกำหนด และให้ผู้ดูแลเห็นข้อมูลนี้', style: muted),
      ),
      PrimaryButton(label: 'ส่งใบสมัคร', onPressed: _busy ? null : _send),
    ];
  }

  Widget _field(
    String key,
    String label,
    ValueChanged<String> onChanged,
    int max, {
    bool number = false,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextFormField(
      key: ValueKey(key),
      maxLength: max,
      keyboardType: number ? TextInputType.number : null,
      // The parent consent box follows the age as it is typed.
      onChanged: (v) => number ? setState(() => onChanged(v)) : onChanged(v),
      // No counter, so every gap is the same.
      decoration: InputDecoration(labelText: label, counterText: ''),
    ),
  );
}
