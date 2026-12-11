import 'dart:convert';

import 'package:flutter/material.dart';

import 'server_setup.dart';

/// The app's mascot, as a link a bot anywhere can send.
const mascotUrl =
    'https://raw.githubusercontent.com/khubun83-art/razy-demo/main/image/Friendly%20blue-purple%20robot%20on%20transparency.png';

/// Blocks that start a stack: when something happens.
enum TriggerType {
  command('เมื่อมีคนพิมพ์คำสั่ง', 'คำสั่ง', '/ping', Icons.terminal_rounded),
  startsWith(
    'เมื่อข้อความขึ้นต้นด้วย',
    'คำนำหน้า',
    '/say',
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
      ActionType.image,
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
      ActionType.image,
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
  role('ให้ยศ', 'ชื่อยศ (หลายยศคั่น ,)', 'สมาชิก', Icons.shield_rounded),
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
  timeout('ปิดปากชั่วคราว', 'นาที', '5', Icons.volume_off_rounded),
  image('ส่งรูปภาพ', 'ลิงก์รูป', mascotUrl, Icons.image_rounded),
  ask(
    'ถามข้อมูล (บล็อกแรก)',
    'คำถาม คั่นด้วย ,',
    'ชื่อ,อายุ',
    Icons.quiz_rounded,
  ),
  forward(
    'ส่งต่อไปห้อง',
    'ชื่อห้องผู้ดูแล',
    'razy-staff',
    Icons.forward_to_inbox_rounded,
  ),
  rolePanel(
    'รับยศ person/dev + เธรด',
    'ยศทั่วไป,ยศ dev',
    'สมาชิก,dev',
    Icons.how_to_reg_rounded,
  ),
  serverSetup('ตั้งเซิร์ฟเวอร์ /setup', null, '', Icons.build_rounded);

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

  /// SHA-256 of the developer keys the role panel accepts.
  List<String> keys = [];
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
  if (a.keys.isNotEmpty) 'keys': a.keys,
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
    _ =>
      ActionBlock(type, value)
        ..keys = [
          if (json['keys'] is List)
            for (final k in json['keys'] as List)
              if (k is String) k,
        ],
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

/// A role block naming several roles acts as one block for each.
List<ActionBlock> eachRole(Iterable<ActionBlock> actions) => [
  for (final a in actions)
    if (a.type == ActionType.role || a.type == ActionType.unrole)
      for (final name in _choices(a.value)) ActionBlock(a.type, name)
    else
      a,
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

  /// A command written with `/` becomes a real Discord slash command.
  /// "Starts with" ones take the rest of the line as a `text` option.
  bool get isSlash =>
      (type == TriggerType.command || type == TriggerType.startsWith) &&
      value.trim().startsWith('/');

  /// The name Discord accepts: lower case, no spaces or symbols.
  String get slashName {
    final name = value
        .trim()
        .substring(1)
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'\s+'), '-')
        .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}_-]', unicode: true), '');
    if (name.isEmpty) return 'cmd';
    return name.length > 32 ? name.substring(0, 32) : name;
  }

  /// Blocks that can go under this one. A slash command has no message to
  /// delete, pin, react to or start a thread from.
  List<ActionType> get allowed => [
    for (final a in type.actions)
      // Only a slash command can open a form.
      if (isSlash
          ? !_needsMessage.contains(a) &&
                ((a != ActionType.rolePanel && a != ActionType.serverSetup) ||
                    type == TriggerType.command)
          : a != ActionType.ask &&
                a != ActionType.rolePanel &&
                a != ActionType.serverSetup)
        a,
  ];

  /// Room names typed with commas between, without a leading `#`.
  List<String> get rooms => [
    for (final r in channel.split(','))
      if (r.trim().replaceFirst(RegExp('^#'), '').isNotEmpty)
        r.trim().replaceFirst(RegExp('^#'), ''),
  ];

  /// [rooms] as one text, empty when the block works everywhere.
  String get room => rooms.join(',');
}

const _needsMessage = {
  ActionType.delete,
  ActionType.react,
  ActionType.pin,
  ActionType.thread,
};

/// A picture picked on the phone is a file path; the bot uploads it.
bool _isFile(String text) => text.trim().startsWith('/');

