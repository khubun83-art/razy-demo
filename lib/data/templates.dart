import 'package:flutter/material.dart';

import 'blocks.dart';

/// The only things a learner fills in.
enum TemplateField {
  name('ชื่อบอท', 'razybot'),
  room('ชื่อห้อง คั่นด้วย , (เว้นว่าง = ไม่จำกัด)', ''),
  role('ชื่อยศ', 'สมาชิก'),
  devRole('ยศนักพัฒนา', 'dev'),
  staff('ห้องผู้ดูแล (สร้างเป็นห้องส่วนตัว)', 'razy-staff'),
  image('ลิงก์รูป (https) ค่าเดิมคือมาสคอต', mascotUrl);

  const TemplateField(this.label, this.initial);

  final String label;
  final String initial;
}

/// Extras a learner can switch on or off.
enum TemplateOption {
  askName('ถามชื่อ'),
  askAge('ถามอายุ'),
  askOther('ถามคำถามของฉันเอง'),
  giveRole('ให้ยศ'),
  picture('แนบรูปภาพ'),
  count('บอกจำนวนสมาชิก');

  const TemplateOption(this.label);

  final String label;

  bool get isQuestion => this == askName || this == askAge || this == askOther;
}

/// What the learner chose for one template.
class TemplateInput {
  const TemplateInput(
    this.name,
    this.room,
    this.role,
    this.image,
    this.on,
    this.question, [
    this.staff = 'razy-staff',
    this.devRole = 'dev',
  ]);

  final String name;
  final String room;
  final String role;
  final String image;
  final Set<TemplateOption> on;
  final String question;
  final String staff;
  final String devRole;

  /// The questions switched on, as the "ask" block takes them.
  String get asks => [
    if (on.contains(TemplateOption.askName)) 'ชื่อ',
    if (on.contains(TemplateOption.askAge)) 'อายุ',
    if (on.contains(TemplateOption.askOther) && question.trim().isNotEmpty)
      question.trim(),
  ].join(',');
}

class BotTemplate {
  const BotTemplate(
    this.title,
    this.text,
    this.icon,
    this.fields,
    this._build, {
    this.options = const [],
    this.defaults = const {},
    this.adminOnly = false,
  });

  /// Shown only in the admin's Discord tab.
  final bool adminOnly;

  final String title;
  final String text;
  final IconData icon;
  final List<TemplateField> fields;
  final List<TemplateOption> options;

  /// Options that start switched on.
  final Set<TemplateOption> defaults;
  final List<TriggerBlock> Function(TemplateInput input) _build;

  List<TriggerBlock> build(
    Map<TemplateField, String> values, {
    Set<TemplateOption>? on,
    String question = '',
  }) {
    String get(TemplateField f) {
      final v = values[f]?.trim() ?? '';
      return v.isEmpty ? f.initial : v;
    }

    final blocks = _build(
      TemplateInput(
        get(TemplateField.name),
        get(TemplateField.room),
        get(TemplateField.role),
        get(TemplateField.image),
        on ?? defaults,
        question,
        get(TemplateField.staff),
        get(TemplateField.devRole),
      ),
    );
    return withHelp(
      blocks,
      get(TemplateField.name),
      get(TemplateField.room) == TemplateField.room.initial
          ? ''
          : get(TemplateField.room),
    );
  }
}

/// What each template command does, for /help.
const _about = {
  '/rules': 'ดูกติกา',
  '/getrole': 'เลือก type เป็น person หรือ dev แล้วกรอกชื่อ',
  '/dice': 'ทอยลูกเต๋า',
  '/coin': 'ออกหัวหรือก้อย',
  '/luck': 'ดูดวง',
  '/report': 'แจ้งปัญหา จะมีหน้าต่างให้กรอก',
  '/suggest': 'เสนอความคิดเห็น จะมีหน้าต่างให้กรอก',
  '/register': 'ลงทะเบียน',
  '/role': 'รับยศ',
  '/unrole': 'คืนยศ',
  '/announce': 'ประกาศ (เฉพาะแอดมิน) พิมพ์ข้อความในช่อง text',
};

/// Replaces any `/help` with one that lists every command in [blocks].
List<TriggerBlock> withHelp(
  List<TriggerBlock> blocks,
  String name,
  String room,
) {
  final rest = [
    for (final b in blocks)
      if (!(b.isSlash && b.slashName == 'help')) b,
  ];
  final lines = <String>{
    for (final b in rest)
      if (b.isSlash)
        '/${b.slashName} — ${_about['/${b.slashName}'] ?? 'คำสั่งของบอท'}',
  };
  // Join-only bots have no command to explain.
  if (lines.isEmpty) return rest;
  return [
    _on(TriggerType.command, room, [
      _a(ActionType.embed, '$name ใช้ยังไง'),
      _a(ActionType.send, ['/help — ดูคำสั่งทั้งหมด', ...lines].join('\n')),
    ], '/help'),
    ...rest,
  ];
}

