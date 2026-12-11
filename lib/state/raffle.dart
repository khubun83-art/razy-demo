import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

/// What a code is worth, set by the admin.
class Prize {
  const Prize(this.title, {this.money = false, this.needSurvey = false});

  final String title;

  /// Paid to the winner's TrueMoney wallet.
  final bool money;

  /// The satisfaction form comes first.
  final bool needSurvey;
}

class PrizeCode {
  const PrizeCode(
    this.code,
    this.prize, {
    this.claimedBy = '',
    this.phone = '',
    this.paid = false,
    this.name = '',
    this.slip = '',
    this.note = '',
  });

  final String code;
  final Prize prize;
  final String claimedBy;
  final String phone;

  /// The admin has handed the prize over.
  final bool paid;

  /// The winner's name, when the code came from the wheel.
  final String name;

  /// The admin's transfer slip (base64) and message to the winner.
  final String slip;
  final String note;
}

/// A prize on the wheel and its chance, in percent.
class Odds {
  const Odds(this.title, this.percent, {this.money = false, this.xp = 0});

  /// XP given at once; such a part has no prize code.
  final int xp;

  /// Empty for the "no prize" part.
  final String title;
  final int percent;
  final bool money;
}

/// The part of the wheel [roll] (0 to 99) lands on.
int landing(List<Odds> wheel, int roll) {
  var passed = 0;
  for (var i = 0; i < wheel.length; i++) {
    passed += wheel[i].percent;
    if (roll < passed) return i;
  }
  return wheel.length - 1;
}

/// The prizes, then "no prize" for what is left of 100.
List<Odds> wheelOf(List<Odds> prizes) {
  final rest = 100 - prizes.fold<int>(0, (total, o) => total + o.percent);
  return [...prizes, if (rest > 0) Odds('', rest)];
}

/// The event on offer: every player spins once.
class Raffle {
  const Raffle({
    required this.round,
    required this.title,
    required this.odds,
    this.cost = 30,
    this.needSurvey = false,
  });

  final int round;
  final String title;
  final List<Odds> odds;

  /// Coins for one spin.
  final int cost;
  final bool needSurvey;
}

/// One player's spin: the server's clock decides [roll].
class Spin {
  const Spin(this.uid, this.name, this.code, this.roll);

  final String uid;
  final String name;

  /// Becomes the prize code when the spin wins.
  final String code;
  final int roll;
}

/// A Thai mobile number, digits only.
bool validPhone(String text) => RegExp(r'^0[689]\d{8}$').hasMatch(text);

/// A TrueMoney gift link, for paying the developer fee.
bool validGiftLink(String text) =>
    text.startsWith('https://gift.truemoney.com/');

abstract class RaffleStore {
  Future<Raffle?> current();

  /// This player's spin in [round], if any.
  Future<Spin?> spun(String uid, int round);

  /// Spins once; the database allows no second one.
  Future<Spin> spin(String uid, String name, int round);

  /// Creates the prize code of a winning spin; safe to call again.
  Future<void> grant(Raffle raffle, Spin spin);

  /// Null when the code is wrong or belongs to someone else.
  Future<PrizeCode?> lookup(String code, String uid);

  /// Takes the prize; [phone] only for money.
  Future<void> claim(String code, String uid, String phone);

  /// Whether [uid] has answered the satisfaction form.
  Future<bool> surveyed(String uid);

  /// The admin's announcement on the home page.
  Future<String> news();

  // Admins only; the database rules enforce it.
  Future<List<Spin>> spins(int round);
  Future<void> start(Raffle next);
  Future<String> createCode(Prize prize);
  Future<List<PrizeCode>> claims();
  Future<void> markPaid(String code, {String slip = '', String note = ''});
  Future<void> setNews(String text);
}

/// Hard to guess, easy to type.
String newPrizeCode() {
  const letters = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return List.generate(
    10,
    (_) => letters[random.nextInt(letters.length)],
  ).join();
}

class FirestoreRaffle implements RaffleStore {
  final _db = FirebaseFirestore.instance;

  DocumentReference<Map<String, dynamic>> get _doc =>
      _db.collection('raffle').doc('current');

  @override
  Future<Raffle?> current() async {
    final data = (await _doc.get()).data();
    if (data == null || data['slots'] == null) return null;
    return Raffle(
      round: (data['round'] as num?)?.toInt() ?? 1,
      title: data['title'] as String? ?? '',
      cost: (data['cost'] as num?)?.toInt() ?? 30,
      needSurvey: data['needSurvey'] == true,
      odds: [
        for (final o in data['odds'] as List? ?? const [])
          if (o is Map)
            Odds(
              o['title'] as String? ?? '',
              (o['percent'] as num?)?.toInt() ?? 0,
              money: o['money'] == true,
              xp: (o['xp'] as num?)?.toInt() ?? 0,
            ),
      ],
    );
  }

  DocumentReference<Map<String, dynamic>> _spin(int round, String uid) =>
      _db.collection('spins').doc('${round}_$uid');