String _pyImage(String text) => _isFile(text)
    ? 'file=discord.File(${_quote(text.trim())}, filename="picture.png"), embed=discord.Embed().set_image(url="attachment://picture.png")'
    : 'embed=discord.Embed().set_image(url=${_quote(_imageUrl(text))})';

String _jsImage(String text) => _isFile(text)
    ? '{ files: [{ attachment: ${_quote(text.trim())}, name: "picture.png" }] }'
    : '{ embeds: [new EmbedBuilder().setImage(${_quote(_imageUrl(text))})] }';

String _imageUrl(String text) {
  final url = Uri.tryParse(text.trim());
  return url != null && url.isScheme('https') && url.host.isNotEmpty
      ? text.trim()
      : mascotUrl;
}

String _pyIn(List<String> rooms) =>
    rooms.length == 1 ? '== ${_quote(rooms.first)}' : 'in ${jsonEncode(rooms)}';

ActionBlock? _panel(List<TriggerBlock> stacks) {
  for (final b in stacks) {
    if (b.actions.firstOrNull?.type == ActionType.rolePanel) {
      return b.actions.first;
    }
  }
  return null;
}

/// Person roles, then `;`, then developer roles. Without `;` the first two
/// names are one of each.
(List<String>, List<String>) _roleNames(ActionBlock a) {
  final groups = a.value.split(';');
  if (groups.length > 1) return (_choices(groups[0]), _choices(groups[1]));
  final parts = _choices(a.value);
  return ([parts.first], [parts.length > 1 ? parts[1] : 'dev']);
}

/// `/name type:person|dev`, a form, the role, and a private thread.
List<String> _pyPanel(String name, int n, ActionBlock a) {
  final (person, dev) = _roleNames(a);
  return [
    '',
    '',
    'class RoleForm$n(discord.ui.Modal):',
    '    def __init__(self, kind):',
    '        super().__init__(title=${_quote(name)})',
    '        self.kind = kind',
    '        self.shown = discord.ui.TextInput(label="ชื่อที่ต้องการแสดง", max_length=32)',
    '        self.add_item(self.shown)',
    '        if kind == "dev":',
    '            self.key = discord.ui.TextInput(label="Dev key จากการสมัครในแอป", max_length=64)',
    '            self.add_item(self.key)',
    '',
    '    async def on_submit(self, interaction: discord.Interaction):',
    '        await interaction.response.defer(ephemeral=True)',
    '        if self.kind == "dev" and hashlib.sha256(self.key.value.strip().encode()).hexdigest() not in ${jsonEncode(a.keys)}:',
    '            await interaction.followup.send("key ไม่ถูกต้อง", ephemeral=True)',
    '            return',
    '        try:',
    '            for wanted in (${jsonEncode(dev)} if self.kind == "dev" else ${jsonEncode(person)}):',
    '                role = discord.utils.get(interaction.guild.roles, name=wanted)',
    '                if role:',
    '                    await interaction.user.add_roles(role)',
    '            await interaction.user.edit(nick=self.shown.value)',
    '        except discord.Forbidden:',
    '            pass',
    '        try:',
    '            thread = await interaction.channel.create_thread(name=f"{self.kind}: {self.shown.value}", type=discord.ChannelType.private_thread)',
    '            await thread.add_user(interaction.user)',
    '            await thread.send(f"ยินดีต้อนรับ {self.shown.value} ถามหรือตอบต่อในเธรดนี้ได้เลย", allowed_mentions=discord.AllowedMentions.none())',
    '            await interaction.followup.send(f"เรียบร้อย ดูที่ {thread.mention}", ephemeral=True)',
    '        except discord.HTTPException:',
    '            await interaction.followup.send("รับเรื่องแล้ว แต่สร้างเธรดไม่ได้ ตรวจสิทธิ์ของบอท", ephemeral=True)',
    '',
    '',
    '@tree.command(name=${_quote(name)}, description="รับยศ")',
    '@discord.app_commands.rename(kind="type")',
    '@discord.app_commands.choices(kind=[discord.app_commands.Choice(name=v, value=v) for v in ("person", "dev")])',
    'async def slash_$n(interaction: discord.Interaction, kind: discord.app_commands.Choice[str]):',
    '    if not interaction.guild:',
    '        return',
    '    await interaction.response.send_modal(RoleForm$n(kind.value))',
  ];
}

