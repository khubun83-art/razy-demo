import 'dart:io';

import 'package:flutter/material.dart';

import '../data/en_ui.dart';
import '../data/blocks.dart';
import '../data/bot_sim.dart';
import '../theme.dart';

/// A pretend chat room for trying blocks without a bot token.
class BotLabPage extends StatefulWidget {
  const BotLabPage({super.key, required this.blocks});

  final List<TriggerBlock> blocks;

  @override
  State<BotLabPage> createState() => _BotLabPageState();
}

class _Line {
  const _Line(this.who, this.text, {this.kind = SimKind.message});

  final String who;
  final String text;
  final SimKind kind;
}

class _BotLabPageState extends State<BotLabPage> {
  late final _sim = BotSim(widget.blocks);
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _lines = <_Line>[];

  @override
  void initState() {
    super.initState();
    _add(_sim.event(TriggerType.ready));
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _add(List<SimEvent> events) {
    for (final e in events) {
      _lines.add(_Line(trData(context, 'บอทของคุณ'), e.text, kind: e.kind));
    }
  }

  void _toEnd() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!_scroll.hasClients) return;
    _scroll.animateTo(
      _scroll.position.maxScrollExtent,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  });

  void _send(String text) {
    final message = text.trim();
    if (message.isEmpty) return;
    _input.clear();
    setState(() {
      _lines.add(_Line('${BotSim.user} · #${_sim.room}', message));
      final events = _sim.message(message);
      _add(events);
      if (events.isEmpty) {
        _lines.add(
          _Line(
            '',
            trData(context, 'ไม่มีบล็อกไหนตอบข้อความนี้'),
            kind: SimKind.action,
          ),
        );
      }
    });
    _toEnd();
  }

  void _event(TriggerType type, String what) {
    setState(() {
      _lines.add(_Line('', what, kind: SimKind.action));
      _add(_sim.event(type));
    });
    _toEnd();
  }

  bool _has(TriggerType type) => widget.blocks.any((b) => b.type == type);

  Widget _line(_Line line) {
    final colors = context.colors;
    if (line.kind == SimKind.action) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Text(
          line.text,
          textAlign: TextAlign.center,
          style: TextStyle(color: colors.muted, fontSize: 12),
        ),
      );
    }
    final mine = line.who.startsWith(BotSim.user);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: mine ? AppColors.accent : colors.surfaceHigh,
            child: mine
                ? const Icon(Icons.person_rounded, color: Colors.white)
                : Image.asset(AppColors.logo, height: 30),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.kind == SimKind.direct
                      ? '${line.who} · ข้อความส่วนตัว'
                      : line.who,
                  style: TextStyle(
                    color: colors.muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (line.kind == SimKind.image)
                  _picture(line.text)
                else
                  Text(line.text),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// The mascot comes from the app; other links are fetched.
  Widget _picture(String url) => url == mascotUrl
      ? Image.asset(AppColors.logo, height: 140)
      : url.startsWith('/')
      ? Image.file(File(url), height: 140)
      : Image.network(
          url,
          height: 140,
          errorBuilder: (_, _, _) => const Text('🖼️ โหลดรูปไม่ได้'),
        );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(trData(context, 'ห้องทดลองบอท'))),
    body: SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Wrap(
              spacing: 8,
              children: [
                if (_sim.rooms.length > 1)
                  for (final room in _sim.rooms)
                    ChoiceChip(
                      label: Text('#$room'),
                      selected: _sim.room == room,
                      onSelected: (_) => setState(() => _sim.room = room),
                    ),
                FilterChip(
                  label: Text(trData(context, 'ฉันเป็นแอดมิน')),
                  selected: _sim.isAdmin,
                  onSelected: (v) => setState(() => _sim.isAdmin = v),
                ),
                if (_has(TriggerType.join))
                  ActionChip(
                    label: Text(trData(context, 'สมาชิกเข้า')),
                    onPressed: () => _event(
                      TriggerType.join,
                      trData(context, 'มีสมาชิกใหม่เข้ามา'),
                    ),
                  ),
                if (_has(TriggerType.leave))
                  ActionChip(
                    label: Text(trData(context, 'สมาชิกออก')),
                    onPressed: () => _event(
                      TriggerType.leave,
                      trData(context, 'สมาชิกออกไป'),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  trData(
                    context,
                    'ห้องจำลองในแอป ไม่ต่อ Discord และไม่ต้องใช้ token',
                  ),
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.colors.muted, fontSize: 12),
                ),
                for (final line in _lines) _line(line),
              ],
            ),
          ),
          if (_sim.commands.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  for (final c in _sim.commands)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        key: ValueKey('try-$c'),
                        label: Text(c),
                        onPressed: () => _send(c),
                      ),
                    ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: TextField(
              key: const ValueKey('lab-input'),
              controller: _input,
              onSubmitted: _send,
              decoration: InputDecoration(
                hintText: trData(context, 'พิมพ์ข้อความ…'),
                suffixIcon: IconButton(
                  tooltip: trData(context, 'ส่ง'),
                  onPressed: () => _send(_input.text),
                  icon: const Icon(Icons.send_rounded),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
