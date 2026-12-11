import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state/progress.dart';
import '../state/raffle.dart';
import '../theme.dart';
import '../widgets/primary_button.dart';
import '../widgets/prize_wheel.dart';
import '../widgets/smooth_page_route.dart';
import 'redeem_page.dart';

/// Buy a ticket for the wheel; admins also run the event here.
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
  String? _code;
  List<RaffleEntry> _entries = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;
  int? _winner;

  String _choice = '';
  String _title = 'รางวัล 50 บาท';
  String _cost = '30';
  String _choices = '';
  String _reward = '';
  bool _money = true;
  bool _needSurvey = true;

  /// Rows of the prize chances being written for the next round.
  final _odds = <_Row>[];
  String _news = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _open() async {
    final odds = [
      for (final r in _odds)
        if (r.title.trim().isNotEmpty)
          Odds(
            r.title.trim(),
            int.tryParse(r.percent.trim()) ?? 0,
            money: r.money,
          ),
    ];
    final total = odds.fold(0, (sum, o) => sum + o.percent);
    if (odds.isNotEmpty && (total != 100 || odds.any((o) => o.percent <= 0))) {
      return _say('% ของรางวัลต้องรวมได้ 100 (ตอนนี้ $total)');
    }
    await _do(() async {
      await widget.store.start(
        Raffle(
          round: 0,
          title: _title.trim(),
          drawn: false,
          cost: max(0, int.tryParse(_cost.trim()) ?? 30),
          // Chances decide the prize, so there is nothing to choose.
          choices: [
            if (odds.isEmpty)
              for (final c in _choices.split(','))
                if (c.trim().isNotEmpty) c.trim(),
          ],
          money: _money,
          needSurvey: _needSurvey,
          odds: odds,
        ),
      );
      if (mounted) setState(() => _winner = null);
    });
  }

  Future<void> _load() async {
    try {
      final raffle = await widget.store.current();
      var entered = false;
      String? code;
      var entries = const <RaffleEntry>[];
      if (raffle != null) {
        entered = await widget.store.entered(widget.uid, raffle.round);
        if (entered && raffle.drawn) {
          code = await widget.store.prize(widget.uid, raffle.round);
        }
        if (widget.admin) {
          entries = await widget.store.entries(raffle.round);
        }
      }
      if (!mounted) return;
      setState(() {
        _raffle = raffle;
        _entered = entered;
        _code = code;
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
  Future<bool> _do(Future<void> Function() change) async {
    if (_busy) return false;
    setState(() => _busy = true);
    var done = false;
    try {
      await change();
      done = true;
      await _load();
    } catch (_) {
      if (mounted) _say('ทำไม่สำเร็จ ลองใหม่อีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    return done;
  }

  Future<void> _buy(Raffle raffle) async {
    if (_busy) return;
    if (raffle.choices.isNotEmpty && !raffle.choices.contains(_choice)) {
      return _say('เลือกรางวัลที่อยากได้ก่อน');
    }
    final progress = ProgressScope.read(context);
    if (!progress.spendCoins(raffle.cost)) return _say('เหรียญไม่พอ');
    final done = await _do(
      () => widget.store.enter(
        raffle.round,
        RaffleEntry(widget.uid, widget.name, progress.xp, choice: _choice),
      ),
    );
    if (!done) progress.refundCoins(raffle.cost);
  }

  Future<void> _spin(Raffle raffle) async {
    if (_busy) return;
    final entries = _entries;
    final index = Random.secure().nextInt(entries.length);
    await _do(() async {
      // Saved first, so closing the page never loses the result.
      await widget.store.draw(raffle, entries[index]);
      if (mounted) setState(() => _winner = index);
    });
  }

  Future<void> _makeCode() async {
    final reward = _reward.trim();
    if (reward.isEmpty) return _say('ใส่ของรางวัลก่อน');
    var code = '';
    if (!await _do(
      () async => code = await widget.store.createCode(
        Prize(reward, money: _money, needSurvey: _needSurvey),
      ),
    )) {
      return;
    }
    await Clipboard.setData(ClipboardData(text: code));
    if (mounted) _say('โค้ด $code (คัดลอกแล้ว)');
  }

  @override
  Widget build(BuildContext context) {
    final coins = ProgressScope.of(context).coins;
    final raffle = _raffle;
    final muted = TextStyle(color: context.colors.muted, fontSize: 12);
    return Scaffold(
      appBar: AppBar(title: const Text('วงล้อชิงรางวัล')),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_error != null) Text(_error!),
                  if (raffle == null && _error == null)
                    const Text('ตอนนี้ยังไม่มีกิจกรรม'),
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
                            '1 ผู้ชนะ สิทธิ์ละ ${raffle.cost} เหรียญ '
                            '(คุณมี $coins) คนละ 1 สิทธิ์',
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                    if (raffle.odds.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('ผู้ชนะมีโอกาสได้'),
                      for (final o in raffle.odds)
                        Text('${o.title}  ${o.percent}%', style: muted),
                    ],
                    const SizedBox(height: 16),
                    ..._learner(raffle, muted),
                  ],
                  if (widget.admin) ..._admin(raffle, muted),
                ],
              ),
      ),
    );
  }

  List<Widget> _learner(Raffle raffle, TextStyle muted) {
    final code = _code;
    if (code != null) {
      return [
        const Text('คุณได้รางวัล!', style: TextStyle(fontSize: 18)),
        SelectableText(code, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'ไปหน้ารับรางวัล',
          onPressed: () => Navigator.of(context).push(
            SmoothPageRoute(
              RedeemPage(store: widget.store, uid: widget.uid, code: code),
            ),
          ),
        ),
        Text('อย่าบอกโค้ดคนอื่น ใช้ได้ครั้งเดียว', style: muted),
      ];
    }
    if (raffle.drawn) return const [Text('รอบนี้ประกาศผลแล้ว')];
    if (_entered) return const [Text('คุณมีสิทธิ์แล้ว รอหมุนวงล้อ')];
    return [
      if (raffle.choices.isNotEmpty) ...[
        const Text('ถ้าชนะ อยากได้อะไร'),
        Wrap(
          spacing: 8,
          children: [
            for (final c in raffle.choices)
              ChoiceChip(
                label: Text(c),
                selected: _choice == c,
                onSelected: (_) => setState(() => _choice = c),
              ),
          ],
        ),
        const SizedBox(height: 8),
      ],
      PrimaryButton(
        label: 'ซื้อสิทธิ์ ${raffle.cost} เหรียญ',
        onPressed: _busy ? null : () => _buy(raffle),
      ),
    ];
  }

  List<Widget> _admin(Raffle? raffle, TextStyle muted) {
    final winner = _winner;
    return [
      const SizedBox(height: 28),
      const Text('ผู้ดูแล', style: TextStyle(fontSize: 18)),
      if (raffle != null) ...[
        Text('ผู้เข้าร่วม ${_entries.length} คน', style: muted),
        if (_entries.isNotEmpty)
          PrizeWheel(names: [for (final e in _entries) e.name], winner: winner),
        for (final (i, e) in _entries.indexed)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: i == winner
                ? const Icon(Icons.emoji_events_rounded)
                : null,
            title: Text(e.name),
            subtitle: e.choice.isEmpty ? null : Text('อยากได้ ${e.choice}'),
          ),
      ],
      const SizedBox(height: 8),
      if (raffle != null && !raffle.drawn && _entries.isNotEmpty)
        PrimaryButton(
          label: 'หมุนวงล้อ',
          onPressed: _busy ? null : () => _spin(raffle),
        ),
      const Divider(height: 32),
      TextFormField(
        initialValue: _title,
        onChanged: (v) => _title = v,
        decoration: const InputDecoration(labelText: 'ชื่อรางวัลรอบใหม่'),
      ),
      TextFormField(
        initialValue: _cost,
        onChanged: (v) => _cost = v,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'เหรียญต่อสิทธิ์'),
      ),
      TextFormField(
        onChanged: (v) => _choices = v,
        decoration: const InputDecoration(
          labelText: 'ตัวเลือกรางวัล คั่นด้วย , (ไม่ใส่ก็ได้)',
        ),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('รางวัลเป็นเงิน'),
        subtitle: const Text('ผู้ชนะกรอกเบอร์ TrueMoney ให้โอน'),
        value: _money,
        onChanged: (v) => setState(() => _money = v),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('ต้องตอบแบบประเมินก่อนรับ'),
        value: _needSurvey,
        onChanged: (v) => setState(() => _needSurvey = v),
      ),
      const Padding(
        padding: EdgeInsets.only(top: 8),
        child: Text('โอกาสออกรางวัล (ไม่ใส่ก็ได้ ต้องรวม 100%)'),
      ),
      for (final r in _odds)
        Row(
          key: ObjectKey(r),
          children: [
            Expanded(
              flex: 4,
              child: TextFormField(
                onChanged: (v) => r.title = v,
                decoration: const InputDecoration(labelText: 'รางวัล'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                onChanged: (v) => r.percent = v,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: '%'),
              ),
            ),
            IconButton(
              tooltip: 'เป็นเงิน',
              icon: Icon(
                Icons.payments_rounded,
                color: r.money ? AppColors.accent : context.colors.muted,
              ),
              onPressed: () => setState(() => r.money = !r.money),
            ),
            IconButton(
              tooltip: 'เอารางวัลนี้ออก',
              icon: const Icon(Icons.close_rounded),
              onPressed: () => setState(() => _odds.remove(r)),
            ),
          ],
        ),
      TextButton.icon(
        onPressed: () => setState(() => _odds.add(_Row())),
        icon: const Icon(Icons.add_rounded),
        label: const Text('เพิ่มรางวัลและ %'),
      ),
      OutlinedButton(onPressed: _open, child: const Text('เปิดกิจกรรมรอบใหม่')),
      const Divider(height: 32),
      TextFormField(
        key: const ValueKey('raffle-reward'),
        onChanged: (v) => _reward = v,
        decoration: const InputDecoration(
          labelText: 'แจกเองด้วยโค้ด: ชื่อรางวัล',
          helperText: 'ใช้สวิตช์เงินและแบบประเมินด้านบน',
        ),
      ),
      OutlinedButton(
        onPressed: _makeCode,
        child: const Text('สร้างโค้ดรางวัล'),
      ),
      const Divider(height: 32),
      TextFormField(
        onChanged: (v) => _news = v,
        maxLength: 120,
        decoration: const InputDecoration(
          labelText: 'ประกาศบนหน้าแรก (เว้นว่างเพื่อเอาออก)',
        ),
      ),
      OutlinedButton(
        onPressed: () => _do(() => widget.store.setNews(_news.trim())),
        child: const Text('ประกาศ'),
      ),
    ];
  }
}

class _Row {
  String title = '';
  String percent = '';
  bool money = false;
}
