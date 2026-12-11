import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/server_setup.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/role_list_field.dart';
import '../widgets/smooth_page_route.dart';
import 'run_page.dart';

/// Switch on what `/setup` should build, then run the bot.
class ServerSetupPage extends StatefulWidget {
  const ServerSetupPage({super.key});

  @override
  State<ServerSetupPage> createState() => _ServerSetupPageState();
}

class _ServerSetupPageState extends State<ServerSetupPage> {
  static const project = 'ตั้งเซิร์ฟเวอร์';

  bool _commandOn = true;
  bool _roleOn = true;
  bool _buttons = true;
  bool _clear = true;
  bool _ticket = false;
  bool _askName = false;
  bool _askAge = false;
  String _commandRoom = 'bot-commands';
  String _roleRoom = 'รับยศ';
  String _roles = 'สมาชิก';

  /// The learner's own questions, added with the + button.
  final _own = <TextEditingController>[];

  @override
  void dispose() {
    for (final c in _own) {
      c.dispose();
    }
    super.dispose();
  }

  int get _asked => (_askName ? 1 : 0) + (_askAge ? 1 : 0) + _own.length;

  ServerSetup get _setup => ServerSetup(
    commandRoom: _commandOn ? _commandRoom : '',
    roleRoom: _roleOn ? _roleRoom : '',
    buttons: _buttons,
    roles: [
      for (final r in _roles.split(','))
        if (r.trim().isNotEmpty) r.trim(),
    ],
    questions: [
      if (_askName) 'ชื่อ',
      if (_askAge) 'อายุ',
      for (final c in _own)
        if (c.text.trim().isNotEmpty) c.text.trim(),
    ],
    clear: _clear,
    ticket: _ticket,
  );

  void _run() {
    // Reading it back applies Discord's limits.
    final setup = ServerSetup.decode(_setup.encode());
    final blocks = [
      TriggerBlock(
        TriggerType.command,
        value: '/setup',
        actions: [ActionBlock(ActionType.serverSetup, setup.encode())],
      ),
      TriggerBlock(
        TriggerType.command,
        value: '/help',
        actions: [ActionBlock(ActionType.send, setup.help.join('\n'))],
      ),
    ];
    if (!ProgressScope.read(context).saveProject(project, blocks)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('โปรเจกต์เต็ม จึงไม่ได้บันทึกไว้')),
      );
    }
    Navigator.of(context)
        .push(SmoothPageRoute(RunPage(code: generatePython(blocks))));
  }

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: 20, bottom: 4),
    child: Text(text, style: const TextStyle(fontSize: 17)),
  );

  Widget _switch(
    String title,
    String text,
    bool value,
    ValueChanged<bool> onChanged,
  ) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: Text(
      text,
      style: TextStyle(color: context.colors.muted, fontSize: 12),
    ),
    value: value,
    onChanged: (v) => setState(() => onChanged(v)),
  );

  Widget _field(
    String key,
    String label,
    String value,
    ValueChanged<String> onChanged,
  ) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: TextFormField(
      key: ValueKey(key),
      initialValue: value,
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: context.colors.muted, fontSize: 12);
    return Scaffold(
      appBar: AppBar(title: const Text('ตั้งเซิร์ฟเวอร์')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '1. เปิดสวิตช์  2. กดรันบอท  3. พิมพ์ /setup ใน Discord',
            ),
            _title('ห้อง'),
            _switch(
              'ห้องพิมพ์คำสั่ง',
              'คำสั่งอื่นใช้ได้ในห้องนี้ (/setup และ /clear ใช้ได้ทุกที่)',
              _commandOn,
              (v) => _commandOn = v,
            ),
            if (_commandOn)
              _field(
                'command-room',
                'ชื่อห้อง',
                _commandRoom,
                (v) => _commandRoom = v,
              ),
            _switch(
              'ห้องรับยศ',
              'ห้องที่พิมพ์ไม่ได้ พร้อมแผงรับยศ',
              _roleOn,
              (v) => _roleOn = v,
            ),
            if (_roleOn) ...[
              _field('role-room', 'ชื่อห้อง', _roleRoom, (v) => _roleRoom = v),
              SegmentedButton<bool>(
                segments: const [
                  ButtonSegment(value: true, label: Text('กดปุ่ม')),
                  ButtonSegment(value: false, label: Text('กดอีโมจิ')),
                ],
                selected: {_buttons},
                onSelectionChanged: (v) => setState(() => _buttons = v.first),
              ),
            ],
            _title('ยศ'),
            RoleListField(
              label: 'ชื่อยศ',
              initial: _roles,
              onChanged: (v) => _roles = v,
            ),
            _title('ให้กรอกอะไร (/register)'),
            _switch('ชื่อ', 'ถามชื่อ', _askName, (v) => _askName = v),
            _switch('อายุ', 'ถามอายุ', _askAge, (v) => _askAge = v),
            for (final (i, c) in _own.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: TextField(
                  key: ObjectKey(c),
                  controller: c,
                  maxLength: 45,
                  decoration: InputDecoration(
                    labelText: 'คำถามของฉัน ${i + 1}',
                    suffixIcon: IconButton(
                      tooltip: 'เอาคำถามนี้ออก',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () =>
                          setState(() => _own.removeAt(i).dispose()),
                    ),
                  ),
                ),
              ),
            if (_asked < 5)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _own.add(TextEditingController())),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('เพิ่มคำถาม'),
                ),
              ),
            if (_asked > 0)
              Text(
                'คำตอบส่งเข้าห้อง razy-staff ถ้ามี (ตั้งเป็นห้องส่วนตัว)',
                style: muted,
              ),
            _title('คำสั่งเสริม'),
            _switch(
              '/clear',
              'แอดมินลบข้อความได้ครั้งละ 1–100',
              _clear,
              (v) => _clear = v,
            ),
            _switch(
              '/ticket',
              'ห้องส่วนตัว เห็นเฉพาะคนเปิดและแอดมิน มีปุ่มปิด',
              _ticket,
              (v) => _ticket = v,
            ),
            const SizedBox(height: 16),
            PrimaryButton(label: 'สร้างและไปรันบอท', onPressed: _run),
            const SizedBox(height: 8),
            Text(
              'บอทต้องมีสิทธิ์ Manage Channels, Manage Roles, Manage Messages, '
              'Add Reactions, Read Message History และ Send Messages',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
