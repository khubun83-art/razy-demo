import 'dart:convert';

import 'package:flutter/material.dart';

/// Blocks that start a stack: when something happens.
enum TriggerType {
  command('เมื่อมีคนพิมพ์คำสั่ง', 'คำสั่ง', '!ping', Icons.terminal_rounded),
  startsWith(
    'เมื่อข้อความขึ้นต้นด้วย',
    'คำนำหน้า',
    '!say',
    Icons.keyboard_rounded,
  ),
  contains('เมื่อข้อความมีคำว่า', 'คำ', 'สวัสดี', Icons.search_rounded),
  join('เมื่อมีสมาชิกใหม่เข้า', null, '', Icons.person_add_rounded),
  leave('เมื่อมีสมาชิกออก', null, '', Icons.person_remove_rounded),
  ready('เมื่อบอทออนไลน์', null, '', Icons.power_settings_new_rounded);

  const TriggerType(this.label, this.field, this.initial, this.icon);

  final String label;

  /// Name of the text input, or null when the block has none.
  final String? field;
  final String initial;
  final IconData icon;

  bool get isMessage =>
      this == command || this == startsWith || this == contains;

  /// Actions that make sense under this trigger.
  List<ActionType> get actions => switch (this) {
    // Only a "starts with" trigger has text left over to repeat.
    startsWith => [
      for (final a in ActionType.values)
        if (a != ActionType.status) a,
    ],
    command || contains => [
      for (final a in ActionType.values)
        if (a != ActionType.echo && a != ActionType.status) a,
    ],
    join => const [
      ActionType.send,
      ActionType.mention,
      ActionType.embed,
      ActionType.random,
      ActionType.dm,
      ActionType.role,
      ActionType.nick,
      ActionType.dice,
      ActionType.count,
      ActionType.timeout,
      ActionType.repeat,
      ActionType.wait,
    ],
    // A member who left cannot be messaged or given anything.
    leave => const [
      ActionType.send,
      ActionType.mention,
      ActionType.embed,
      ActionType.random,
      ActionType.dice,
      ActionType.count,
      ActionType.repeat,
      ActionType.wait,
    ],
    ready => const [
      ActionType.log,
      ActionType.status,
      ActionType.repeat,
      ActionType.wait,
    ],
  };
}

/// Blocks connected under a trigger.
enum ActionType {
  send('ส่งข้อความ', 'ข้อความ', 'pong', Icons.send_rounded),
  reply('ตอบกลับคนส่ง', 'ข้อความ', 'ว่าไง!', Icons.reply_rounded),
  when('ถ้า…ไม่งั้น', null, '', Icons.call_split_rounded),
  react('กดอีโมจิ', 'อีโมจิ', '👍', Icons.add_reaction_rounded),
  wait('รอ', 'วินาที', '2', Icons.timer_rounded),
  log('พิมพ์ในคอนโซล', 'ข้อความ', 'บอทพร้อมแล้ว', Icons.article_rounded),
  embed('ส่งการ์ด Embed', 'หัวข้อ', 'ประกาศ', Icons.dashboard_rounded),
  random('สุ่มคำตอบ', 'คั่นด้วย ,', 'หัว,ก้อย', Icons.casino_rounded),
  dm('ส่งข้อความส่วนตัว', 'ข้อความ', 'สวัสดี', Icons.mail_rounded),
  role('ให้ยศ', 'ชื่อยศ', 'สมาชิก', Icons.shield_rounded),
  delete('ลบข้อความนั้น', null, '', Icons.delete_rounded),
  echo('พูดตามที่พิมพ์', null, '', Icons.record_voice_over_rounded),
  mention('เมนชั่นคนพิมพ์', 'ข้อความ', 'สวัสดี', Icons.alternate_email_rounded),
  nick('ตั้งชื่อเล่นให้', 'ชื่อเล่น', 'นักเรียนดี', Icons.badge_rounded),
  pin('ปักหมุดข้อความนั้น', null, '', Icons.push_pin_rounded),
  typing('แสดงกำลังพิมพ์', 'วินาที', '2', Icons.more_horiz_rounded),
  repeat('ทำซ้ำ', 'ครั้ง', '3', Icons.repeat_rounded),
  status('ตั้งสถานะบอท', 'กำลังเล่น', 'razybot', Icons.circle_rounded),
  dice('ทอยลูกเต๋า', 'จำนวนหน้า', '6', Icons.casino_outlined),
  count('บอกจำนวนสมาชิก', 'ข้อความนำ', 'สมาชิกตอนนี้', Icons.groups_rounded),
  unrole('ถอดยศ', 'ชื่อยศ', 'สมาชิก', Icons.remove_moderator_rounded),
  thread('สร้างเธรด', 'ชื่อเธรด', 'คุยกันต่อ', Icons.forum_rounded),
  timeout('ปิดปากชั่วคราว', 'นาที', '5', Icons.volume_off_rounded);

