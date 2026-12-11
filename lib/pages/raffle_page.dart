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

/// Players spin the wheel; admins set the prizes and their chances.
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
  Spin? _spun;
  List<Spin> _spins = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  /// The part the wheel is turning to, and whether it has stopped there.
  int? _target;
  bool _stopped = false;

  String _title = 'รางวัล 50 บาท';
  String _cost = '30';
  String _reward = '';
  bool _money = true;
  bool _needSurvey = true;

  /// Rows of the prizes being written for the next round.
  final _odds = <_Row>[_Row()];
  String _news = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _open() async {
    if (_odds.any(
      (r) => r.title.trim().isEmpty && r.percent.trim().isNotEmpty,
    )) {
      return _say('มีแถวที่ใส่ % แต่ยังไม่ใส่รางวัล');
    }
    final odds = [
      for (final r in _odds)
        if (r.title.trim().isNotEmpty)
          if (r.kind == 'xp')
            Odds(
              '${int.tryParse(r.title.trim()) ?? 0} XP',
              int.tryParse(r.percent.trim()) ?? 0,
              xp: int.tryParse(r.title.trim()) ?? 0,
            )
          else
            Odds(
              r.title.trim(),
              int.tryParse(r.percent.trim()) ?? 0,
              money: r.kind == 'money',
            ),
    ];
    if (_odds.any(
      (r) => r.kind == 'xp' && (int.tryParse(r.title.trim()) ?? 0) <= 0,
    )) {
      return _say('ช่อง XP ใส่เป็นตัวเลข เช่น 20');
    }
    final total = odds.fold(0, (sum, o) => sum + o.percent);
    if (odds.isEmpty || total > 100 || odds.any((o) => o.percent <= 0)) {
      return _say('ใส่รางวัลกับ % ให้ครบ รวมกันไม่เกิน 100 (ตอนนี้ $total)');
    }
    await _do(
      () => widget.store.start(
        Raffle(
          round: 0,
          title: _title.trim(),
          cost: max(0, int.tryParse(_cost.trim()) ?? 30),
          needSurvey: _needSurvey,
          odds: odds,
        ),
      ),
    );
  }

  void _giveXp(Raffle raffle, Spin spin) {
    final wheel = wheelOf(raffle.odds);
    final xp = wheel[landing(wheel, spin.roll)].xp;
    if (xp > 0) ProgressScope.read(context).claimSpinXp(raffle.round, xp);
  }

  Future<void> _load() async {
    try {
      final raffle = await widget.store.current();
      Spin? spun;
      var spins = const <Spin>[];
      if (raffle != null) {
        if (widget.admin) {
          spins = await widget.store.spins(raffle.round);
        } else {
          spun = await widget.store.spun(widget.uid, raffle.round);
          // A win interrupted before its code was made is finished here.
          if (spun != null) await widget.store.grant(raffle, spun);
          if (spun != null && mounted && _target == null) _giveXp(raffle, spun);
        }
      }
      if (!mounted) return;
      setState(() {
        _raffle = raffle;
        _spun = spun;
        _spins = spins;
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

  Future<void> _spin(Raffle raffle) async {
    if (_busy) return;
    final progress = ProgressScope.read(context);
    if (!progress.spendCoins(raffle.cost)) return _say('เหรียญไม่พอ');
    setState(() => _busy = true);
    try {
      final spin = await widget.store.spin(
        widget.uid,
        widget.name,
        raffle.round,
      );
      if (!mounted) return;
      setState(() {
        _spun = spin;
        _target = landing(wheelOf(raffle.odds), spin.roll);
      });
      await widget.store.grant(raffle, spin);
    } catch (_) {
      // The coins are only gone when the spin was recorded.
      if (_spun == null) {
        Spin? saved;
        try {
          saved = await widget.store.spun(widget.uid, raffle.round);
        } catch (_) {
          // Unknown: treated as not recorded.
        }
        if (saved == null) {
          progress.refundCoins(raffle.cost);
        } else {
          await _load();
        }
      }
      if (mounted) _say('ทำไม่สำเร็จ ลองใหม่อีกครั้ง');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
                            'หมุนได้คนละ 1 ครั้ง ครั้งละ ${raffle.cost} เหรียญ '
                            '(คุณมี $coins)',
                            style: muted,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._wheel(raffle, muted),
                  ],
                  if (widget.admin) ..._admin(raffle, muted),
                ],
              ),
      ),
    );
  }

  List<Widget> _wheel(Raffle raffle, TextStyle muted) {
    final wheel = wheelOf(raffle.odds);
    String name(Odds o) => o.title.isEmpty ? 'ขอบคุณที่ร่วมสนุก' : o.title;
    final spun = _spun;
    final won = spun == null ? null : wheel[landing(wheel, spun.roll)];
    // A spin from earlier shows its result at once.
    final show = won != null && (_target == null || _stopped);
    return [
      PrizeWheel(
        names: [for (final o in wheel) name(o)],
        weights: [for (final o in wheel) o.percent],
        winner: _target,
        onStopped: () {
          if (_spun != null) _giveXp(raffle, _spun!);
          setState(() => _stopped = true);
        },
      ),
      const SizedBox(height: 12),
      for (final o in wheel) Text('${name(o)}  ${o.percent}%', style: muted),
      const SizedBox(height: 12),
      if (!widget.admin && spun == null)
        PrimaryButton(
          label: 'หมุนวงล้อ (${raffle.cost} เหรียญ)',
          onPressed: _busy ? null : () => _spin(raffle),
        ),
      if (show && won.title.isEmpty)
        const Text('ขอบคุณที่ร่วมสนุก', style: TextStyle(fontSize: 18)),
      if (show && won.xp > 0)
        Text(
          'คุณได้ ${won.xp} XP เพิ่มให้แล้ว',
          style: const TextStyle(fontSize: 20),
        ),
      if (show && won.title.isNotEmpty && won.xp == 0) ...[
        Text('คุณได้ ${won.title}!', style: const TextStyle(fontSize: 20)),
        SelectableText(spun!.code, style: const TextStyle(fontSize: 22)),
        const SizedBox(height: 8),
        PrimaryButton(
          label: 'ไปหน้ารับรางวัล',
          onPressed: () => Navigator.of(context).push(
            SmoothPageRoute(
              RedeemPage(store: widget.store, uid: widget.uid, code: spun.code),
            ),
          ),
        ),
        Text('อย่าบอกโค้ดคนอื่น ใช้ได้ครั้งเดียว', style: muted),
      ],
    ];
  }

  List<Widget> _admin(Raffle? raffle, TextStyle muted) {
    return [
      const SizedBox(height: 28),
      const Text('ผู้ดูแล', style: TextStyle(fontSize: 18)),
      if (raffle != null) ...[
        Text('หมุนแล้ว ${_spins.length} คน', style: muted),
        for (final e in _spins)
          ListTile(
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(e.name),
            subtitle: Text(switch (wheelOf(
              raffle.odds,
            )[landing(wheelOf(raffle.odds), e.roll)].title) {
              '' => 'ขอบคุณที่ร่วมสนุก',
              final title => 'ได้ $title',
            }),
          ),
      ],
      const SizedBox(height: 8),
      const Divider(height: 32),
      TextFormField(
        initialValue: _title,
        onChanged: (v) => _title = v,
        decoration: const InputDecoration(labelText: 'ชื่อกิจกรรมรอบใหม่'),
      ),
      TextFormField(
        initialValue: _cost,
        onChanged: (v) => _cost = v,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'เหรียญต่อการหมุน'),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('โค้ดแจกเองเป็นรางวัลเงิน'),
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
        child: Text(
          'รางวัลบนวงล้อและโอกาสออก ที่เหลือจาก 100% คือ ขอบคุณที่ร่วมสนุก',
        ),
      ),
      for (final r in _odds)
        Row(
          key: ObjectKey(r),
          children: [
            DropdownButton<String>(
              value: r.kind,
              items: const [
                DropdownMenuItem(value: 'money', child: Text('เงิน')),
                DropdownMenuItem(value: 'item', child: Text('ของ')),
                DropdownMenuItem(value: 'xp', child: Text('XP')),
              ],
              onChanged: (v) => setState(() => r.kind = v!),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 4,
              child: TextFormField(
                onChanged: (v) => r.title = v,
                decoration: InputDecoration(
                  labelText: r.kind == 'xp' ? 'จำนวน XP' : 'ชื่อรางวัล',
                ),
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
          helperText: 'ใช้สวิตช์ด้านบน',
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

  /// money, item or xp.
  String kind = 'money';
}