List<String> _jsPanel(String name, ActionBlock a) {
  final (person, dev) = _roleNames(a);
  final head = '"role:$name:"';
  return [
    '  if (interaction.isChatInputCommand() && interaction.commandName === ${_quote(name)}) {',
    '    const kind = interaction.options.getString("type");',
    '    const fields = [{ type: 4, custom_id: "shown", label: "ชื่อที่ต้องการแสดง", style: 1, max_length: 32 }];',
    '    if (kind === "dev") fields.push({ type: 4, custom_id: "key", label: "Dev key จากการสมัครในแอป", style: 1, max_length: 64 });',
    '    await interaction.showModal({ custom_id: $head + kind, title: ${_quote(name)}, components: fields.map((f) => ({ type: 1, components: [f] })) });',
    '    return;',
    '  }',
    '  if (interaction.isModalSubmit() && interaction.customId.startsWith($head)) {',
    '    const kind = interaction.customId.split(":")[2];',
    '    const shown = interaction.fields.getTextInputValue("shown");',
    '    await interaction.deferReply({ flags: 64 });',
    '    if (kind === "dev" && !${jsonEncode(a.keys)}.includes(createHash("sha256").update(interaction.fields.getTextInputValue("key").trim()).digest("hex"))) {',
    '      await interaction.followUp("key ไม่ถูกต้อง");',
    '      return;',
    '    }',
    '    for (const wanted of (kind === "dev" ? ${jsonEncode(dev)} : ${jsonEncode(person)})) {',
    '      const role = interaction.guild.roles.cache.find((r) => r.name === wanted);',
    '      if (role) await interaction.member.roles.add(role).catch(() => {});',
    '    }',
    '    await interaction.member.setNickname(shown).catch(() => {});',
    '    try {',
    '      const thread = await interaction.channel.threads.create({ name: kind + ": " + shown, type: 12 });',
    '      await thread.members.add(interaction.user.id);',
    '      await thread.send({ content: "ยินดีต้อนรับ " + shown + " ถามหรือตอบต่อในเธรดนี้ได้เลย", allowedMentions: { parse: [] } });',
    '      await interaction.followUp("เรียบร้อย ดูที่ " + thread.toString());',
    '    } catch {',
    '      await interaction.followUp("รับเรื่องแล้ว แต่สร้างเธรดไม่ได้ ตรวจสิทธิ์ของบอท");',
    '    }',
    '    return;',
    '  }',
  ];
}

/// The `/setup` options, when some block asks for it.
ServerSetup? setupOf(Iterable<TriggerBlock> blocks) {
  for (final b in blocks) {
    for (final a in b.actions) {
      if (a.type == ActionType.serverSetup) return ServerSetup.decode(a.value);
    }
  }
  return null;
}

String _roomName(String text) => text.trim().replaceFirst(RegExp('^#'), '');

/// Discord forms take at most five questions of 45 characters.
List<String> questions(String text) => [
  for (final q in _choices(text).take(5))
    q.length > 45 ? q.substring(0, 45) : q,
];

/// The block that opens a form before the rest of a command runs.
ActionBlock? _form(List<TriggerBlock> stacks) {
  for (final b in stacks) {
    if (b.actions.firstOrNull?.type == ActionType.ask) return b.actions.first;
  }
  return null;
}