  const ActionType(this.label, this.field, this.initial, this.icon);

  final String label;

  /// Name of the text input, or null when the block has none.
  final String? field;
  final String initial;
  final IconData icon;
}

/// What an if/else block checks about the message.
enum Condition {
  contains('ข้อความมีคำว่า', 'คำ', 'สวัสดี'),
  hasRole('คนพิมพ์มียศ', 'ชื่อยศ', 'สมาชิก'),
  isAdmin('คนพิมพ์เป็นแอดมิน', null, ''),
  chance('สุ่มโอกาส', 'เปอร์เซ็นต์', '50'),
  longerThan('ข้อความยาวเกิน', 'ตัวอักษร', '100');

  const Condition(this.label, this.field, this.initial);

  final String label;
  final String? field;
  final String initial;
}

class ActionBlock {
  ActionBlock(ActionType type, [String? value])
    : this._(type, value, Condition.contains, null, null);

  /// A block that does its [then] blocks several times.
  ActionBlock.repeat([String? times, List<ActionBlock>? then])
    : this._(ActionType.repeat, times, Condition.contains, then, null);

  /// An if/else block; its [value] belongs to the condition.
  ActionBlock.when(
    Condition condition, [
    String? value,
    List<ActionBlock>? then,
    List<ActionBlock>? otherwise,
  ]) : this._(ActionType.when, value, condition, then, otherwise);

  ActionBlock._(
    this.type,
    String? value,
    this.condition,
    List<ActionBlock>? then,
    List<ActionBlock>? otherwise,
  ) : value =
          value ?? (type == ActionType.when ? condition.initial : type.initial),
      then = then ?? [],
      otherwise = otherwise ?? [];

  final ActionType type;
  String value;
  Condition condition;
  final List<ActionBlock> then;
  final List<ActionBlock> otherwise;

  bool get isContainer => type == ActionType.when || type == ActionType.repeat;

  /// How many nested levels this block holds, itself included.
  int get depth => !isContainer
      ? 0
      : 1 +
            [
              ...then,
              ...otherwise,
            ].fold(0, (d, a) => a.depth > d ? a.depth : d);
}

Map<String, dynamic> _actionToJson(ActionBlock a) => {
  'type': a.type.name,
  'value': a.value,
  if (a.type == ActionType.when) 'condition': a.condition.name,
  if (a.isContainer) 'then': [for (final b in a.then) _actionToJson(b)],
  if (a.type == ActionType.when)
    'otherwise': [for (final b in a.otherwise) _actionToJson(b)],
};

/// Blocks as plain data, to save with the learner's progress.
List<Map<String, dynamic>> blocksToJson(List<TriggerBlock> blocks) => [
  for (final t in blocks)
    {
      'type': t.type.name,
      'value': t.value,
      if (t.channel.isNotEmpty) 'channel': t.channel,
      'actions': [for (final a in t.actions) _actionToJson(a)],
    },
];

ActionBlock? _actionFromJson(Object? json) {
  if (json is! Map) return null;
  final type = ActionType.values.asNameMap()[json['type']];
  if (type == null) return null;
  final value = json['value'] is String ? json['value'] as String : null;
  List<ActionBlock> list(Object? raw) => [
    if (raw is List)
      for (final item in raw) ?_actionFromJson(item),
  ];
  return switch (type) {
    ActionType.when => ActionBlock.when(
      Condition.values.asNameMap()[json['condition']] ?? Condition.contains,
      value,
      list(json['then']),
      list(json['otherwise']),
    ),
    ActionType.repeat => ActionBlock.repeat(value, list(json['then'])),
    _ => ActionBlock(type, value),
  };
}

/// Reads saved blocks back. Anything unreadable is skipped.
List<TriggerBlock> blocksFromJson(Object? json) => [
  if (json is List)
    for (final item in json)
      if (item is Map && TriggerType.values.asNameMap()[item['type']] != null)
        TriggerBlock(
          TriggerType.values.asNameMap()[item['type']]!,
          value: item['value'] is String ? item['value'] as String : null,
          channel: item['channel'] is String ? item['channel'] as String : '',
          actions: [
            if (item['actions'] is List)
              for (final a in item['actions'] as List) ?_actionFromJson(a),
          ],
        ),
];

