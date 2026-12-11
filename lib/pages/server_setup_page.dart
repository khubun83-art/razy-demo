import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import '../data/blocks.dart';
import '../data/key_hash.dart';
import '../data/en_ui.dart';
import '../data/lang.dart';
import '../data/support_server.dart';
import '../data/templates.dart';
import '../data/server_setup.dart';
import '../state/community.dart';
import '../state/progress.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/smooth_page_route.dart';
import 'run_page.dart';

/// One role being edited.
class _Role {
  _Role(String name) : name = TextEditingController(text: name);

  final TextEditingController name;
  bool askName = false;
  bool askAge = false;
  bool locked = false;
  final code = TextEditingController();

  /// The learner's own questions, added with the + button.
  final own = <TextEditingController>[];

  List<String> get questions => [
    if (askName) 'ชื่อ',
    if (askAge) 'อายุ',
    for (final c in own)
      if (c.text.trim().isNotEmpty) c.text.trim(),
  ];

  int get asked => (askName ? 1 : 0) + (askAge ? 1 : 0) + own.length;

  void dispose() {
    name.dispose();
    code.dispose();
    for (final c in own) {
      c.dispose();
    }
  }
}

/// Switch on what the bot should do, then run it.
class ServerSetupPage extends StatefulWidget {
  const ServerSetupPage({super.key, this.care = false, this.preset});

  /// Starts with this setup filled in, to change before running.
  final ServerSetup? preset;

  /// Starts with the room care switches on.
  final bool care;

  @override
  State<ServerSetupPage> createState() => _ServerSetupPageState();
}

class _ServerSetupPageState extends State<ServerSetupPage> {
  bool _commandOn = true;
  late bool _roleOn = !widget.care;
  bool _buttons = true;
  bool _clear = true;
  bool _pinned = false;
  bool _bots = true;
  bool _people = true;
  late bool _ticket = widget.care;
  late bool _spam = widget.care;
  late bool _words = widget.care;
  late bool _links = widget.care;
  bool _timeout = false;
  late bool _bans = widget.care;
  bool _welcome = false;
  bool _quiet = true;
  String _welcomeRoom = 'welcome';
  bool _busy = false;
  bool _register = false;

  /// Null means a role typed in by hand.
  String? _registerPick = 'สมาชิก';
  String _registerOwn = '';
  String _registerAsk = 'ชื่อเล่น';
  bool _commandOnly = false;
  bool _readOnly = false;
  String _readOnlyRooms = 'ประกาศ, กติกา';
  bool _faq = false;
  String _faqText = [
    for (final e in supportSetup.faq.entries) '${e.key}=${e.value}',
  ].join('\n');

  /// Templates whose commands are added to this bot.
  final _extra = <String>{};
  String _commandRoom = 'bot-commands';
  String _roleRoom = 'รับยศ';
  String _spamLimit = '5';
  String _badWords = '';

  late final _roles = [if (!widget.care) _Role('สมาชิก')];

  @override
  void initState() {
    super.initState();
    final p = widget.preset;
    if (p == null) return;
    _commandOn = p.commandRoom.isNotEmpty;
    _commandRoom = p.commandRoom;
    _commandOnly = p.commandOnly;
    _roleOn = p.roleRoom.isNotEmpty;
    _roleRoom = p.roleRoom;
    _buttons = p.buttons;
    _clear = p.clear;
    _pinned = p.clearPinned;
    _bots = p.clearBots;
    _people = p.clearPeople;
    _ticket = p.ticket;
    _spam = p.spamLimit > 0;
    if (_spam) _spamLimit = '${p.spamLimit}';
    _words = p.badWords.isNotEmpty;
    _badWords = p.badWords.join(', ');
    _links = p.blockLinks;
    _timeout = p.timeout;
    _bans = p.bans;
    _welcome = p.welcomeRoom.isNotEmpty;
    if (_welcome) _welcomeRoom = p.welcomeRoom;
    _quiet = p.quietGeneral;
    _readOnly = p.readOnlyRooms.isNotEmpty;
    if (_readOnly) _readOnlyRooms = p.readOnlyRooms.join(', ');
    _faq = p.faq.isNotEmpty;
    if (_faq) {
      _faqText = [for (final e in p.faq.entries) '${e.key}=${e.value}']
          .join('\n');
    }
    _roles.clear();
    for (final r in p.roles) {
      final role = _Role(r.name);
      for (final q in r.questions) {
        if (q == 'ชื่อ') {
          role.askName = true;
        } else if (q == 'อายุ') {
          role.askAge = true;
        } else {
          role.own.add(TextEditingController(text: q));
        }
      }
      _roles.add(role);
    }
  }

