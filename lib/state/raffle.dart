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
  });

  final String code;
  final Prize prize;
  final String claimedBy;
  final String phone;

  /// The admin has handed the prize over.
  final bool paid;
}

/// A prize on the wheel and its chance, in percent.
class Odds {
  const Odds(this.title, this.percent, {this.money = false});

  final String title;
  final int percent;
  final bool money;
}

/// The row [roll] (0 to 99) lands on, or null when there are none.
Odds? pickOdds(List<Odds> odds, int roll) {
  var passed = 0;
  for (final o in odds) {
    passed += o.percent;
    if (roll < passed) return o;
  }
  return odds.isEmpty ? null : odds.last;
}

/// The event on offer: one winner, picked by the wheel.
class Raffle {
  const Raffle({
    required this.round,
    required this.title,
    required this.drawn,
    this.cost = 30,
    this.choices = const [],
    this.money = false,
    this.needSurvey = false,
    this.odds = const [],
  });

  final int round;
  final String title;

  /// The single winner has been picked; no more entries.
  final bool drawn;

  /// Coins for one ticket.
  final int cost;

  /// Prizes a learner can ask for; empty means no choosing.
  final List<String> choices;
  final bool money;
  final bool needSurvey;

  /// When set, the winner's prize is drawn from these, adding up to 100.
  final List<Odds> odds;

  /// The prize [choice] stands for.
  Prize prizeFor(String choice) => Prize(
    choice.isEmpty ? title : choice,
    money: money,
    needSurvey: needSurvey,
  );
}

class RaffleEntry {
  const RaffleEntry(this.uid, this.name, this.xp, {this.choice = ''});

  final String uid;
  final String name;
  final int xp;

  /// The prize they asked for.
  final String choice;
}

/// A Thai mobile number, digits only.
bool validPhone(String text) => RegExp(r'^0[689]\d{8}$').hasMatch(text);

/// A TrueMoney gift link, for paying the developer fee.
bool validGiftLink(String text) =>
    text.startsWith('https://gift.truemoney.com/');

abstract class RaffleStore {
  Future<Raffle?> current();
  Future<bool> entered(String uid, int round);
  Future<void> enter(int round, RaffleEntry entry);

  /// The prize code, when [uid] won [round].
  Future<String?> prize(String uid, int round);

  /// Null when the code is wrong or belongs to someone else.
  Future<PrizeCode?> lookup(String code, String uid);

  /// Takes the prize; [phone] only for money.
  Future<void> claim(String code, String uid, String phone);

  /// Whether [uid] has answered the satisfaction form.
  Future<bool> surveyed(String uid);

  /// The admin's announcement on the home page.
  Future<String> news();

  // Admins only; the database rules enforce it.
  Future<List<RaffleEntry>> entries(int round);
  Future<void> start(Raffle next);
  Future<String> draw(Raffle raffle, RaffleEntry winner);
  Future<String> createCode(Prize prize);
  Future<List<PrizeCode>> claims();
  Future<void> markPaid(String code);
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
    if (data == null) return null;
    return Raffle(
      round: (data['round'] as num?)?.toInt() ?? 1,
      title: data['title'] as String? ?? '',
      drawn: data['drawn'] == true,
      cost: (data['cost'] as num?)?.toInt() ?? 30,
      choices: [...?(data['choices'] as List?)?.whereType<String>()],
      money: data['money'] == true,
      needSurvey: data['needSurvey'] == true,
      odds: [
        for (final o in data['odds'] as List? ?? const [])
          if (o is Map)
            Odds(
              o['title'] as String? ?? '',
              (o['percent'] as num?)?.toInt() ?? 0,
              money: o['money'] == true,
            ),
      ],
    );
  }

  @override
  Future<bool> entered(String uid, int round) async =>
      (await _db.collection('raffleEntries').doc(uid).get()).data()?['round'] ==
      round;

  @override
  Future<void> enter(int round, RaffleEntry entry) =>
      _db.collection('raffleEntries').doc(entry.uid).set({
        'round': round,
        'name': entry.name,
        'xp': entry.xp,
        'choice': entry.choice,
      });

  @override
  Future<String?> prize(String uid, int round) async {
    final data = (await _db.collection('raffleWins').doc(uid).get()).data();
    return data?['round'] == round ? data!['code'] as String? : null;
  }

  @override
  Future<List<RaffleEntry>> entries(int round) async {
    final found = await _db
        .collection('raffleEntries')
        .where('round', isEqualTo: round)
        .get();
    return [
      for (final d in found.docs)
        RaffleEntry(
          d.id,
          d.data()['name'] as String? ?? '',
          (d.data()['xp'] as num?)?.toInt() ?? 0,
          choice: d.data()['choice'] as String? ?? '',
        ),
    ];
  }

  @override
  Future<void> start(Raffle next) async {
    final last = await current();
    await _doc.set({
      'round': (last?.round ?? 0) + 1,
      'title': next.title,
      'cost': next.cost,
      'choices': next.choices,
      'money': next.money,
      'needSurvey': next.needSurvey,
      'odds': [
        for (final o in next.odds)
          {'title': o.title, 'percent': o.percent, 'money': o.money},
      ],
      'drawn': false,
    });
  }

  CollectionReference<Map<String, dynamic>> get _codes =>
      _db.collection('prizeCodes');

  Map<String, dynamic> _codeData(Prize prize) => {
    'title': prize.title,
    'money': prize.money,
    'needSurvey': prize.needSurvey,
    'claimedBy': '',
    'paid': false,
  };

  PrizeCode _read(String code, Map<String, dynamic> d) => PrizeCode(
    code,
    Prize(
      d['title'] as String? ?? '',
      money: d['money'] == true,
      needSurvey: d['needSurvey'] == true,
    ),
    claimedBy: d['claimedBy'] as String? ?? '',
    phone: d['phone'] as String? ?? '',
    paid: d['paid'] == true,
  );

  @override
  Future<String> draw(Raffle raffle, RaffleEntry winner) async {
    final code = newPrizeCode();
    final lucky = pickOdds(raffle.odds, Random.secure().nextInt(100));
    final prize = lucky == null
        ? raffle.prizeFor(winner.choice)
        : Prize(lucky.title, money: lucky.money, needSurvey: raffle.needSurvey);
    // All together, so there is never a second winner or a lost prize.
    final batch = _db.batch()
      ..set(_codes.doc(code), _codeData(prize))
      ..set(_db.collection('raffleWins').doc(winner.uid), {
        'round': raffle.round,
        'code': code,
      })
      ..update(_doc, {'drawn': true});
    await batch.commit();
    return code;
  }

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

  @override
  Future<List<PrizeCode>> claims() async {
    final found = await _codes.where('claimedBy', isNotEqualTo: '').get();
    return [for (final d in found.docs) _read(d.id, d.data())];
  }

  @override
  Future<void> markPaid(String code) => _codes.doc(code).update({'paid': true});

  DocumentReference<Map<String, dynamic>> get _news =>
      _db.collection('config').doc('news');

  @override
  Future<String> news() async =>
      (await _news.get()).data()?['text'] as String? ?? '';

  @override
  Future<void> setNews(String text) => _news.set({'text': text});
}