/// Slash blocks grouped by command name: Discord allows each name once.
Map<String, List<TriggerBlock>> _slashGroups(Iterable<TriggerBlock> blocks) {
  final groups = <String, List<TriggerBlock>>{};
  for (final b in blocks) {
    if (b.isSlash) groups.putIfAbsent(b.slashName, () => []).add(b);
  }
  return groups;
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

/// One block inside a slash command, where there is no message to answer.
List<String> _pySlash(
  ActionBlock a,
  List<String> Function(Iterable<ActionBlock>, String) body,
) {
  List<String> guild(List<String> lines) => [
    'if interaction.guild:',
    for (final line in lines) '    $line',
  ];
  List<String> allowed(String call) => guild([
    'try:',
    '    await $call',
    'except discord.Forbidden:',
    '    pass',
  ]);
  List<String> nested(List<ActionBlock> list) => [
    for (final line in body(list, 'interaction')) '    $line',
    if (list.isEmpty) '    pass',
  ];
  List<String> say(String what) => ['await say(interaction, $what)'];
  return switch (a.type) {
    ActionType.send || ActionType.reply => say(_quote(a.value)),
    ActionType.image => say(_pyImage(a.value)),
    ActionType.embed => say(
      'embed=discord.Embed(title=${_quote(_title(a.value))})',
    ),
    ActionType.random => say('random.choice(${jsonEncode(_choices(a.value))})'),
    ActionType.dice => say('f"🎲 {random.randint(1, ${_sides(a.value)})}"'),
    ActionType.echo => say('text or "..."'),
    ActionType.forward => guild([
      'target = discord.utils.get(interaction.guild.text_channels, name=${_quote(_roomName(a.value))})',
      'if target:',
      '    await target.send(f"{interaction.user.mention}: {text}", allowed_mentions=discord.AllowedMentions.none())',
    ]),
    ActionType.mention => say(
      'interaction.user.mention + ${_quote(' ${a.value}')}',
    ),
    ActionType.count => guild(
      say('${_quote('${a.value} ')} + str(interaction.guild.member_count)'),
    ),
    ActionType.dm => ['await interaction.user.send(${_quote(a.value)})'],
    ActionType.role || ActionType.unrole => guild([
      'role = discord.utils.get(interaction.guild.roles, name=${_quote(a.value.trim())})',
      'if role:',
      '    await interaction.user.${a.type == ActionType.role ? 'add' : 'remove'}_roles(role)',
    ]),
    ActionType.nick => allowed(
      'interaction.user.edit(nick=${_quote(a.value)})',
    ),
    ActionType.timeout => allowed(
      'interaction.user.timeout(datetime.timedelta(minutes=${_seconds(a.value)}))',
    ),
    ActionType.wait ||
    ActionType.typing => ['await asyncio.sleep(${_seconds(a.value)})'],
    ActionType.log => ['print(${_quote(a.value)})'],
    ActionType.repeat => [
      'for _ in range(${_times(a.value)}):',
      ...nested(a.then),
    ],
    ActionType.when => [
      'if ${switch (a.condition) {
        Condition.contains => '${_quote(a.value.trim())} in text',
        Condition.hasRole => 'interaction.guild and discord.utils.get(interaction.user.roles, name=${_quote(a.value.trim())})',
        Condition.isAdmin => 'interaction.guild and interaction.user.guild_permissions.administrator',
        Condition.chance => 'random.random() * 100 < ${_percent(a.value)}',
        Condition.longerThan => 'len(text) > ${_length(a.value)}',
      }}:',
      ...nested(a.then),
      if (a.otherwise.isNotEmpty) ...['else:', ...nested(a.otherwise)],
    ],
    ActionType.delete ||
    ActionType.react ||
    ActionType.pin ||
    ActionType.thread ||
    ActionType.ask ||
    ActionType.rolePanel ||
    ActionType.serverSetup ||
    ActionType.status => const [],
  };
}

