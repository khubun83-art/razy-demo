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

class BotTemplate {
  const BotTemplate(this.title, this.text, this.icon, this.fields, this._build);

  final String title;
  final String text;
  final IconData icon;
  final List<TemplateField> fields;
  final List<TriggerBlock> Function(
    String name,
    String room,
    String role,
    String image,
  )
  _build;

  List<TriggerBlock> build(Map<TemplateField, String> values) {
    String get(TemplateField f) {
      final v = values[f]?.trim() ?? '';
      return v.isEmpty ? f.initial : v;
    }

    return _build(
      get(TemplateField.name),
      get(TemplateField.room),
      get(TemplateField.role),
      get(TemplateField.image),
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
    (name, room, role, image) => [
      _on(TriggerType.command, room, [
        _a(ActionType.embed, '$name ช่วยอะไรได้บ้าง'),
        _a(ActionType.send, 'พิมพ์ /rules เพื่อดูกติกา'),
      ], '/help'),
      _on(TriggerType.command, room, [
        _a(ActionType.reply, 'สุภาพ ไม่สแปม และช่วยเหลือกัน'),
      ], '/rules'),
    ],
  ),
  BotTemplate(
    'บอทเกม',
    '/dice ทอยเต๋า /coin หัวก้อย /luck ดูดวง',
    Icons.casino_rounded,
    [TemplateField.room],
    (name, room, role, image) => [
      _on(TriggerType.command, room, [_a(ActionType.dice, '6')], '/dice'),
      _on(TriggerType.command, room, [
        _a(ActionType.random, 'หัว,ก้อย'),
      ], '/coin'),
      _on(TriggerType.command, room, [
        _a(ActionType.random, 'ดวงดีมาก,ดวงกลาง ๆ,ระวังหน่อยนะ'),
      ], '/luck'),
    ],
  ),
  BotTemplate(
    'บอทรับยศ',
    '/role รับยศ และ /unrole คืนยศ',
    Icons.shield_rounded,
    [TemplateField.room, TemplateField.role],
    (name, room, role, image) => [
      _on(TriggerType.command, room, [
        _a(ActionType.role, role),
        _a(ActionType.reply, 'ให้ยศ $role แล้ว'),
      ], '/role'),
      _on(TriggerType.command, room, [
        _a(ActionType.unrole, role),
        _a(ActionType.reply, 'ถอดยศ $role แล้ว'),
      ], '/unrole'),
    ],
  ),
  BotTemplate(
    'บอทต้อนรับ',
    'ทักสมาชิกใหม่ ให้ยศ และบอกลาคนที่ออก',
    Icons.waving_hand_rounded,
    TemplateField.values,
    (name, room, role, image) => [
      _on(TriggerType.join, room, [
        _a(ActionType.mention, 'ยินดีต้อนรับ เราคือ $name'),
        _a(ActionType.role, role),
        _a(ActionType.image, image),
        _a(ActionType.count, 'ตอนนี้มีสมาชิก'),
      ]),
      _on(TriggerType.leave, room, [_a(ActionType.send, 'แล้วพบกันใหม่')]),
    ],
  ),
  BotTemplate(
    'บอทกันลิงก์เชิญ',
    'ลบข้อความที่โพสต์ลิงก์เชิญเซิร์ฟเวอร์อื่น',
    Icons.gpp_good_rounded,
    [TemplateField.room],
    (name, room, role, image) => [
      _on(TriggerType.contains, room, [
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
    (name, room, role, image) => [
      _on(TriggerType.startsWith, room, [
        ActionBlock.when(
          Condition.isAdmin,
          null,
          [
            _a(ActionType.embed, 'ประกาศจาก $name'),
            _a(ActionType.echo),
            _a(ActionType.image, image),
          ],
          [_a(ActionType.reply, 'เฉพาะแอดมินเท่านั้น')],
        ),
      ], '/announce'),
    ],
  ),
];