  @override
  void dispose() {
    for (final r in _roles) {
      r.dispose();
    }
    super.dispose();
  }

  /// Hashes of the role's own code and of approved developers' keys.
  Future<List<String>> _keys(_Role role) async {
    if (!role.locked) return const [];
    var approved = const <String>[];
    if (Firebase.apps.isNotEmpty) {
      try {
        approved = await FirestoreCommunity().approvedKeys();
      } catch (_) {
        // Only an admin can read them.
      }
    }
    return [
      for (final key in [role.code.text.trim(), ...approved])
        if (key.isNotEmpty) await hashKey(key),
    ];
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _run() async {
    if (_busy) return;
    final progress = ProgressScope.read(context);
    setState(() => _busy = true);
    final roles = <RoleRule>[];
    var missing = '';
    for (final role in _roles) {
      final name = role.name.text.trim();
      if (name.isEmpty) continue;
      final keys = await _keys(role);
      // A locked role with no code would be open to everyone.
      if (role.locked && keys.isEmpty) missing = name;
      roles.add(RoleRule(name, questions: role.questions, keys: keys));
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (missing.isNotEmpty) return _say('ตั้งรหัสให้ยศ $missing ก่อน');

    List<String> split(String text) => [
      for (final w in text.split(','))
        if (w.trim().isNotEmpty) w.trim(),
    ];
    final registerRole = (_registerPick ?? _registerOwn).trim();
    if (_register && registerRole.isEmpty) {
      return _say('ใส่ชื่อยศของ /register ก่อน');
    }

    // Reading it back applies Discord's limits.
    final setup = ServerSetup.decode(
      ServerSetup(
        commandRoom: _commandOn ? _commandRoom : '',
        roleRoom: _roleOn ? _roleRoom : '',
        buttons: _buttons,
        roles: roles,
        clear: _clear,
        clearPinned: _pinned,
        clearBots: _bots,
        clearPeople: _people,
        ticket: _ticket,
        spamLimit: _spam ? int.tryParse(_spamLimit.trim()) ?? 5 : 0,
        badWords: _words
            ? [
                for (final w in _badWords.split(','))
                  if (w.trim().isNotEmpty) w.trim(),
              ]
            : const [],
        blockLinks: _links,
        timeout: _timeout,
        bans: _bans,
        register: _register,
        registerRole: registerRole,
        registerQuestions: split(_registerAsk),
        commandOnly: _commandOn && _commandOnly,
        readOnlyRooms: _readOnly ? split(_readOnlyRooms) : const [],
        faq: {
          if (_faq)
            for (final line in _faqText.split('\n'))
              if (line.indexOf('=') > 0 && !line.trim().endsWith('='))
                line.substring(0, line.indexOf('=')).trim(): line
                    .substring(line.indexOf('=') + 1)
                    .trim(),
        },
        welcomeRoom: _welcome ? _welcomeRoom : '',
        quietGeneral: _welcome && _quiet,
      ).encode(),
    );
    final blocks = [
      TriggerBlock(
        TriggerType.command,
        value: '/setup',
        actions: [ActionBlock(ActionType.serverSetup, setup.encode())],
      ),
      if (_extra.isNotEmpty)
        ...combineTemplates(
          botTemplates.where((t) => _extra.contains(t.title)),
          const {},
        ),
    ];
    if (!progress.saveProject(
      widget.care ? 'บอทดูแลห้อง' : 'ตั้งเซิร์ฟเวอร์',
      blocks,
    )) {
      _say('โปรเจกต์เต็ม จึงไม่ได้บันทึกไว้');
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
    String? text,
    bool value,
    ValueChanged<bool> onChanged,
  ) => SwitchListTile(
    contentPadding: EdgeInsets.zero,
    title: Text(title),
    subtitle: text == null
        ? null
        : Text(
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

  Widget _roleCard(_Role role) => Container(
    key: ObjectKey(role),
    margin: const EdgeInsets.only(bottom: 10),
    padding: const EdgeInsets.all(12),
    decoration: cardDecoration(context),
    child: Material(
      type: MaterialType.transparency,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: role.name,
            decoration: InputDecoration(
              labelText: tr(context, 'ชื่อยศ', 'Role name'),
              suffixIcon: IconButton(
                tooltip: 'เอายศนี้ออก',
                icon: const Icon(Icons.close_rounded),
                onPressed: () => setState(() {
                  _roles.remove(role);
                  // After this frame, when its fields are gone.
                  WidgetsBinding.instance.addPostFrameCallback(
                    (_) => role.dispose(),
                  );
                }),
              ),
            ),
          ),
          Wrap(
            spacing: 8,
            children: [
              FilterChip(
                label: Text(tr(context, 'ถามชื่อ', 'Ask name')),
                selected: role.askName,
                onSelected: (v) => setState(() => role.askName = v),
              ),
              FilterChip(
                label: Text(tr(context, 'ถามอายุ', 'Ask age')),
                selected: role.askAge,
                onSelected: (v) => setState(() => role.askAge = v),
              ),
              FilterChip(
                label: Text(tr(context, 'ต้องมีรหัส', 'Needs a code')),
                selected: role.locked,
                onSelected: (v) => setState(() => role.locked = v),
              ),
            ],
          ),
          for (final c in role.own)
            TextField(
              key: ObjectKey(c),
              controller: c,
              maxLength: 45,
              decoration: InputDecoration(
                labelText: tr(context, 'คำถามของฉัน', 'My question'),
                suffixIcon: IconButton(
                  tooltip: 'เอาคำถามนี้ออก',
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => setState(() {
                    role.own.remove(c);
                    WidgetsBinding.instance.addPostFrameCallback(
                      (_) => c.dispose(),
                    );
                  }),
                ),
              ),
            ),
          if (role.asked < (role.locked ? 4 : 5))
            TextButton.icon(
              onPressed: () =>
                  setState(() => role.own.add(TextEditingController())),
              icon: const Icon(Icons.add_rounded),
              label: Text(tr(context, 'เพิ่มคำถาม', 'Add question')),
            ),
          if (role.locked)
            TextField(
              controller: role.code,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'รหัสของยศนี้',
                helperText:
                    'dev ที่อนุมัติแล้วใช้ key ตัวเองได้ (ถ้าคุณเป็นแอดมิน)',
                helperMaxLines: 2,
              ),
            ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final muted = TextStyle(color: context.colors.muted, fontSize: 12);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.care
              ? tr(context, 'บอทดูแลห้อง', 'Room care bot')
              : tr(context, 'ตั้งเซิร์ฟเวอร์', 'Server setup'),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              '1. เปิดสวิตช์  2. กดรันบอท  3. พิมพ์ /setup ใน Discord',
            ),
            Text('มีให้เสมอ: /help /info /setup', style: muted),
            _title(tr(context, 'ห้อง', 'Rooms')),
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
              'ทักคนเข้าใหม่',
              'ต้องเปิด Server Members Intent ใน Developer Portal',
              _welcome,
              (v) => _welcome = v,
            ),
            if (_welcome) ...[
              _field(
                'welcome-room',
                'ทักที่ห้องไหน',
                _welcomeRoom,
                (v) => _welcomeRoom = v,
              ),
              _switch(
                'ปิดข้อความเข้าร่วมในห้องทั่วไป',
                'ปิดข้อความของ Discord เอง (บอทต้องมี Manage Server)',
                _quiet,
                (v) => _quiet = v,
              ),
            ],
            _switch(
              'ห้องส่วนตัว /ticket',
              'เห็นเฉพาะคนเปิดและแอดมิน มีปุ่มปิด',
              _ticket,
              (v) => _ticket = v,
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
            _title(tr(context, 'ยศ (/getrole)', 'Roles (/getrole)')),
            for (final role in _roles) _roleCard(role),
            if (_roles.length < 10)
              OutlinedButton.icon(
                onPressed: () => setState(() => _roles.add(_Role(''))),
                icon: const Icon(Icons.add_rounded),
                label: Text(tr(context, 'เพิ่มยศ', 'Add role')),
              ),
            _title(tr(context, 'ล้างข้อความ', 'Clearing')),
            _switch(
              '/clear',
              'แอดมินลบได้ครั้งละ 1–100',
              _clear,
              (v) => _clear = v,
            ),
            if (_clear) ...[
              _switch('ลบข้อความของคน', null, _people, (v) => _people = v),
              _switch('ลบข้อความของบอท', null, _bots, (v) => _bots = v),
              _switch(
                'ลบข้อความที่ตรึงไว้ด้วย',
                null,
                _pinned,
                (v) => _pinned = v,
              ),
            ],
            _title(tr(context, 'ดูแลห้อง', 'Moderation')),
            _switch('กันสแปม', null, _spam, (v) => _spam = v),
            if (_spam)
              _field(
                'spam-limit',
                'ส่งได้กี่ข้อความใน 8 วินาที',
                _spamLimit,
                (v) => _spamLimit = v,
              ),
            _switch('กันคำหยาบ', null, _words, (v) => _words = v),
            if (_words)
              _field(
                'bad-words',
                'คำที่ห้าม คั่นด้วย ,',
                _badWords,
                (v) => _badWords = v,
              ),
            _switch('กันลิงก์', null, _links, (v) => _links = v),
            _switch(
              'ปิดปาก 5 นาทีด้วย',
              'นอกจากลบข้อความ แอดมินไม่ถูกตรวจ',
              _timeout,
              (v) => _timeout = v,
            ),
            _switch(
              '/ban /kick /mute',
              'ใช้ได้เฉพาะคนที่มีสิทธิ์นั้นในเซิร์ฟเวอร์',
              _bans,
              (v) => _bans = v,
            ),
            _title(tr(context, 'สมัครสมาชิก', 'Registration')),
            _switch(
              '/register',
              'ถามคำถามในหน้าต่าง แล้วให้ยศ',
              _register,
              (v) => _register = v,
            ),
            if (_register) ...[
              DropdownButtonFormField<String?>(
                initialValue: _registerPick,
                decoration: const InputDecoration(labelText: 'ให้ยศไหน'),
                items: [
                  for (final name in {
                    'สมาชิก',
                    for (final r in _roles)
                      if (r.name.text.trim().isNotEmpty) r.name.text.trim(),
                  })
                    DropdownMenuItem(value: name, child: Text(name)),
                  const DropdownMenuItem(value: null, child: Text('กำหนดเอง')),
                ],
                onChanged: (v) => setState(() => _registerPick = v),
              ),
              if (_registerPick == null)
                _field(
                  'register-role',
                  'ชื่อยศใหม่',
                  _registerOwn,
                  (v) => _registerOwn = v,
                ),
              _field(
                'register-ask',
                'คำถาม คั่นด้วย , (เว้นว่าง = ไม่ถาม)',
                _registerAsk,
                (v) => _registerAsk = v,
              ),
            ],
            _title(tr(context, 'ห้องและคำตอบ', 'Rooms and answers')),
            if (_commandOn)
              _switch(
                'ห้องคำสั่ง พิมพ์ได้แค่ /',
                'ข้อความคุยในห้องนั้นจะถูกลบ',
                _commandOnly,
                (v) => _commandOnly = v,
              ),
            _switch(
              'ห้องอ่านอย่างเดียว',
              'เฉพาะแอดมินพิมพ์ได้',
              _readOnly,
              (v) => _readOnly = v,
            ),
            if (_readOnly)
              _field(
                'readonly-rooms',
                'ชื่อห้อง คั่นด้วย ,',
                _readOnlyRooms,
                (v) => _readOnlyRooms = v,
              ),
            _switch(
              '/faq ตอบคำถามปัญหา',
              'บรรทัดละข้อ เขียนแบบ ปัญหา=คำตอบ',
              _faq,
              (v) => _faq = v,
            ),
            if (_faq)
              TextFormField(
                key: const ValueKey('faq-text'),
                initialValue: _faqText,
                onChanged: (v) => _faqText = v,
                minLines: 4,
                maxLines: 10,
              ),
            _title(tr(context, 'เพิ่มจากเทมเพลต', 'Add from templates')),
            for (final template in botTemplates.where((t) => !t.adminOnly))
              _switch(
                trData(context, template.title),
                trData(context, template.text),
                _extra.contains(template.title),
                (v) => v
                    ? _extra.add(template.title)
                    : _extra.remove(template.title),
              ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: tr(context, 'สร้างและไปรันบอท', 'Create and run'),
              onPressed: _busy ? null : _run,
            ),
            const SizedBox(height: 8),
            Text(
              'บอทต้องมีสิทธิ์ Manage Channels, Manage Roles, Manage Messages, '
              'Moderate Members, Ban Members, Kick Members, Add Reactions, Read Message History และ Send Messages '
              'ถ้าเปิดการดูแลห้อง ต้องเปิด Message Content Intent ด้วย',
              style: muted,
            ),
          ],
        ),
      ),
    );
  }
}
