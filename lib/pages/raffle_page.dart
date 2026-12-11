import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/progress.dart';
import '../state/raffle.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';

/// Enter the draw for the one prize; admins also run it here.
class RafflePage extends StatefulWidget {
  const RafflePage({
    super.key,
    required this.store,
    required this.uid,
    required this.name,
    required this.admin,
  });

  final RaffleStore store;
  final String uid;
  final String name;
  final bool admin;

  @override
  State<RafflePage> createState() => _RafflePageState();
}

class _RafflePageState extends State<RafflePage> {
  Raffle? _raffle;
  bool _entered = false;
  String? _prize;
  List<RaffleEntry> _entries = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  String _phone = '';
  bool _agreed = false;
  String _title = 'อั่งเปา TrueMoney 20 บาท';
  String _minXp = '100';
  String _link = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final raffle = await widget.store.current();
      var entered = false;
      String? prize;
      var entries = const <RaffleEntry>[];
      if (raffle != null) {
        entered = await widget.store.entered(widget.uid, raffle.round);
        if (entered && raffle.drawn) {
          prize = await widget.store.prize(widget.uid, raffle.round);
        }
        if (widget.admin) {
          entries = await widget.store.entries(raffle.round);
        }
      }
      if (!mounted) return;
      setState(() {
        _raffle = raffle;
        _entered = entered;
        _prize = prize;
        _entries = entries;
        _loading = false;
        _error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'โหลดไม่ได้ ตรวจอินเทอร์เน็ตแล้วลองใหม่';
      });
    }
  }

  void _say(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  /// Runs one change, then reloads. Ignores taps while one is running.
  Future<void> _do(Future<void> Function() change) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await change();
      await _load();
    } catch (_) {
      if (mounted) _say('ทำไม่สำเร็จ ลองใหม่อีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _enter(Raffle raffle, int xp) {
    if (!validPhone(_phone)) return _say('ใส่เบอร์มือถือ 10 หลัก');
    if (!_agreed) return _say('ติ๊กยอมรับก่อนส่งเบอร์');
    _do(
      () => widget.store.enter(
        raffle.round,
        RaffleEntry(widget.uid, widget.name, _phone, xp),
      ),
    );
  }

  Future<void> _draw(Raffle raffle) async {
    if (!validGiftLink(_link.trim())) {
      return _say('ใส่ลิงก์อั่งเปา https://gift.truemoney.com/...');
    }
    await _do(() async {
      final winner = await widget.store.draw(raffle, _link.trim());
      if (mounted) _say('ผู้ชนะ: ${winner.name} ${winner.phone}');
    });
  }

  @override
  Widget build(BuildContext context) {
    final xp = ProgressScope.of(context).xp;
    final raffle = _raffle;
    final muted = TextStyle(color: context.colors.muted, fontSize: 12);
    return Scaffold(
      appBar: AppBar(title: const Text('ชิงโชค')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) Text(_error!),
                  if (raffle == null && _error == null)
                    const Text('ตอนนี้ยังไม่มีรางวัล'),
                  if (raffle != null) ...[
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: cardDecoration(
                        context,
                        border: AppColors.accent,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            raffle.title,
                            style: const TextStyle(fontSize: 20),
                          ),
                          Text(
                            'มี 1 รางวัล ต้องมี ${raffle.minXp} XP '
                            '(ตอนนี้ $xp) ไม่เสีย XP',
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._learner(raffle, xp, muted),
                  ],
                  if (widget.admin) ..._admin(raffle, muted),
                ],
              ),
      ),
    );
  }

  List<Widget> _learner(Raffle raffle, int xp, TextStyle muted) {
    if (_prize != null) {
      return [
        const Text('คุณได้รางวัล!', style: TextStyle(fontSize: 18)),
        SelectableText(_prize!),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'คัดลอกลิงก์',
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: _prize!));
            if (mounted) _say('คัดลอกแล้ว');
          },
        ),
        Text('อย่าส่งลิงก์ให้คนอื่น', style: muted),
      ];
    }
    if (raffle.drawn) return const [Text('รอบนี้ประกาศผลแล้ว')];
    if (_entered) return const [Text('ส่งชื่อเข้าร่วมแล้ว รอประกาศผล')];
    if (xp < raffle.minXp) {
      return [Text('เรียนอีก ${raffle.minXp - xp} XP จึงเข้าร่วมได้')];
    }
    return [
      TextFormField(
        key: const ValueKey('raffle-phone'),
        initialValue: _phone,
        onChanged: (v) => _phone = v.trim(),
        keyboardType: TextInputType.phone,
        decoration: const InputDecoration(labelText: 'เบอร์มือถือ'),
      ),
      CheckboxListTile(
        contentPadding: EdgeInsets.zero,
        controlAffinity: ListTileControlAffinity.leading,
        value: _agreed,
        onChanged: (v) => setState(() => _agreed = v ?? false),
        title: Text(
          'ยอมให้ผู้ดูแลเห็นชื่อและเบอร์นี้ เพื่อติดต่อเรื่องรางวัล',
          style: muted,
        ),
      ),
      PrimaryButton(
        label: 'เข้าร่วมชิงโชค',
        onPressed: () => _enter(raffle, xp),
      ),
    ];
  }

  List<Widget> _admin(Raffle? raffle, TextStyle muted) => [
    const SizedBox(height: 28),
    const Text('ผู้ดูแล', style: TextStyle(fontSize: 18)),
    if (raffle != null) ...[
      Text('ผู้เข้าร่วม ${_entries.length} คน', style: muted),
      for (final e in _entries)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(e.name),
          subtitle: Text('${e.phone} • ${e.xp} XP'),
        ),
      if (!raffle.drawn && _entries.isNotEmpty) ...[
        TextFormField(
          key: const ValueKey('raffle-link'),
          initialValue: _link,
          onChanged: (v) => _link = v,
          decoration: const InputDecoration(labelText: 'ลิงก์อั่งเปา'),
        ),
        const SizedBox(height: 8),
        PrimaryButton(label: 'สุ่มผู้ชนะ 1 คน', onPressed: () => _draw(raffle)),
      ],
      const Divider(height: 32),
    ],
    TextFormField(
      initialValue: _title,
      onChanged: (v) => _title = v,
      decoration: const InputDecoration(labelText: 'รางวัลรอบใหม่'),
    ),
    TextFormField(
      initialValue: _minXp,
      onChanged: (v) => _minXp = v,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(labelText: 'XP ขั้นต่ำ'),
    ),
    const SizedBox(height: 8),
    OutlinedButton(
      onPressed: () => _do(
        () => widget.store.start(
          _title.trim(),
          int.tryParse(_minXp.trim()) ?? 100,
        ),
      ),
      child: const Text('เปิดรอบใหม่'),
    ),
  ];
}
