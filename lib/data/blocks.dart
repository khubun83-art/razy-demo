import 'dart:convert';

import 'package:flutter/material.dart';

/// Blocks that start a stack: when something happens.
enum TriggerType {
  command('เมื่อมีคนพิมพ์คำสั่ง', 'คำสั่ง', '!ping', Icons.terminal_rounded),
  contains('เมื่อข้อความมีคำว่า', 'คำ', 'สวัสดี', Icons.search_rounded),
  join('เมื่อมีสมาชิกใหม่เข้า', null, '', Icons.person_add_rounded),
  ready('เมื่อบอทออนไลน์', null, '', Icons.power_settings_new_rounded);

  const TriggerType(this.label, this.field, this.initial, this.icon);

  final String label;

  /// Name of the text input, or null when the block has none.
  final String? field;
  final String initial;
  final IconData icon;

  bool get isMessage => this == command || this == contains;

  /// Actions that make sense under this trigger.
  List<ActionType> get actions => switch (this) {
    command || contains => ActionType.values,
    join => const [ActionType.send, ActionType.wait],
    ready => const [ActionType.log, ActionType.wait],
  };
}

/// Blocks connected under a trigger.
enum ActionType {
  send('ส่งข้อความ', 'ข้อความ', 'pong', Icons.send_rounded),
  reply('ตอบกลับคนส่ง', 'ข้อความ', 'ว่าไง!', Icons.reply_rounded),
  react('กดอีโมจิ', 'อีโมจิ', '👍', Icons.add_reaction_rounded),
  wait('รอ', 'วินาที', '2', Icons.timer_rounded),
  log('พิมพ์ในคอนโซล', 'ข้อความ', 'บอทพร้อมแล้ว', Icons.article_rounded);

  const ActionType(this.label, this.field, this.initial, this.icon);

  final String label;
  final String field;
  final String initial;
  final IconData icon;
}

class ActionBlock {
  ActionBlock(this.type, [String? value]) : value = value ?? type.initial;

  final ActionType type;
  String value;
}

class TriggerBlock {
  TriggerBlock(this.type, {String? value, List<ActionBlock>? actions})
    : value = value ?? type.initial,
      actions = actions ?? [];

  final TriggerType type;
  String value;
  final List<ActionBlock> actions;
}

// A JSON string is also a valid Python and JavaScript string literal.
String _quote(String text) => jsonEncode(text);

num _seconds(String text) {
  final n = num.tryParse(text.trim());
  return n == null || !n.isFinite || n < 0 ? 1 : n.clamp(0, 3600);
}

/// A message block with an empty text would match every message.
Iterable<TriggerBlock> _usable(List<TriggerBlock> blocks) =>
    blocks.where((b) => !b.type.isMessage || b.value.trim().isNotEmpty);

String generatePython(List<TriggerBlock> blocks) {
  final used = _usable(blocks).toList();
  final messages = used.where((b) => b.type.isMessage).toList();
  final joins = used.where((b) => b.type == TriggerType.join).toList();
  final readies = used.where((b) => b.type == TriggerType.ready).toList();
  final waits = used.any(
    (b) => b.actions.any((a) => a.type == ActionType.wait),
  );

  List<String> body(Iterable<ActionBlock> actions, String channel) => [
    for (final a in actions)
      ...switch (a.type) {
        ActionType.send when channel == 'member.guild.system_channel' => [
          'if $channel:',
          '    await $channel.send(${_quote(a.value)})',
        ],
        ActionType.send => ['await $channel.send(${_quote(a.value)})'],
        ActionType.reply => ['await message.reply(${_quote(a.value)})'],
        ActionType.react => [
          'await message.add_reaction(${_quote(a.value.trim())})',
        ],
        ActionType.wait => ['await asyncio.sleep(${_seconds(a.value)})'],
        ActionType.log => ['print(${_quote(a.value)})'],
      },
  ];

  List<String> indent(List<String> lines, int level) => [
    for (final line in lines.isEmpty ? ['pass'] : lines)
      '${'    ' * level}$line',
  ];

  final out = <String>[
    if (waits) 'import asyncio',
    'import os',
    '',
    'import discord',
    '',
    'intents = discord.Intents.default()',
    if (messages.isNotEmpty) 'intents.message_content = True',
    if (joins.isNotEmpty) 'intents.members = True',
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
        b.type == TriggerType.command
            ? '    if message.content == ${_quote(b.value.trim())}:'
            : '    if ${_quote(b.value.trim())} in message.content:',
        ...indent(body(b.actions, 'message.channel'), 2),
      ],
    ]);
  }
  if (joins.isNotEmpty) {
    out.addAll([
      '',
      '',
      '@client.event',
      'async def on_member_join(member):',
      ...indent(
        body(joins.expand((b) => b.actions), 'member.guild.system_channel'),
        1,
      ),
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
  final waits = used.any(
    (b) => b.actions.any((a) => a.type == ActionType.wait),
  );

  List<String> body(Iterable<ActionBlock> actions, String channel) => [
    for (final a in actions)
      switch (a.type) {
        ActionType.send => 'await $channel.send(${_quote(a.value)});',
        ActionType.reply => 'await message.reply(${_quote(a.value)});',
        ActionType.react => 'await message.react(${_quote(a.value.trim())});',
        ActionType.wait =>
          'await sleep(${(_seconds(a.value) * 1000).round()});',
        ActionType.log => 'console.log(${_quote(a.value)});',
      },
  ];

  final intents = [
    'Guilds',
    if (messages.isNotEmpty) ...['GuildMessages', 'MessageContent'],
    if (joins.isNotEmpty) 'GuildMembers',
  ].map((name) => 'GatewayIntentBits.$name').join(', ');

  final out = <String>[
    'const { Client, Events, GatewayIntentBits } = require("discord.js");',
    if (waits) 'const { setTimeout: sleep } = require("node:timers/promises");',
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
        b.type == TriggerType.command
            ? '  if (message.content === ${_quote(b.value.trim())}) {'
            : '  if (message.content.includes(${_quote(b.value.trim())})) {',
        for (final line in body(b.actions, 'message.channel')) '    $line',
        '  }',
      ],
      '});',
    ]);
  }
  if (joins.isNotEmpty) {
    out.addAll([
      '',
      'client.on(Events.GuildMemberAdd, async (member) => {',
      for (final line in body(
        joins.expand((b) => b.actions),
        'member.guild.systemChannel?',
      ))
        '  $line',
      '});',
    ]);
  }
  out.addAll(['', 'client.login(process.env.DISCORD_TOKEN);', '']);
  return out.join('\n');
}