List<String> _jsSlash(
  ActionBlock a,
  List<String> Function(Iterable<ActionBlock>, String) body,
) {
  List<String> say(String what) => ['await say(interaction, $what);'];
  List<String> nested(List<ActionBlock> list) => [
    for (final line in body(list, 'interaction')) '  $line',
  ];
  String role(String verb) =>
      '{ const role = interaction.guild?.roles.cache.find((r) => r.name === ${_quote(a.value.trim())}); '
      'if (role) await interaction.member.roles.$verb(role); }';
  return switch (a.type) {
    ActionType.send || ActionType.reply => say(_quote(a.value)),
    ActionType.image => say(_jsImage(a.value)),
    ActionType.embed => say(
      '{ embeds: [new EmbedBuilder().setTitle(${_quote(_title(a.value))})] }',
    ),
    ActionType.random => say('pick(${jsonEncode(_choices(a.value))})'),
    ActionType.dice => say(
      '"🎲 " + (Math.floor(Math.random() * ${_sides(a.value)}) + 1)',
    ),
    ActionType.echo => say('text || "..."'),
    ActionType.forward => [
      '{ const target = interaction.guild?.channels.cache.find((c) => c.name === ${_quote(_roomName(a.value))}); '
          'if (target) await target.send({ content: interaction.user.toString() + ": " + text, allowedMentions: { parse: [] } }); }',
    ],
    ActionType.mention => say(
      'interaction.user.toString() + ${_quote(' ${a.value}')}',
    ),
    ActionType.count => [
      'if (interaction.guild) await say(interaction, ${_quote('${a.value} ')} + interaction.guild.memberCount);',
    ],
    ActionType.dm => ['await interaction.user.send(${_quote(a.value)});'],
    ActionType.role => [role('add')],
    ActionType.unrole => [role('remove')],
    ActionType.nick => [
      'await interaction.member?.setNickname(${_quote(a.value)}).catch(() => {});',
    ],
    ActionType.timeout => [
      'await interaction.member?.timeout(${(_seconds(a.value) * 60000).round()}).catch(() => {});',
    ],
    ActionType.wait || ActionType.typing => [
      'await sleep(${(_seconds(a.value) * 1000).round()});',
    ],
    ActionType.log => ['console.log(${_quote(a.value)});'],
    ActionType.repeat => [
      'for (let i = 0; i < ${_times(a.value)}; i++) {',
      ...nested(a.then),
      '}',
    ],
    ActionType.when => [
      'if (${switch (a.condition) {
        Condition.contains => 'text.includes(${_quote(a.value.trim())})',
        Condition.hasRole => 'interaction.member?.roles.cache.some((r) => r.name === ${_quote(a.value.trim())})',
        Condition.isAdmin => 'interaction.member?.permissions.has("Administrator")',
        Condition.chance => 'Math.random() * 100 < ${_percent(a.value)}',
        Condition.longerThan => 'text.length > ${_length(a.value)}',
      }}) {',
      ...nested(a.then),
      if (a.otherwise.isNotEmpty) ...['} else {', ...nested(a.otherwise)],
      '}',
    ],
    ActionType.delete ||
    ActionType.react ||
    ActionType.pin ||
    ActionType.thread ||
    ActionType.ask ||
    ActionType.rolePanel ||
    ActionType.serverSetup ||
    ActionType.status => const [],
  };
}