/// Every block in a list, including those inside if/else branches.
Iterable<ActionBlock> allActions(Iterable<ActionBlock> actions) =>
    _all(actions);

Iterable<ActionBlock> _all(Iterable<ActionBlock> actions) =>
    actions.expand((a) => [a, ..._all(a.then), ..._all(a.otherwise)]);

class TriggerBlock {
  TriggerBlock(
    this.type, {
    String? value,
    this.channel = '',
    List<ActionBlock>? actions,
  }) : value = value ?? type.initial,
       actions = actions ?? [];

  final TriggerType type;
  String value;

  /// Room name the block is limited to, or empty for no limit. Join and
  /// leave blocks post there instead of the system channel.
  String channel;
  final List<ActionBlock> actions;

  /// [channel] as typed, without a leading `#`.
  String get room => channel.trim().replaceFirst(RegExp('^#'), '');
}

// A JSON string is also a valid Python and JavaScript string literal.
String _quote(String text) => jsonEncode(text);

num _seconds(String text) {
  final n = num.tryParse(text.trim());
  return n == null || !n.isFinite || n < 0 ? 1 : n.clamp(0, 3600);
}

num _percent(String text) {
  final n = num.tryParse(text.trim());
  return n == null || !n.isFinite ? 50 : n.clamp(0, 100);
}

List<String> _choices(String text) {
  final items = [
    for (final part in text.split(','))
      if (part.trim().isNotEmpty) part.trim(),
  ];
  return items.isEmpty ? ['...'] : items;
}

int _times(String text) {
  final n = int.tryParse(text.trim());
  return n == null ? 1 : n.clamp(1, 10);
}

int _sides(String text) {
  final n = int.tryParse(text.trim());
  return n == null ? 6 : n.clamp(2, 1000);
}

int _length(String text) {
  final n = int.tryParse(text.trim());
  return n == null ? 100 : n.clamp(0, 4000);
}

String _title(String text) => text.trim().isEmpty ? 'razybot' : text.trim();

/// A message block with an empty text would match every message.
Iterable<TriggerBlock> _usable(List<TriggerBlock> blocks) =>
    blocks.where((b) => !b.type.isMessage || b.value.trim().isNotEmpty);

String _pyTest(ActionBlock a) => switch (a.condition) {
  Condition.contains => '${_quote(a.value.trim())} in message.content',
  Condition.hasRole =>
    'message.guild and discord.utils.get(message.author.roles, name=${_quote(a.value.trim())})',
  Condition.isAdmin =>
    'message.guild and message.author.guild_permissions.administrator',
  Condition.chance => 'random.random() * 100 < ${_percent(a.value)}',
  Condition.longerThan => 'len(message.content) > ${_length(a.value)}',
};

String _jsTest(ActionBlock a) => switch (a.condition) {
  Condition.contains => 'message.content.includes(${_quote(a.value.trim())})',
  Condition.hasRole =>
    'message.member?.roles.cache.some((r) => r.name === ${_quote(a.value.trim())})',
  Condition.isAdmin => 'message.member?.permissions.has("Administrator")',
  Condition.chance => 'Math.random() * 100 < ${_percent(a.value)}',
  Condition.longerThan => 'message.content.length > ${_length(a.value)}',
};

