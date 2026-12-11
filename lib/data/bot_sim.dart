import 'dart:math';

import 'blocks.dart';
import 'server_setup.dart';

/// What the pretend bot did, in order.
enum SimKind { message, direct, action, image }

class SimEvent {
  const SimEvent(this.kind, this.text);

  final SimKind kind;
  final String text;
}

/// Plays a learner's blocks without Discord: the same rules the generated
/// code follows, but nothing leaves the phone.
class BotSim {
  BotSim(this.blocks, {Random? random}) : _random = random ?? Random();

  final List<TriggerBlock> blocks;
  final Random _random;

  /// Who is typing. Role blocks change [roles].
  bool isAdmin = false;
  final Set<String> roles = {};
  int members = 5;

  static const lobby = 'ทั่วไป';

  /// The room being typed in.
  String room = lobby;

  List<String> get rooms =>
      {lobby, for (final b in blocks) ...b.rooms}.toList();

  static const user = 'คุณ';

  /// Commands the blocks answer to, offered while typing.
  List<String> get commands => [
    for (final b in blocks)
      if ((b.type == TriggerType.command || b.type == TriggerType.startsWith) &&
          b.value.trim().isNotEmpty)
        b.value.trim(),
  ];

  List<SimEvent> message(String text) {
    final out = <SimEvent>[];
    for (final b in blocks) {
      final value = b.value.trim();
      if (!b.type.isMessage || value.isEmpty) continue;
      if (b.rooms.isNotEmpty && !b.rooms.contains(room)) continue;
      final hit = switch (b.type) {
        TriggerType.command => text == value,
        TriggerType.startsWith => text.startsWith(value),
        _ => text.contains(value),
      };
      if (hit) _run(b.actions, out, text, value);
    }
    return out;
  }

  /// Someone joins or leaves, or the bot comes online.
  List<SimEvent> event(TriggerType type) {
    if (type == TriggerType.join) members++;
    if (type == TriggerType.leave && members > 0) members--;
    final out = <SimEvent>[];
    for (final b in blocks) {
      if (b.type == type) _run(b.actions, out, '', '');
    }
    return out;
  }

  int _number(String text, int fallback, int low, int high) =>
      (int.tryParse(text.trim()) ?? fallback).clamp(low, high);

  bool _test(ActionBlock a, String text) => switch (a.condition) {
    Condition.contains => text.contains(a.value.trim()),
    Condition.hasRole => roles.contains(a.value.trim()),
    Condition.isAdmin => isAdmin,
    Condition.chance =>
      _random.nextDouble() * 100 < (num.tryParse(a.value.trim()) ?? 50),
    Condition.longerThan => text.length > _number(a.value, 100, 0, 4000),
  };

  void _run(
    List<ActionBlock> actions,
    List<SimEvent> out,
    String text,
    String prefix,
  ) {
    void say(String s) => out.add(SimEvent(SimKind.message, s));
    void did(String s) => out.add(SimEvent(SimKind.action, s));
    for (final a in eachRole(actions)) {
      final value = a.value;
      switch (a.type) {
        case ActionType.send:
          say(value);
        case ActionType.ask:
          final asked = questions(value);
          did('📝 หน้าต่างกรอก: ${asked.join(', ')}');
          say([for (final q in asked) '$q: (คำตอบของคุณ)'].join('\n'));
        case ActionType.forward:
          did('📨 ส่งต่อไปห้อง #${value.trim()}');
        case ActionType.rolePanel:
          did('📝 เลือก person/dev แล้วกรอกชื่อ (dev ต้องมี key)');
          did('สร้างเธรดส่วนตัวและให้ยศ');
        case ActionType.serverSetup:
          for (final line in ServerSetup.decode(value).summary) {
            did(line);
          }
        case ActionType.image:
          out.add(SimEvent(SimKind.image, value.trim()));
        case ActionType.reply:
          say('↪ ตอบ $user: $value');
        case ActionType.embed:
          say('▌ ${value.trim().isEmpty ? 'razybot' : value.trim()}');
        case ActionType.random:
          final items = [
            for (final p in value.split(','))
              if (p.trim().isNotEmpty) p.trim(),
          ];
          say(items.isEmpty ? '...' : items[_random.nextInt(items.length)]);
        case ActionType.mention:
          say('@$user $value');
        case ActionType.echo:
          final rest = text.length > prefix.length
              ? text.substring(prefix.length).trim()
              : '';
          say(rest.isEmpty ? '...' : rest);
        case ActionType.dice:
          say('🎲 ${_random.nextInt(_number(value, 6, 2, 1000)) + 1}');
        case ActionType.count:
          say('$value $members');
        case ActionType.dm:
          out.add(SimEvent(SimKind.direct, value));
        case ActionType.react:
          did('บอทกด ${value.trim()}');
        case ActionType.role:
          roles.add(value.trim());
          did('ได้ยศ "${value.trim()}"');
        case ActionType.unrole:
          roles.remove(value.trim());
          did('ถูกถอดยศ "${value.trim()}"');
        case ActionType.delete:
          did('ข้อความถูกลบ');
        case ActionType.pin:
          did('ข้อความถูกปักหมุด');
        case ActionType.nick:
          did('ชื่อเล่นเปลี่ยนเป็น "$value"');
        case ActionType.thread:
          did('สร้างเธรด "$value"');
        case ActionType.timeout:
          did('ถูกปิดปาก $value นาที');
        case ActionType.wait:
          did('รอ $value วินาที');
        case ActionType.typing:
          did('บอทกำลังพิมพ์…');
        case ActionType.log:
          did('คอนโซล: $value');
        case ActionType.status:
          did('บอทกำลังเล่น $value');
        case ActionType.repeat:
          for (var i = 0; i < _number(value, 1, 1, 10); i++) {
            _run(a.then, out, text, prefix);
          }
        case ActionType.when:
          _run(_test(a, text) ? a.then : a.otherwise, out, text, prefix);
      }
    }
  }
}