String generatePython(List<TriggerBlock> blocks) {
  final used = _usable(blocks).toList();
  final messages = used.where((b) => b.type.isMessage && !b.isSlash).toList();
  final setup = setupOf(used);
  final slashes = _slashGroups(used);
  // /setup brings its own versions of these commands.
  if (setup != null) {
    slashes.removeWhere(
      (name, _) =>
          ServerSetup.commands.contains(name) ||
          (name == 'register' && setup.register),
    );
  }
  final hasTree = slashes.isNotEmpty || setup != null;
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
    for (final a in eachRole(actions))
      ...switch (a.type) {
        _ when channel == 'interaction' => _pySlash(a, body),
        ActionType.image => post(channel, _pyImage(a.value)),
        ActionType.ask ||
        ActionType.rolePanel ||
        ActionType.serverSetup => const [],
        ActionType.forward => [
          'if message.guild:',
          '    target = discord.utils.get(message.guild.text_channels, name=${_quote(_roomName(a.value))})',
          '    if target:',
          '        await target.send(f"{message.author.mention}: {message.content}", allowed_mentions=discord.AllowedMentions.none())',
        ],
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
      else
        for (final r in b.rooms) ...[
          'room = discord.utils.get(member.guild.text_channels, name=${_quote(r)})',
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
    if (slashes.values.any((s) => _panel(s) != null) ||
        (setup?.imports.contains('hashlib') ?? false))
      'import hashlib',
    if (!timeouts && (setup?.imports.contains('datetime') ?? false))
      'import datetime',
    if (setup?.moderates ?? false) 'import time',
    'import os',
    if (randoms) 'import random',
    '',
    'import discord',
    '',
    'intents = discord.Intents.default()',
    if (messages.isNotEmpty || (setup?.moderates ?? false))
      'intents.message_content = True',
    if (joins.isNotEmpty ||
        leaves.isNotEmpty ||
        (setup?.welcomeRoom.isNotEmpty ?? false))
      'intents.members = True',
    'client = discord.Client(intents=intents)',
    if (hasTree) ...[
      'tree = discord.app_commands.CommandTree(client)',
      '',
      '',
      'async def say(interaction, content=None, **kwargs):',
      '    interaction.extras["said"] = True',
      '    if interaction.response.is_done():',
      '        await interaction.followup.send(content, **kwargs)',
      '    else:',
      '        await interaction.response.send_message(content, **kwargs)',
    ],
  ];
  if (setup != null) {
    out.addAll(setup.python());
    if (setup.welcomeRoom.isNotEmpty) {
      out.addAll(setup.welcome);
      // One join event per bot: reuse the block one when there is one.
      if (joins.isEmpty) {
        out.addAll([
          '',
          '',
          '@client.event',
          'async def on_member_join(member):',
          '    await welcome(member)',
        ]);
      }
    }
  }
  if (readies.isNotEmpty || hasTree) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_ready():',
      ...indent([
        ...?setup?.onReady,
        if (hasTree) ...[
          'for guild in client.guilds:',
          '    tree.copy_global_to(guild=guild)',
          '    await tree.sync(guild=guild)',
        ],
        ...body(readies.expand((b) => b.actions), ''),
      ], 1),
    ]);
  }
  var number = 0;
  for (final MapEntry(key: name, value: stacks) in slashes.entries) {
    final panel = _panel(stacks);
    if (panel != null) {
      out.addAll(_pyPanel(name, number++, panel));
      continue;
    }
    final option = stacks.any((b) => b.type == TriggerType.startsWith);
    final rooms = {
      for (final b in stacks) ...b.rooms.isEmpty ? [''] : b.rooms,
    };
    final limited = !rooms.contains('');
    final form = _form(stacks);
    final rest = [
      for (final b in stacks)
        TriggerBlock(
          b.type,
          value: b.value,
          channel: b.channel,
          actions: [
            for (final x in b.actions)
              if (!identical(x, form)) x,
          ],
        ),
    ];
    final slow = stacks.any(
      (b) => _all(b.actions)
          .any((a) => a.type == ActionType.wait || a.type == ActionType.typing),
    );
    List<String> run() => [
      // Discord gives up after three seconds without an answer.
      if (slow) 'await interaction.response.defer()',
      for (final b in rest)
        if (b.room.isEmpty || {for (final x in stacks) x.room}.length == 1)
          ...body(b.actions, 'interaction')
        else ...[
          'if getattr(interaction.channel, "name", None) ${_pyIn(b.rooms)}:',
          ...indent(body(b.actions, 'interaction'), 1),
        ],
      'if not interaction.extras.get("said"):',
      '    await say(interaction, "เรียบร้อย", ephemeral=True)',
    ];
    if (form != null) {
      final asked = questions(form.value);
      out.addAll([
        '',
        '',
        'class Form$number(discord.ui.Modal, title=${_quote(name)}):',
        for (var i = 0; i < asked.length; i++)
          '    q$i = discord.ui.TextInput(label=${_quote(asked[i])}, max_length=100)',
        '',
        '    async def on_submit(self, interaction: discord.Interaction):',
        ...indent([
          if (slow) 'await interaction.response.defer(ephemeral=True)',
          // Only the person who answered sees it; nothing is stored.
          'text = ${[for (var i = 0; i < asked.length; i++) '${_quote('${asked[i]}: ')} + self.q$i.value'].join(' + "\\n" + ')}',
          'await say(interaction, text, ephemeral=True)',
          ...run().where((l) => l != 'await interaction.response.defer()'),
        ], 2),
      ]);
    }
    out.addAll([
      '',
      '',
      '@tree.command(name=${_quote(name)}, description=${_quote('คำสั่ง $name')})',
      'async def slash_${number++}(interaction: discord.Interaction${option ? ', text: str = ""' : ''}):',
      ...indent([
        if (!option) 'text = ""',
        if (limited) ...[
          'if getattr(interaction.channel, "name", None) not in ${jsonEncode(rooms.toList())}:',
          '    await say(interaction, ${_quote('ใช้คำสั่งนี้ในห้อง ${rooms.map((r) => '#$r').join(' ')}')}, ephemeral=True)',
          '    return',
        ],
        if (form != null)
          'await interaction.response.send_modal(Form${number - 1}())'
        else
          ...run(),
      ], 1),
    ]);
  }
  if (messages.isNotEmpty || (setup?.moderates ?? false)) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_message(message):',
      '    if message.author.bot:',
      '        return',
      if (setup?.moderates ?? false) ...[
        '    if await moderate(message):',
        '        return',
      ],
      for (final b in messages) ...[
        '    if ${switch (b.type) {
          TriggerType.command => 'message.content == ${_quote(b.value.trim())}',
          TriggerType.startsWith => 'message.content.startswith(${_quote(b.value.trim())})',
          _ => '${_quote(b.value.trim())} in message.content',
        }}${b.rooms.isEmpty ? '' : ' and getattr(message.channel, "name", None) ${_pyIn(b.rooms)}'}:',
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
      if (setup?.welcomeRoom.isNotEmpty ?? false) '    await welcome(member)',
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
  final messages = used.where((b) => b.type.isMessage && !b.isSlash).toList();
  final slashes = _slashGroups(used);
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
    for (final a in eachRole(actions))
      ...switch (a.type) {
        _ when channel == 'interaction' => _jsSlash(a, body),
        ActionType.image => ['await $channel.send(${_jsImage(a.value)});'],
        ActionType.ask ||
        ActionType.rolePanel ||
        ActionType.serverSetup => const [],
        ActionType.forward => [
          '{ const target = message.guild?.channels.cache.find((c) => c.name === ${_quote(_roomName(a.value))}); '
              'if (target) await target.send({ content: message.author.toString() + ": " + message.content, allowedMentions: { parse: [] } }); }',
        ],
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
      else
        for (final r in b.rooms) ...[
          '{',
          '  const room = member.guild.channels.cache.find((c) => c.name === ${_quote(r)});',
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
    if (setupOf(used) != null) '// /setup มีเฉพาะโค้ด Python',
    if (slashes.values.any((s) => _panel(s) != null))
      'const { createHash } = require("node:crypto");',
    'const { Client, Events, GatewayIntentBits${used.any((b) => _all(b.actions).any((a) => a.type == ActionType.embed || a.type == ActionType.image)) ? ', EmbedBuilder' : ''} } = require("discord.js");',
    if (waits) 'const { setTimeout: sleep } = require("node:timers/promises");',
    '',
    if (used.any(
      (b) => _all(b.actions).any((a) => a.type == ActionType.random),
    ))
      'const pick = (list) => list[Math.floor(Math.random() * list.length)];',
    '',
    'const client = new Client({ intents: [$intents] });',
  ];
  if (slashes.isNotEmpty) {
    out.addAll([
      '',
      'const commands = [',
      for (final MapEntry(key: name, value: stacks) in slashes.entries)
        '  ${jsonEncode({
          'name': name,
          'description': 'คำสั่ง $name',
          if (_panel(stacks) != null) 'options': [
              {
                'type': 3,
                'name': 'type',
                'description': 'person หรือ dev',
                'required': true,
                'choices': [
                  for (final v in ['person', 'dev']) {'name': v, 'value': v},
                ],
              },
            ] else if (stacks.any((b) => b.type == TriggerType.startsWith)) 'options': [
              {'type': 3, 'name': 'text', 'description': 'ข้อความ'},
            ],
        })},',
      '];',
      '',
      'const say = (interaction, data) => {',
      '  interaction.said = true;',
      '  return interaction.replied || interaction.deferred',
      '    ? interaction.followUp(data)',
      '    : interaction.reply(data);',
      '};',
    ]);
  }
  if (readies.isNotEmpty || slashes.isNotEmpty) {
    out.addAll([
      '',
      'client.once(Events.ClientReady, async () => {',
      if (slashes.isNotEmpty) '  for (const guild of client.guilds.cache.values()) await guild.commands.set(commands);',
      for (final line in body(readies.expand((b) => b.actions), '')) '  $line',
      '});',
    ]);
  }
  if (slashes.isNotEmpty) {
    out.addAll([
      '',
      'client.on(Events.InteractionCreate, async (interaction) => {',
    ]);
    final forms = <String>{};
    for (final MapEntry(key: name, value: stacks) in slashes.entries) {
      final panel = _panel(stacks);
      if (panel != null) out.addAll(_jsPanel(name, panel));
      final form = _form(stacks);
      if (form == null) continue;
      forms.add(name);
      final asked = questions(form.value);
      out.addAll([
        '  if (interaction.isModalSubmit() && interaction.customId === ${_quote('form:$name')}) {',
        if (stacks.any(
          (b) => _all(b.actions).any(
            (a) => a.type == ActionType.wait || a.type == ActionType.typing,
          ),
        ))
          '    await interaction.deferReply({ flags: 64 });',
        // Only the person who answered sees it; nothing is stored.
        '    const text = ${[for (var i = 0; i < asked.length; i++) '${_quote('${asked[i]}: ')} + interaction.fields.getTextInputValue("q$i")'].join(' + "\\n" + ')};',
        '    await say(interaction, { content: text, flags: 64 });',
        for (final b in stacks) ...[
          if (b.room.isNotEmpty && {for (final x in stacks) x.room}.length > 1)
            '    if (${jsonEncode(b.rooms)}.includes(interaction.channel.name)) {',
          for (final line in body([
            for (final x in b.actions)
              if (!identical(x, form)) x,
          ], 'interaction'))
            '    $line',
          if (b.room.isNotEmpty && {for (final x in stacks) x.room}.length > 1)
            '    }',
        ],
        '    return;',
        '  }',
      ]);
    }
    out.add('  if (!interaction.isChatInputCommand()) return;');
    for (final MapEntry(key: name, value: stacks) in slashes.entries) {
      if (_panel(stacks) != null) continue;
      final rooms = {
        for (final b in stacks) ...b.rooms.isEmpty ? [''] : b.rooms,
      };
      out.addAll([
        '  if (interaction.commandName === ${_quote(name)}) {',
        '    const text = interaction.options.getString("text") ?? "";',
        if (!rooms.contains('')) ...[
          '    if (!${jsonEncode(rooms.toList())}.includes(interaction.channel.name)) {',
          '      await say(interaction, { content: ${_quote('ใช้คำสั่งนี้ในห้อง ${rooms.map((r) => '#$r').join(' ')}')}, flags: 64 });',
          '      return;',
          '    }',
        ],
        if (forms.contains(name))
          '    await interaction.showModal(${jsonEncode({
            'custom_id': 'form:$name',
            'title': name,
            'components': [
              for (final (i, q) in questions(_form(stacks)!.value).indexed) {
                  'type': 1,
                  'components': [
                    {'type': 4, 'custom_id': 'q$i', 'label': q, 'style': 1, 'max_length': 100},
                  ],
                },
            ],
          })});\n    return;',
        if (!forms.contains(name) &&
            stacks.any(
              (b) => _all(b.actions).any(
                (a) => a.type == ActionType.wait || a.type == ActionType.typing,
              ),
            ))
          '    await interaction.deferReply();',
        for (final b in forms.contains(name) ? <TriggerBlock>[] : stacks)
          if (b.room.isEmpty ||
              {for (final x in stacks) x.room}.length == 1) ...[
            for (final line in body(b.actions, 'interaction')) '    $line',
          ] else ...[
            '    if (${jsonEncode(b.rooms)}.includes(interaction.channel.name)) {',
            for (final line in body(b.actions, 'interaction')) '      $line',
            '    }',
          ],
        if (!forms.contains(name)) '    if (!interaction.said) await say(interaction, { content: "เรียบร้อย", flags: 64 });',
        '  }',
      ]);
    }
    out.add('});');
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
        }}${b.rooms.isEmpty
            ? ''
            : b.rooms.length == 1
            ? ' && message.channel.name === ${_quote(b.rooms.first)}'
            : ' && ${jsonEncode(b.rooms)}.includes(message.channel.name)'}) {',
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
