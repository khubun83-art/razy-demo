import 'package:flutter/material.dart';

import '../state/community.dart';
import '../state/progress.dart';
import '../state/raffle.dart' show validGiftLink;
import '../theme.dart';
import '../widgets/primary_button.dart';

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
  String _method = applyVerify;
  String _name = '';
  String _proof = '';
  bool _agreed = false;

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
    if (!mounted) return;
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
    if (name.isEmpty || proof.isEmpty) return _say('กรอกให้ครบ');
    if (_method == applyPay && !validGiftLink(proof)) {
      return _say('ใส่ลิงก์อั่งเปา https://gift.truemoney.com/...');
    }
    if (!_agreed) return _say('ติ๊กยอมรับก่อนส่ง');
    setState(() => _busy = true);
    try {
      await widget.store.apply(
        DevApplication(
          uid: widget.uid,
          name: name,
          account: widget.account,
          method: _method,
          proof: proof,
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
    final pay = _method == applyPay;
    return [
      if (status == 'rejected')
        const Text('ใบสมัครก่อนหน้าไม่ผ่าน สมัครใหม่ได้'),
      const Text('สมัครครั้งเดียว ใช้ได้ตลอด อนุมัติภายใน 3 วันทำการ'),
      const SizedBox(height: 12),
      SegmentedButton<String>(
        segments: const [
          ButtonSegment(value: applyVerify, label: Text('ยืนยันตัวตน')),
          ButtonSegment(value: applyPay, label: Text('จ่าย $devPrice')),
        ],
        selected: {_method},
        onSelectionChanged: (v) => setState(() {
          _method = v.first;
          _proof = '';
        }),
      ),
      const SizedBox(height: 12),
      TextFormField(
        key: const ValueKey('dev-name'),
        initialValue: _name,
        onChanged: (v) => _name = v,
        maxLength: 60,
        decoration: const InputDecoration(labelText: 'ชื่อ'),
      ),
      TextFormField(
        key: ValueKey('dev-proof-$_method'),
        onChanged: (v) => _proof = v,
        maxLength: 200,
        decoration: InputDecoration(
          labelText: pay
              ? 'ลิงก์อั่งเปา TrueMoney $devPrice'
              : 'รหัสอ้างอิง (เช่น รหัสนักเรียน)',
        ),
      ),
      Text(
        pay
            ? 'ผู้ดูแลจะรับเงินเมื่ออนุมัติเท่านั้น ถ้าไม่ผ่านจะไม่กดรับ อายุต่ำกว่า 18 ปีต้องขอผู้ปกครองก่อน'
            : 'ห้ามใส่รหัสผ่านใด ๆ',
        style: muted,
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _agreed,
        onChanged: (v) => setState(() => _agreed = v ?? false),
        title: Text('ยอมให้ผู้ดูแลเห็นข้อมูลนี้เพื่อตรวจใบสมัคร', style: muted),
      ),
      PrimaryButton(label: 'ส่งใบสมัคร', onPressed: _busy ? null : _send),
    ];
  }
}