String generatePython(List<TriggerBlock> blocks) {
  final used = _usable(blocks).toList();
  final messages = used.where((b) => b.type.isMessage).toList();
  final joins = used.where((b) => b.type == TriggerType.join).toList();
  final readies = used.where((b) => b.type == TriggerType.ready).toList();
  final leaves = used.where((b) => b.type == TriggerType.leave).toList();
  final waits = used.any(
    (b) => _all(b.actions)
        .any((a) => a.type == ActionType.wait || a.type == ActionType.typing),
  );

  // A server may have no system channel, so sends there are guarded.
  List<String> post(String channel, String what) => channel != 'message.channel'
      ? ['if $channel:', '    await $channel.send($what)']
      : ['await $channel.send($what)'];

  List<String> body(
    Iterable<ActionBlock> actions,
    String channel, [
    String prefix = '',
  ]) => [
    for (final a in actions)
      ...switch (a.type) {
        ActionType.send => post(channel, _quote(a.value)),
        ActionType.embed => post(
          channel,
          'embed=discord.Embed(title=${_quote(_title(a.value))})',
        ),
        ActionType.random => post(
          channel,
          'random.choice(${jsonEncode(_choices(a.value))})',
        ),
        ActionType.dm => [
          'await ${channel == 'message.channel' ? 'message.author' : 'member'}'
              '.send(${_quote(a.value)})',
        ],
        ActionType.role when channel == 'message.channel' => [
          'if message.guild:',
          '    role = discord.utils.get(message.guild.roles, name=${_quote(a.value.trim())})',
          '    if role:',
          '        await message.author.add_roles(role)',
        ],
        ActionType.role => [
          'role = discord.utils.get(member.guild.roles, name=${_quote(a.value.trim())})',
          'if role:',
          '    await member.add_roles(role)',
        ],
        ActionType.dice => post(
          channel,
          'f"🎲 {random.randint(1, ${_sides(a.value)})}"',
        ),
        ActionType.count when channel == 'message.channel' => [
          'if message.guild:',
          '    await message.channel.send(${_quote('${a.value} ')} + str(message.guild.member_count))',
        ],
        ActionType.count => post(
          channel,
          '${_quote('${a.value} ')} + str(member.guild.member_count)',
        ),
        ActionType.unrole => [
          'if message.guild:',
          '    role = discord.utils.get(message.guild.roles, name=${_quote(a.value.trim())})',
          '    if role:',
          '        await message.author.remove_roles(role)',
        ],
        ActionType.thread => [
          'if message.guild:',
          '    await message.create_thread(name=${_quote(_title(a.value))})',
        ],
        ActionType.timeout => [
          if (channel == 'message.channel') 'if message.guild:',
          for (final line in [
            'try:',
            '    await ${channel == 'message.channel' ? 'message.author' : 'member'}'
                '.timeout(datetime.timedelta(minutes=${_seconds(a.value)}))',
            'except discord.Forbidden:',
            '    pass',
          ])
            channel == 'message.channel' ? '    $line' : line,
        ],
        ActionType.delete => ['await message.delete()'],
        ActionType.echo => [
          'await message.channel.send(message.content[len(${_quote(prefix)}):].strip() or "...")',
        ],
        ActionType.reply => ['await message.reply(${_quote(a.value)})'],
        ActionType.react => [
          'await message.add_reaction(${_quote(a.value.trim())})',
        ],
        ActionType.wait => ['await asyncio.sleep(${_seconds(a.value)})'],
        ActionType.log => ['print(${_quote(a.value)})'],
        ActionType.mention => post(
          channel,
          '${channel == 'message.channel' ? 'message.author' : 'member'}'
          '.mention + ${_quote(' ${a.value}')}',
        ),
        ActionType.nick when channel == 'message.channel' => [
          'if message.guild:',
          '    try:',
          '        await message.author.edit(nick=${_quote(a.value)})',
          '    except discord.Forbidden:',
          '        pass',
        ],
        ActionType.nick => [
          'try:',
          '    await member.edit(nick=${_quote(a.value)})',
          'except discord.Forbidden:',
          '    pass',
        ],
        ActionType.pin => ['await message.pin()'],
        ActionType.typing => [
          'async with message.channel.typing():',
          '    await asyncio.sleep(${_seconds(a.value)})',
        ],
        ActionType.status => [
          'await client.change_presence(activity=discord.Game(name=${_quote(a.value)}))',
        ],
        ActionType.repeat => [
          'for _ in range(${_times(a.value)}):',
          for (final line in body(a.then, channel, prefix)) '    $line',
          if (a.then.isEmpty) '    pass',
        ],
        ActionType.when => [
          'if ${_pyTest(a)}:',
          for (final line in body(a.then, channel, prefix)) '    $line',
          if (a.then.isEmpty) '    pass',
          if (a.otherwise.isNotEmpty) 'else:',
          for (final line in body(a.otherwise, channel, prefix)) '    $line',
        ],
      },
  ];

  List<String> indent(List<String> lines, int level) => [
    for (final line in lines.isEmpty ? ['pass'] : lines)
      '${'    ' * level}$line',
  ];

  List<String> memberBody(List<TriggerBlock> stacks) => [
    for (final b in stacks)
      if (b.room.isEmpty)
        ...body(b.actions, 'member.guild.system_channel')
      else ...[
        'room = discord.utils.get(member.guild.text_channels, name=${_quote(b.room)})',
        ...body(b.actions, 'room'),
      ],
  ];

  final randoms = used.any(
    (b) => _all(b.actions).any(
      (a) =>
          a.type == ActionType.random ||
          a.type == ActionType.dice ||
          (a.type == ActionType.when && a.condition == Condition.chance),
    ),
  );
  final timeouts = used.any(
    (b) => _all(b.actions).any((a) => a.type == ActionType.timeout),
  );
  final out = <String>[
    if (waits) 'import asyncio',
    if (timeouts) 'import datetime',
    'import os',
    if (randoms) 'import random',
    '',
    'import discord',
    '',
    'intents = discord.Intents.default()',
    if (messages.isNotEmpty) 'intents.message_content = True',
    if (joins.isNotEmpty || leaves.isNotEmpty) 'intents.members = True',
    'client = discord.Client(intents=intents)',
  ];
  if (readies.isNotEmpty) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_ready():',
      ...indent(body(readies.expand((b) => b.actions), ''), 1),
    ]);
  }
  if (messages.isNotEmpty) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_message(message):',
      '    if message.author.bot:',
      '        return',
      for (final b in messages) ...[
        '    if ${switch (b.type) {
          TriggerType.command => 'message.content == ${_quote(b.value.trim())}',
          TriggerType.startsWith => 'message.content.startswith(${_quote(b.value.trim())})',
          _ => '${_quote(b.value.trim())} in message.content',
        }}${b.room.isEmpty ? '' : ' and getattr(message.channel, "name", None) == ${_quote(b.room)}'}:',
        ...indent(body(b.actions, 'message.channel', b.value.trim()), 2),
      ],
    ]);
  }
  if (joins.isNotEmpty) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_member_join(member):',
      ...indent(memberBody(joins), 1),
    ]);
  }
  if (leaves.isNotEmpty) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_member_remove(member):',
      ...indent(memberBody(leaves), 1),
    ]);
  }
  out.addAll(['', '', 'client.run(os.environ["DISCORD_TOKEN"])', '']);
  return out.join('\n');
}

