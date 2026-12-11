import 'package:flutter/material.dart';

import 'blocks.dart';

/// The only things a learner fills in.
enum TemplateField {
  name('ชื่อบอท', 'razybot'),
  room('ชื่อห้อง (เว้นว่าง = ไม่จำกัด)', ''),
  role('ชื่อยศ', 'สมาชิก'),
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
    this.question,
  );

  final String name;
  final String room;
  final String role;
  final String image;
  final Set<TemplateOption> on;
  final String question;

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
  });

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

    return _build(
      TemplateInput(
        get(TemplateField.name),
        get(TemplateField.room),
        get(TemplateField.role),
        get(TemplateField.image),
        on ?? defaults,
        question,
      ),
    );
  }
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