/// Joins templates into one bot. When two answer the same command the first
/// one wins; join and leave blocks all stay.
List<TriggerBlock> combineTemplates(
  Iterable<BotTemplate> chosen,
  Map<TemplateField, String> values,
) {
  final seen = <String>{};
  final all = [
    for (final template in chosen)
      for (final b in template.build(values))
        if (!b.type.isMessage ||
            seen.add('${b.type.name} ${b.value.trim()} ${b.room}'))
          b,
  ];
  final name = values[TemplateField.name]?.trim() ?? '';
  final room = values[TemplateField.room]?.trim() ?? '';
  return withHelp(all, name.isEmpty ? TemplateField.name.initial : name, room);
}

TriggerBlock _on(
  TriggerType type,
  String room,
  List<ActionBlock> actions, [
  String? value,
]) => TriggerBlock(type, value: value, channel: room, actions: actions);

ActionBlock _a(ActionType type, [String? value]) => ActionBlock(type, value);

final botTemplates = [
  BotTemplate(
    'บอทช่วยเหลือ',
    '/help บอกคำสั่ง และ /rules บอกกติกา',
    Icons.help_rounded,
    [TemplateField.name, TemplateField.room],
    (i) => [
      _on(TriggerType.command, i.room, [
        _a(ActionType.embed, '${i.name} ช่วยอะไรได้บ้าง'),
        _a(ActionType.send, 'พิมพ์ /rules เพื่อดูกติกา'),
      ], '/help'),
      _on(TriggerType.command, i.room, [
        _a(ActionType.reply, 'สุภาพ ไม่สแปม และช่วยเหลือกัน'),
      ], '/rules'),
    ],
  ),
  BotTemplate(
    'บอทเกม',
    '/dice ทอยเต๋า /coin หัวก้อย /luck ดูดวง',
    Icons.casino_rounded,
    [TemplateField.room],
    (i) => [
      _on(TriggerType.command, i.room, [_a(ActionType.dice, '6')], '/dice'),
      _on(TriggerType.command, i.room, [
        _a(ActionType.random, 'หัว,ก้อย'),
      ], '/coin'),
      _on(TriggerType.command, i.room, [
        _a(ActionType.random, 'ดวงดีมาก,ดวงกลาง ๆ,ระวังหน่อยนะ'),
      ], '/luck'),
    ],
  ),
  BotTemplate(
    'บอทแจ้งปัญหา',
    '/report กรอกปัญหา แล้วส่งเข้าห้องผู้ดูแล',
    Icons.bug_report_rounded,
    [TemplateField.room, TemplateField.staff],
    (i) => [
      _on(TriggerType.command, i.room, [
        _a(ActionType.ask, 'เรื่อง,รายละเอียด'),
        _a(ActionType.forward, i.staff),
        _a(ActionType.reply, 'รับเรื่องแล้ว ผู้ดูแลจะตรวจให้'),
      ], '/report'),
    ],
  ),
  BotTemplate(
    'บอทเสนอความคิดเห็น',
    '/suggest ส่งไอเดียเข้าห้องผู้ดูแล',
    Icons.lightbulb_rounded,
    [TemplateField.room, TemplateField.staff],
    (i) => [
      _on(TriggerType.command, i.room, [
        _a(ActionType.ask, 'ไอเดียของคุณ'),
        _a(ActionType.forward, i.staff),
        _a(ActionType.reply, 'ขอบคุณสำหรับความคิดเห็น'),
      ], '/suggest'),
    ],
  ),
  BotTemplate(
    'บอทดูแลเซิร์ฟเวอร์',
    'กันลิงก์เชิญ /announce สำหรับแอดมิน /report และ /rules',
    Icons.admin_panel_settings_rounded,
    [TemplateField.name, TemplateField.room, TemplateField.staff],
    (i) => [
      // Links are removed in every room, not only the command room.
      _on(TriggerType.contains, '', [
        _a(ActionType.forward, i.staff),
        _a(ActionType.delete),
        _a(ActionType.send, 'ห้ามโพสต์ลิงก์เชิญ'),
      ], 'discord.gg/'),
      _on(TriggerType.startsWith, i.room, [
        ActionBlock.when(
          Condition.isAdmin,
          null,
          [_a(ActionType.embed, 'ประกาศจาก ${i.name}'), _a(ActionType.echo)],
          [_a(ActionType.reply, 'เฉพาะแอดมินเท่านั้น')],
        ),
      ], '/announce'),
      _on(TriggerType.command, i.room, [
        _a(ActionType.ask, 'เรื่อง,รายละเอียด'),
        _a(ActionType.forward, i.staff),
        _a(ActionType.reply, 'รับเรื่องแล้ว'),
      ], '/report'),
      _on(TriggerType.command, i.room, [
        _a(ActionType.reply, 'สุภาพ ไม่สแปม และช่วยเหลือกัน'),
      ], '/rules'),
    ],
    adminOnly: true,
  ),
  BotTemplate(
    'บอทรับยศ person/dev',
    '/getrole เลือกประเภท กรอกชื่อ แล้วได้ยศกับเธรดส่วนตัว',
    Icons.how_to_reg_rounded,
    [TemplateField.room, TemplateField.role, TemplateField.devRole],
    (i) => [
      _on(TriggerType.command, i.room, [
        _a(ActionType.rolePanel, '${i.role};${i.devRole}'),
      ], '/getrole'),
    ],
  ),
  BotTemplate(
    'บอทลงทะเบียน',
    '/register ถามข้อมูลในหน้าต่าง แล้วให้ยศ',
    Icons.assignment_ind_rounded,
    [TemplateField.room, TemplateField.role],
    (i) => [
      _on(TriggerType.command, i.room, [
        if (i.asks.isNotEmpty) _a(ActionType.ask, i.asks),
        if (i.on.contains(TemplateOption.giveRole)) _a(ActionType.role, i.role),
        _a(ActionType.reply, 'ลงทะเบียนเรียบร้อย'),
      ], '/register'),
    ],
    options: [
      TemplateOption.askName,
      TemplateOption.askAge,
      TemplateOption.askOther,
      TemplateOption.giveRole,
    ],
    defaults: {TemplateOption.askName, TemplateOption.giveRole},
  ),
  BotTemplate(
    'บอทรับยศ',
    '/role รับยศ และ /unrole คืนยศ',
    Icons.shield_rounded,
    [TemplateField.room, TemplateField.role],
    (i) => [
      _on(TriggerType.command, i.room, [
        if (i.asks.isNotEmpty) _a(ActionType.ask, i.asks),
        _a(ActionType.role, i.role),
        _a(ActionType.reply, 'ให้ยศ ${i.role} แล้ว'),
      ], '/role'),
      _on(TriggerType.command, i.room, [
        _a(ActionType.unrole, i.role),
        _a(ActionType.reply, 'ถอดยศ ${i.role} แล้ว'),
      ], '/unrole'),
    ],
    options: [
      TemplateOption.askName,
      TemplateOption.askAge,
      TemplateOption.askOther,
    ],
  ),
  BotTemplate(
    'บอทต้อนรับ',
    'ทักสมาชิกใหม่ และบอกลาคนที่ออก',
    Icons.waving_hand_rounded,
    TemplateField.values,
    (i) => [
      _on(TriggerType.join, i.room, [
        _a(ActionType.mention, 'ยินดีต้อนรับ เราคือ ${i.name}'),
        if (i.on.contains(TemplateOption.giveRole)) _a(ActionType.role, i.role),
        if (i.on.contains(TemplateOption.picture))
          _a(ActionType.image, i.image),
        if (i.on.contains(TemplateOption.count))
          _a(ActionType.count, 'ตอนนี้มีสมาชิก'),
        // A form can only open from a command, not on joining.
        if (i.asks.isNotEmpty)
          _a(ActionType.send, 'พิมพ์ /register เพื่อแนะนำตัว'),
      ]),
      _on(TriggerType.leave, i.room, [_a(ActionType.send, 'แล้วพบกันใหม่')]),
      if (i.asks.isNotEmpty)
        _on(TriggerType.command, i.room, [
          _a(ActionType.ask, i.asks),
          _a(ActionType.reply, 'ยินดีที่ได้รู้จัก'),
        ], '/register'),
    ],
    options: TemplateOption.values,
    defaults: {
      TemplateOption.giveRole,
      TemplateOption.picture,
      TemplateOption.count,
    },
  ),
  BotTemplate(
    'บอทกันลิงก์เชิญ',
    'ลบข้อความที่โพสต์ลิงก์เชิญเซิร์ฟเวอร์อื่น',
    Icons.gpp_good_rounded,
    [TemplateField.room],
    (i) => [
      _on(TriggerType.contains, i.room, [
        _a(ActionType.delete),
        _a(ActionType.send, 'ห้ามโพสต์ลิงก์เชิญ'),
      ], 'discord.gg/'),
    ],
  ),
  BotTemplate(
    'บอทประกาศ',
    '/announce ข้อความ ใช้ได้เฉพาะแอดมิน',
    Icons.campaign_rounded,
    [TemplateField.name, TemplateField.room, TemplateField.image],
    (i) => [
      _on(TriggerType.startsWith, i.room, [
        ActionBlock.when(
          Condition.isAdmin,
          null,
          [
            _a(ActionType.embed, 'ประกาศจาก ${i.name}'),
            _a(ActionType.echo),
            if (i.on.contains(TemplateOption.picture))
              _a(ActionType.image, i.image),
          ],
          [_a(ActionType.reply, 'เฉพาะแอดมินเท่านั้น')],
        ),
      ], '/announce'),
    ],
    options: [TemplateOption.picture],
    defaults: {TemplateOption.picture},
  ),
];