  Spin _spinOf(Map<String, dynamic> d) => Spin(
    d['uid'] as String? ?? '',
    d['name'] as String? ?? '',
    d['code'] as String? ?? '',
    // The same sum the database rules do.
    (d['at'] as Timestamp).millisecondsSinceEpoch % 100,
  );

  @override
  Future<Spin?> spun(String uid, int round) async {
    final data = (await _spin(round, uid).get()).data();
    return data == null ? null : _spinOf(data);
  }

  @override
  Future<Spin> spin(String uid, String name, int round) async {
    final doc = _spin(round, uid);
    await doc.set({
      'uid': uid,
      'name': name.length > 60 ? name.substring(0, 60) : name,
      'round': round,
      'code': newPrizeCode(),
      'at': FieldValue.serverTimestamp(),
    });
    // Read the server's time back, not this phone's guess.
    return _spinOf(
      (await doc.get(const GetOptions(source: Source.server))).data()!,
    );
  }

  @override
  Future<void> grant(Raffle raffle, Spin spin) async {
    final wheel = wheelOf(raffle.odds);
    final won = wheel[landing(wheel, spin.roll)];
    // XP and "thanks for spinning" need no code.
    if (won.title.isEmpty || won.xp > 0) return;
    final code = _codes.doc(spin.code);
    if ((await code.get()).exists) return;
    await code.set(
      _codeData(
        Prize(won.title, money: won.money, needSurvey: raffle.needSurvey),
      ),
    );
  }

  @override
  Future<List<Spin>> spins(int round) async {
    final found = await _db
        .collection('spins')
        .where('round', isEqualTo: round)
        .get();
    return [for (final d in found.docs) _spinOf(d.data())];
  }

  @override
  Future<void> start(Raffle next) async {
    final last = (await _doc.get()).data()?['round'] as num?;
    final wheel = wheelOf(next.odds);
    final parts = [for (var i = 0; i < 100; i++) wheel[landing(wheel, i)]];
    await _doc.set({
      'round': (last?.toInt() ?? 0) + 1,
      'title': next.title,
      'cost': next.cost,
      'needSurvey': next.needSurvey,
      'odds': [
        for (final o in next.odds)
          {
            'title': o.title,
            'percent': o.percent,
            'money': o.money,
            'xp': o.xp,
          },
      ],
      // One entry per roll, so the rules can look a spin up.
      'slots': [for (final p in parts) p.xp > 0 ? '' : p.title],
      'moneySlots': [for (final p in parts) p.money],
    });
  }

  CollectionReference<Map<String, dynamic>> get _codes =>
      _db.collection('prizeCodes');
  DocumentReference<Map<String, dynamic>> get _news =>
      _db.collection('config').doc('news');

  Map<String, dynamic> _codeData(Prize prize) => {
    'title': prize.title,
    'money': prize.money,
    'needSurvey': prize.needSurvey,
    'claimedBy': '',
    'paid': false,
  };

  PrizeCode _read(String code, Map<String, dynamic> d, {String name = ''}) =>
      PrizeCode(
        code,
        Prize(
          d['title'] as String? ?? '',
          money: d['money'] == true,
          needSurvey: d['needSurvey'] == true,
        ),
        claimedBy: d['claimedBy'] as String? ?? '',
        phone: d['phone'] as String? ?? '',
        paid: d['paid'] == true,
        name: name,
        slip: d['slip'] as String? ?? '',
        note: d['note'] as String? ?? '',
      );

  @override
  Future<String> createCode(Prize prize) async {
    final code = newPrizeCode();
    await _codes.doc(code).set(_codeData(prize));
    return code;
  }

  @override
  Future<PrizeCode?> lookup(String code, String uid) async {
    try {
      final data = (await _codes.doc(code).get()).data();
      if (data == null) return null;
      final found = _read(code, data);
      return found.claimedBy.isEmpty || found.claimedBy == uid ? found : null;
    } on FirebaseException catch (e) {
      // Another learner took it.
      if (e.code == 'permission-denied') return null;
      rethrow;
    }
  }

  @override
  Future<void> claim(String code, String uid, String phone) =>
      _codes.doc(code).update({
        'claimedBy': uid,
        'phone': phone,
        'claimedAt': DateTime.now().toIso8601String(),
      });

  @override
  Future<bool> surveyed(String uid) async =>
      (await _db.collection('satisfaction').doc(uid).get()).exists;

  /// Every code given out, claimed or not.
  @override
  Future<List<PrizeCode>> claims() async {
    final found = await _codes.get();
    final names = {
      for (final d in (await _db.collection('spins').get()).docs)
        d.data()['code']: d.data()['name'] as String? ?? '',
    };
    return [
      for (final d in found.docs)
        _read(d.id, d.data(), name: names[d.id] ?? ''),
    ];
  }

  @override
  Future<void> markPaid(String code, {String slip = '', String note = ''}) =>
      _codes.doc(code).update({'paid': true, 'slip': slip, 'note': note});

  @override
  Future<String> news() async =>
      (await _news.get()).data()?['text'] as String? ?? '';

  @override
  Future<void> setNews(String text) => _news.set({'text': text});
}