String generateJavaScript(List<TriggerBlock> blocks) {
  final used = _usable(blocks).toList();
  final messages = used.where((b) => b.type.isMessage).toList();
  final joins = used.where((b) => b.type == TriggerType.join).toList();
  final readies = used.where((b) => b.type == TriggerType.ready).toList();
  final leaves = used.where((b) => b.type == TriggerType.leave).toList();
  final waits = used.any(
    (b) => _all(b.actions)
        .any((a) => a.type == ActionType.wait || a.type == ActionType.typing),
  );

  List<String> body(
    Iterable<ActionBlock> actions,
    String channel, [
    String prefix = '',
  ]) => [
    for (final a in actions)
      ...switch (a.type) {
        ActionType.send => ['await $channel.send(${_quote(a.value)});'],
        ActionType.embed => [
          'await $channel.send({ embeds: [new EmbedBuilder().setTitle(${_quote(_title(a.value))})] });',
        ],
        ActionType.random => [
          'await $channel.send(pick(${jsonEncode(_choices(a.value))}));',
        ],
        ActionType.dm => [
          'await ${channel == 'message.channel' ? 'message.author' : 'member'}.send(${_quote(a.value)});',
        ],
        ActionType.role => [
          '{ const role = ${channel == 'message.channel' ? 'message' : 'member'}.guild?.roles.cache.find((r) => r.name === ${_quote(a.value.trim())}); '
              'if (role) await ${channel == 'message.channel' ? 'message.member' : 'member'}.roles.add(role); }',
        ],
        ActionType.dice => [
          'await $channel.send("🎲 " + (Math.floor(Math.random() * ${_sides(a.value)}) + 1));',
        ],
        ActionType.count when channel == 'message.channel' => [
          'if (message.guild) await message.channel.send(${_quote('${a.value} ')} + message.guild.memberCount);',
        ],
        ActionType.count => [
          'await $channel.send(${_quote('${a.value} ')} + member.guild.memberCount);',
        ],
        ActionType.unrole => [
          '{ const role = message.guild?.roles.cache.find((r) => r.name === ${_quote(a.value.trim())}); '
              'if (role) await message.member.roles.remove(role); }',
        ],
        ActionType.thread => [
          'if (message.guild) await message.startThread({ name: ${_quote(_title(a.value))} });',
        ],
        ActionType.timeout => [
          'await ${channel == 'message.channel' ? 'message.member?' : 'member'}'
              '.timeout(${(_seconds(a.value) * 60000).round()}).catch(() => {});',
        ],
        ActionType.delete => ['await message.delete();'],
        ActionType.echo => [
          'await message.channel.send(message.content.slice(${_quote(prefix)}.length).trim() || "...");',
        ],
        ActionType.reply => ['await message.reply(${_quote(a.value)});'],
        ActionType.react => ['await message.react(${_quote(a.value.trim())});'],
        ActionType.wait => [
          'await sleep(${(_seconds(a.value) * 1000).round()});',
        ],
        ActionType.log => ['console.log(${_quote(a.value)});'],
        ActionType.mention => [
          'await $channel.send('
              '${channel == 'message.channel' ? 'message.author' : 'member'}'
              '.toString() + ${_quote(' ${a.value}')});',
        ],
        ActionType.nick => [
          'await ${channel == 'message.channel' ? 'message.member?' : 'member'}'
              '.setNickname(${_quote(a.value)}).catch(() => {});',
        ],
        ActionType.pin => ['await message.pin();'],
        ActionType.typing => [
          'await message.channel.sendTyping();',
          'await sleep(${(_seconds(a.value) * 1000).round()});',
        ],
        ActionType.status => ['client.user.setActivity(${_quote(a.value)});'],
        ActionType.repeat => [
          'for (let i = 0; i < ${_times(a.value)}; i++) {',
          for (final line in body(a.then, channel, prefix)) '  $line',
          '}',
        ],
        ActionType.when => [
          'if (${_jsTest(a)}) {',
          for (final line in body(a.then, channel, prefix)) '  $line',
          if (a.otherwise.isNotEmpty) '} else {',
          for (final line in body(a.otherwise, channel, prefix)) '  $line',
          '}',
        ],
      },
  ];

  List<String> memberBody(List<TriggerBlock> stacks) => [
    for (final b in stacks)
      if (b.room.isEmpty)
        ...body(b.actions, 'member.guild.systemChannel?')
      else ...[
        '{',
        '  const room = member.guild.channels.cache.find((c) => c.name === ${_quote(b.room)});',
        for (final line in body(b.actions, 'room?')) '  $line',
        '}',
      ],
  ];

  final intents = [
    'Guilds',
    if (messages.isNotEmpty) ...['GuildMessages', 'MessageContent'],
    if (joins.isNotEmpty || leaves.isNotEmpty) 'GuildMembers',
  ].map((name) => 'GatewayIntentBits.$name').join(', ');

  final out = <String>[
    'const { Client, Events, GatewayIntentBits${used.any((b) => _all(b.actions).any((a) => a.type == ActionType.embed)) ? ', EmbedBuilder' : ''} } = require("discord.js");',
    if (waits) 'const { setTimeout: sleep } = require("node:timers/promises");',
    '',
    if (used.any(
      (b) => _all(b.actions).any((a) => a.type == ActionType.random),
    ))
      'const pick = (list) => list[Math.floor(Math.random() * list.length)];',
    '',
    'const client = new Client({ intents: [$intents] });',
  ];
  if (readies.isNotEmpty) {
    out.addAll([
      '',
      'client.once(Events.ClientReady, async () => {',
      for (final line in body(readies.expand((b) => b.actions), '')) '  $line',
      '});',
    ]);
  }
  if (messages.isNotEmpty) {
    out.addAll([
      '',
      'client.on(Events.MessageCreate, async (message) => {',
      '  if (message.author.bot) return;',
      for (final b in messages) ...[
        '  if (${switch (b.type) {
          TriggerType.command => 'message.content === ${_quote(b.value.trim())}',
          TriggerType.startsWith => 'message.content.startsWith(${_quote(b.value.trim())})',
          _ => 'message.content.includes(${_quote(b.value.trim())})',
        }}${b.room.isEmpty ? '' : ' && message.channel.name === ${_quote(b.room)}'}) {',
        for (final line in body(b.actions, 'message.channel', b.value.trim()))
          '    $line',
        '  }',
      ],
      '});',
    ]);
  }
  if (joins.isNotEmpty) {
    out.addAll([
      '',
      'client.on(Events.GuildMemberAdd, async (member) => {',
      for (final line in memberBody(joins)) '  $line',
      '});',
    ]);
  }
  if (leaves.isNotEmpty) {
    out.addAll([
      '',
      'client.on(Events.GuildMemberRemove, async (member) => {',
      for (final line in memberBody(leaves)) '  $line',
      '});',
    ]);
  }
  out.addAll(['', 'client.login(process.env.DISCORD_TOKEN);', '']);
  return out.join('\n');
}
